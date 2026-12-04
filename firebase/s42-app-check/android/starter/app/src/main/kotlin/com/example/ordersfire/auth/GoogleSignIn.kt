package com.example.ordersfire.auth

import android.app.Activity
import androidx.credentials.CredentialManager
import androidx.credentials.GetCredentialRequest
import androidx.credentials.exceptions.GetCredentialCancellationException
import com.google.android.libraries.identity.googleid.GetGoogleIdOption
import com.google.android.libraries.identity.googleid.GoogleIdTokenCredential
import com.google.firebase.auth.AuthCredential
import com.google.firebase.auth.GoogleAuthProvider

/**
 * Credential Manager, then Firebase (session 33). Returns null if the user cancels.
 * The server client ID is the web client ID from your Firebase project.
 */
suspend fun googleCredential(activity: Activity, webClientId: String): AuthCredential? {
    val option = GetGoogleIdOption.Builder()
        .setServerClientId(webClientId)
        .setFilterByAuthorizedAccounts(false)
        .build()
    val request = GetCredentialRequest.Builder().addCredentialOption(option).build()
    return try {
        val credential = CredentialManager.create(activity).getCredential(activity, request).credential
        val google = GoogleIdTokenCredential.createFrom(credential.data)
        GoogleAuthProvider.getCredential(google.idToken, null)
    } catch (e: GetCredentialCancellationException) {
        null
    }
}