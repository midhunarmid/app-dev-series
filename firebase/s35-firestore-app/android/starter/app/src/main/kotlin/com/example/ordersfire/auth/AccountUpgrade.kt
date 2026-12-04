package com.example.ordersfire.auth

import com.example.ordersfire.cart.CartStore

/**
 * Upgrading a guest (session 33's warm-up): link, don't replace.
 * The Firebase calls are passed in, so the logic can be tested with fakes.
 */
class AccountUpgrade<C>(
    private val link: suspend (C) -> SessionUser,
    private val signIn: suspend (C) -> SessionUser,
    /** Returns the credential to sign in with when the account already exists. */
    private val collision: (Throwable) -> C?,
    private val carts: CartStore,
) {
    suspend fun run(guestUid: String, credential: C): SessionUser = try {
        link(credential) // same uid, data kept
    } catch (e: Exception) {
        val existing = collision(e) ?: throw e
        val cart = carts.load(guestUid) // read first, while we're still the guest
        val user = signIn(existing)
        carts.mergeInto(user.uid, cart)
        user
    }
}