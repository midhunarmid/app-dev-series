package com.example.ordersfire.auth

import com.example.ordersfire.cart.CartStore
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.fail
import org.junit.Test

private class FakeCarts : CartStore {
    val carts = mutableMapOf<String, MutableMap<String, Long>>()
    override suspend fun load(uid: String): Map<String, Long> = carts[uid].orEmpty()
    override suspend fun mergeInto(uid: String, items: Map<String, Long>) {
        val cart = carts.getOrPut(uid) { mutableMapOf() }
        items.forEach { (id, qty) -> cart[id] = (cart[id] ?: 0) + qty }
    }
}

private class Collision(val existing: String) : Exception()

class AccountUpgradeTest {
    private val carts = FakeCarts()

    private fun upgrade(link: suspend (String) -> SessionUser, signIn: suspend (String) -> SessionUser) =
        AccountUpgrade(link, signIn, collision = { (it as? Collision)?.existing }, carts = carts)

    @Test fun `the warm-up - linking keeps the uid, so the cart stays`() = runTest {
        carts.carts["guest-1"] = mutableMapOf("p_01" to 6L)
        val user = upgrade(
            link = { SessionUser("guest-1", isAnonymous = false, email = "a@example.com") },
            signIn = { fail("should link, not sign in"); error("unreachable") },
        ).run("guest-1", "google-credential")

        assertEquals("guest-1", user.uid)
        assertEquals(mapOf("p_01" to 6L), carts.load(user.uid))
    }

    @Test fun `an existing account gets the guest cart merged in`() = runTest {
        carts.carts["guest-1"] = mutableMapOf("p_01" to 2L)
        carts.carts["alice"] = mutableMapOf("p_03" to 1L)
        val user = upgrade(
            link = { throw Collision(existing = "updated-credential") },
            signIn = { cred ->
                assertEquals("updated-credential", cred)
                SessionUser("alice", isAnonymous = false, email = "alice@example.com")
            },
        ).run("guest-1", "google-credential")

        assertEquals("alice", user.uid)
        assertEquals(mapOf("p_03" to 1L, "p_01" to 2L), carts.load("alice"))
    }

    @Test(expected = IllegalStateException::class)
    fun `other errors are not swallowed`() = runTest {
        upgrade(link = { throw IllegalStateException("offline") }, signIn = { error("no") })
            .run("guest-1", "google-credential")
    }
}