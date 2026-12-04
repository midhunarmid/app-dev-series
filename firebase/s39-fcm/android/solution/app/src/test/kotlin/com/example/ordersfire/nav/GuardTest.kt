package com.example.ordersfire.nav

import com.example.ordersfire.auth.SessionUser
import com.example.ordersfire.auth.messageFor
import org.junit.Assert.assertEquals
import org.junit.Test

class GuardTest {
    private val guest = SessionUser("g", isAnonymous = true, email = null)
    private val alice = SessionUser("alice", isAnonymous = false, email = "alice@example.com")

    @Test fun `guests are sent to login, then back`() =
        assertEquals(Route.Login(from = Route.Account), guard(Route.Account, guest))

    @Test fun `signed-out users are sent to login`() =
        assertEquals(Route.Login(from = Route.Account), guard(Route.Account, null))

    @Test fun `signed-in users see their account`() =
        assertEquals(Route.Account, guard(Route.Account, alice))

    @Test fun `everyone can shop`() = assertEquals(Route.Home, guard(Route.Home, guest))

    @Test fun `codes become friendly messages`() =
        assertEquals("That email and password don’t match.", messageFor("ERROR_INVALID_CREDENTIAL"))
}