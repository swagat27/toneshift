package com.toneshift.toneshift

import android.text.InputType
import android.view.accessibility.AccessibilityNodeInfo

/**
 * Shared heuristics to avoid reading or sending passwords, OTPs, PINs, or secrets.
 * Note: heuristics are best-effort; ProcessTextActivity confirms before sending
 * suspicious text, and the pill refuses to appear on sensitive fields.
 */
object SensitiveTextGuard {

    internal val FIELD_METADATA_REGEX = Regex(
        """(?i)(otp|one[\s_-]?time|passcode|password|verification[\s_-]?code|security[\s_-]?code|cvv|cvc|ssn|2fa|mfa|totp|(?:^|[\W_])pin(?:$|[\W_]))"""
    )

    private val OTP_CODE_REGEX = Regex("""^\s*(?:\d{4,8}|\d{3,4}[-\s]\d{3,4})\s*$""")

    private val SECRET_PREFIX_REGEX = Regex(
        """(?:AIza[0-9A-Za-z_-]{20,}|AQ\.[0-9A-Za-z_-]{20,}|ghp_[0-9A-Za-z]{20,}|gho_[0-9A-Za-z]{20,}|github_pat_[0-9A-Za-z_]{20,}|sk-[0-9A-Za-z]{20,}|-----BEGIN [A-Z ]*PRIVATE KEY-----)"""
    )

    private val CREDENTIAL_LABEL_REGEX = Regex(
        """(?i)\b(?:password|passcode|otp|pin|secret|api[_\s-]?key)\b\s*[:=]"""
    )

    fun isSensitiveField(node: AccessibilityNodeInfo): Boolean {
        if (node.isPassword) return true

        val inputType = node.inputType
        val inputClass = inputType and InputType.TYPE_MASK_CLASS
        val variation = inputType and InputType.TYPE_MASK_VARIATION
        val isPasswordVariation =
            (inputClass == InputType.TYPE_CLASS_TEXT && (
                variation == InputType.TYPE_TEXT_VARIATION_PASSWORD ||
                    variation == InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD ||
                    variation == InputType.TYPE_TEXT_VARIATION_WEB_PASSWORD
                )) ||
                (inputClass == InputType.TYPE_CLASS_NUMBER &&
                    variation == InputType.TYPE_NUMBER_VARIATION_PASSWORD)
        if (isPasswordVariation) return true

        val metadata = listOfNotNull(
            node.hintText?.toString(),
            node.viewIdResourceName,
            node.contentDescription?.toString()
        ).joinToString(" ")
        if (metadata.isNotBlank() && FIELD_METADATA_REGEX.containsMatchIn(metadata)) {
            return true
        }

        if (inputClass == InputType.TYPE_CLASS_NUMBER) {
            if (node.maxTextLength in 1..8) return true
            val currentText = node.text?.toString().orEmpty()
            if (OTP_CODE_REGEX.matches(currentText)) return true
        }

        return false
    }

    /**
     * Returns a user-facing reason if [rawText] looks like an OTP, PIN, key, or password,
     * or null if no sensitive pattern was detected.
     */
    fun looksLikeSensitiveText(rawText: String): String? {
        val trimmed = rawText.trim()
        if (trimmed.isEmpty()) return null

        if (OTP_CODE_REGEX.matches(trimmed)) {
            return "This looks like a one-time code or PIN."
        }
        if (SECRET_PREFIX_REGEX.containsMatchIn(trimmed)) {
            return "This looks like an API key, token, or private key."
        }
        if (CREDENTIAL_LABEL_REGEX.containsMatchIn(trimmed)) {
            return "This text appears to contain a labeled password, OTP, or key."
        }
        if (!trimmed.any { it.isWhitespace() } &&
            !trimmed.startsWith("http://", ignoreCase = true) &&
            !trimmed.startsWith("https://", ignoreCase = true) &&
            trimmed.length in 8..64
        ) {
            val hasLetter = trimmed.any { it.isLetter() }
            val hasDigit = trimmed.any { it.isDigit() }
            val hasUpperOrSymbol = trimmed.any { it.isUpperCase() || (!it.isLetterOrDigit() && it != '-' && it != '_') }
            if (hasLetter && hasDigit && hasUpperOrSymbol) {
                return "This looks like a password or secret token."
            }
        }
        return null
    }
}
