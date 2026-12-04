package com.example.ordersfire.hello

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class HelloRulesTest {
    @Test fun `blank messages are refused`() =
        assertEquals("Say something first.", HelloRules.validate("   "))

    @Test fun `the rules' 100-character limit is checked early`() {
        assertNull(HelloRules.validate("a".repeat(100)))
        assertEquals("Keep it under 100 characters.", HelloRules.validate("a".repeat(101)))
    }
}