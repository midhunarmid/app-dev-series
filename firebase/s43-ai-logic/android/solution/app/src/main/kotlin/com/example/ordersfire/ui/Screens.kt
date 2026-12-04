package com.example.ordersfire.ui

import android.app.Activity
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.example.ordersfire.auth.AuthRepository
import com.example.ordersfire.auth.SessionUser
import com.example.ordersfire.auth.googleCredential
import com.example.ordersfire.auth.messageFor
import com.example.ordersfire.cart.FirestoreCartStore
import com.example.ordersfire.nav.Route
import com.example.ordersfire.push.TokenStore
import com.google.firebase.auth.FirebaseAuthException
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.launch

private const val WEB_CLIENT_ID = "demo" // the Auth emulator accepts fake Google accounts

@Composable
fun HomeScreen(user: SessionUser?, carts: FirestoreCartStore, onNavigate: (Route) -> Unit) {
    val count by remember(user?.uid) { user?.let { carts.count(it.uid) } ?: flowOf(0L) }
        .collectAsStateWithLifecycle(0L)
    val scope = rememberCoroutineScope()
    Column(Modifier.padding(24.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Text("Orders", style = MaterialTheme.typography.headlineSmall)
        Text(if (user?.isAnonymous != false) "Shopping as a guest" else "Signed in as ${user.email}")
        Text("Cart: $count items")
        Button(onClick = { user?.let { scope.launch { carts.add(it.uid, "p_01", 1) } } }) {
            Text("Add green tea to cart")
        }
        TextButton(onClick = { onNavigate(Route.Account) }) { Text("Account") }
    }
}

@Composable
fun LoginScreen(auth: AuthRepository, activity: Activity, onDone: () -> Unit) {
    var email by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var error by remember { mutableStateOf<String?>(null) }
    val scope = rememberCoroutineScope()

    fun run(action: suspend () -> Unit) = scope.launch {
        error = null
        try { action(); onDone() } catch (e: FirebaseAuthException) { error = messageFor(e.errorCode) }
    }

    Column(Modifier.padding(24.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Text("Sign in", style = MaterialTheme.typography.headlineSmall)
        OutlinedTextField(email, { email = it }, label = { Text("Email") },
            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Email),
            modifier = Modifier.fillMaxWidth())
        OutlinedTextField(password, { password = it }, label = { Text("Password") },
            visualTransformation = PasswordVisualTransformation(), modifier = Modifier.fillMaxWidth())
        error?.let { Text(it, color = MaterialTheme.colorScheme.error) }
        Button(onClick = { run { auth.signIn(email, password) } }) { Text("Sign in") }
        OutlinedButton(onClick = { run { auth.signUp(email, password) } }) { Text("Create account") }
        OutlinedButton(onClick = {
            run { googleCredential(activity, WEB_CLIENT_ID)?.let { auth.upgrade(it) } }
        }) { Text("Continue with Google") }
    }
}

@Composable
fun AccountScreen(user: SessionUser?, auth: AuthRepository, tokens: TokenStore, onNavigate: (Route) -> Unit) {
    val scope = rememberCoroutineScope()
    var message by remember { mutableStateOf<String?>(null) }
    Column(Modifier.padding(24.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Text("Account", style = MaterialTheme.typography.headlineSmall)
        Text(user?.email.orEmpty())
        Button(onClick = {
            scope.launch {
                user?.let { runCatching { tokens.unregister(it.uid) } } // no pushes for them here
                auth.signOut()
                auth.ensureGuest()
                onNavigate(Route.Home)
            }
        }) { Text("Sign out") }
        TextButton(onClick = {
            scope.launch {
                if (auth.deleteAccount()) { auth.ensureGuest(); onNavigate(Route.Home) }
                else message = "Please sign in again, then delete your account."
            }
        }) { Text("Delete my account") }
        message?.let { Text(it) }
    }
}