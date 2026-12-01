package com.example.orders.security

import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class PremiumGateTest {
    private fun gate(token: String?, granted: Set<String>): PremiumGate {
        val session = Session(InMemoryTokenStore()).also { s -> token?.let { s.save(it) } }
        return PremiumGate(object : EntitlementsApi {
            override suspend fun entitlements(token: String) = granted
        }, session)
    }

    @Test fun `signed out users cannot export`() = runBlocking { assertFalse(gate(null, setOf("export")).canExport()) }
    @Test fun `the server's answer decides`() = runBlocking {
        assertTrue(gate("t", setOf("export")).canExport())
        assertFalse(gate("t", emptySet()).canExport())
    }
}