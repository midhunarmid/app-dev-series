package com.example.ordersfire.auth

import com.example.ordersfire.cart.CartStore
import com.google.firebase.auth.AuthCredential
import com.google.firebase.auth.EmailAuthProvider
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.auth.FirebaseAuthRecentLoginRequiredException
import com.google.firebase.auth.FirebaseAuthUserCollisionException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.channels.awaitClose
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.callbackFlow
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.tasks.await

class AuthRepository(
    private val auth: FirebaseAuth,
    private val carts: CartStore,
    scope: CoroutineScope,
) {
    /** Session 14's callbackFlow: a listener API becomes a StateFlow. */
    val user: StateFlow<SessionUser?> = callbackFlow {
        val listener = FirebaseAuth.AuthStateListener { trySend(it.currentUser?.toSession()) }
        auth.addAuthStateListener(listener)
        awaitClose { auth.removeAuthStateListener(listener) }
    }.stateIn(scope, SharingStarted.Eagerly, auth.currentUser?.toSession())

    /** Guests first: everyone can shop before they commit. */
    suspend fun ensureGuest(): SessionUser =
        (auth.currentUser ?: auth.signInAnonymously().await().user!!).toSession()

    suspend fun signIn(email: String, password: String): SessionUser =
        auth.signInWithEmailAndPassword(email.trim(), password).await().user!!.toSession()

    suspend fun signUp(email: String, password: String): SessionUser {
        val user = upgrade(EmailAuthProvider.getCredential(email.trim(), password))
        auth.currentUser?.sendEmailVerification()?.await()
        return user
    }

    suspend fun upgrade(credential: AuthCredential): SessionUser {
        val guest = auth.currentUser
        if (guest == null || !guest.isAnonymous) {
            return auth.signInWithCredential(credential).await().user!!.toSession()
        }
        return AccountUpgrade<AuthCredential>(
            link = { guest.linkWithCredential(it).await().user!!.toSession() },
            signIn = { auth.signInWithCredential(it).await().user!!.toSession() },
            collision = { (it as? FirebaseAuthUserCollisionException)?.updatedCredential },
            carts = carts,
        ).run(guest.uid, credential)
    }

    fun signOut() = auth.signOut()

    /** Returns false when Firebase wants a recent sign-in first. */
    suspend fun deleteAccount(): Boolean = try {
        auth.currentUser?.delete()?.await()
        true
    } catch (e: FirebaseAuthRecentLoginRequiredException) {
        false
    }
}