package com.example.ordersfire

import com.google.firebase.Firebase
import com.google.firebase.appcheck.appCheck
import com.google.firebase.appcheck.debug.DebugAppCheckProviderFactory

/**
 * Debug builds only (src/debug): the debug provider logs a token to register in the
 * console under App Check. The library itself is a debugImplementation dependency,
 * so this code physically can't end up in a release build.
 */
fun installAppCheck() {
    Firebase.appCheck.installAppCheckProviderFactory(DebugAppCheckProviderFactory.getInstance())
}