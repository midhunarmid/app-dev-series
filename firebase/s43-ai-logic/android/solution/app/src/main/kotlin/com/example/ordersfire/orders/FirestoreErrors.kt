package com.example.ordersfire.orders

import com.google.firebase.firestore.FirebaseFirestoreException

/** What a Firestore error means to a person (sessions 35 and 36). */
fun describeError(error: Throwable): String =
    describeCode((error as? FirebaseFirestoreException)?.code?.name)

/** By the code's name, so plain JVM tests can check it. */
fun describeCode(code: String?): String = when (code) {
    "PERMISSION_DENIED" -> "You don’t have access to this."
    "FAILED_PRECONDITION" -> "This view isn’t ready yet. Please try again later." // missing index
    "UNAVAILABLE" -> "You’re offline. Showing what’s saved on this phone."
    "RESOURCE_EXHAUSTED" -> "We’re very busy. Please try again in a minute."
    else -> "Something went wrong."
}
