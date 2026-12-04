package com.example.ordersfire.auth

import com.google.firebase.auth.FirebaseUser

/** What the UI needs to know about the signed-in user, without Firebase types. */
data class SessionUser(val uid: String, val isAnonymous: Boolean, val email: String?)

fun FirebaseUser.toSession() = SessionUser(uid, isAnonymous, email)