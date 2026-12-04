package com.example.ordersfire.auth

/** Match error codes, never message text (session 33). */
fun messageFor(errorCode: String?): String = when (errorCode) {
    "ERROR_INVALID_CREDENTIAL", "ERROR_WRONG_PASSWORD", "ERROR_USER_NOT_FOUND" ->
        "That email and password don’t match."
    "ERROR_EMAIL_ALREADY_IN_USE" -> "There’s already an account with that email."
    "ERROR_WEAK_PASSWORD" -> "Choose a longer password."
    "ERROR_TOO_MANY_REQUESTS" -> "Too many attempts. Try again in a few minutes."
    else -> "Something went wrong. Please try again."
}