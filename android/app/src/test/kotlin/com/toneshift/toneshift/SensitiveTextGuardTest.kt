package com.toneshift.toneshift

import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class SensitiveTextGuardTest {

    @Test
    fun detectsOtpAndPinCodes() {
        assertNotNull(SensitiveTextGuard.looksLikeSensitiveText("1234"))
        assertNotNull(SensitiveTextGuard.looksLikeSensitiveText(" 482910 "))
        assertNotNull(SensitiveTextGuard.looksLikeSensitiveText("9911-2233"))
    }

    @Test
    fun detectsApiKeysAndPrivateKeys() {
        assertNotNull(SensitiveTextGuard.looksLikeSensitiveText("AIzaSyDummyKeyExample1234567890"))
        assertNotNull(SensitiveTextGuard.looksLikeSensitiveText("ghp_1234567890abcdef1234567890"))
        assertNotNull(SensitiveTextGuard.looksLikeSensitiveText("-----BEGIN RSA PRIVATE KEY-----"))
    }

    @Test
    fun detectsLabeledCredentialsAndPasswordTokens() {
        assertNotNull(SensitiveTextGuard.looksLikeSensitiveText("Your OTP: 908172"))
        assertNotNull(SensitiveTextGuard.looksLikeSensitiveText("password=MySecret123"))
        assertNotNull(SensitiveTextGuard.looksLikeSensitiveText("Tr0ub4dor!9"))
    }

    @Test
    fun allowsNormalProseAndUrls() {
        assertNull(SensitiveTextGuard.looksLikeSensitiveText(""))
        assertNull(SensitiveTextGuard.looksLikeSensitiveText("Hey, let's meet tomorrow at 5pm!"))
        assertNull(SensitiveTextGuard.looksLikeSensitiveText("https://example.com/docs/v2/guide"))
        assertNull(SensitiveTextGuard.looksLikeSensitiveText("See issue #42 for release notes on Android 16."))
        assertNull(SensitiveTextGuard.looksLikeSensitiveText("lowercaseonlyword"))
    }

    @Test
    fun metadataKeywordsCoverSensitiveHintsAndIds() {
        assertTrue(SensitiveTextGuard.FIELD_METADATA_REGEX.containsMatchIn("otp_input_box"))
        assertTrue(SensitiveTextGuard.FIELD_METADATA_REGEX.containsMatchIn("Enter 6-digit verification code"))
        assertTrue(SensitiveTextGuard.FIELD_METADATA_REGEX.containsMatchIn("bank_pin_field"))
        assertTrue(SensitiveTextGuard.FIELD_METADATA_REGEX.containsMatchIn("cvv"))
        assertFalse(SensitiveTextGuard.FIELD_METADATA_REGEX.containsMatchIn("Write a reply or opinion"))
    }
}
