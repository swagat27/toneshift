# ToneShift Privacy Policy (draft for Google Play)

Last updated: 6 December 2026

ToneShift rewrites text you select, in any Android app, using your own Google Gemini API key. There is no ToneShift server and no ToneShift account.

## What the app collects and sends

- **Text you choose to rewrite.** When you tap a tone, the selected text (popup menu) or the focused field's text (floating pill) is sent over HTTPS to Google Gemini (`generativelanguage.googleapis.com`) and the rewritten text is returned. Nothing else is sent to Gemini. Text is sent only when you tap a tone.
- **Your Gemini API key.** Stored encrypted on your device only (`EncryptedSharedPreferences`, AES256-GCM, Android Keystore). It is sent only to Google Gemini as the `x-goog-api-key` header. It is never sent to the developer or any other party.
- **Usage log, on your device only.** Preset name, input/output character counts, time, and success/failure. Never the text itself. This log never leaves your phone.
- **No other personal data.** ToneShift does not collect your name, email, contacts, location, device identifiers, or browsing history. It has no analytics, ads, or third-party trackers. The only network host it contacts is Google Gemini.

## What Google receives

Google Gemini receives the text you send for rewriting and your API key, under Google's own terms and privacy policy. Do not rewrite passwords, OTPs, payment details, or other sensitive text you would not paste into an AI chatbot. The floating pill does not appear on password fields.

## Accessibility Service

The floating pill uses Android's AccessibilityService to detect a focused editable field, show the pill, read that field only when you tap a rewrite button, and write the rewrite back. It does not log keystrokes, does not read text in the background, and does not read password fields.

## Data retention and deletion

All data lives on your device. Uninstalling ToneShift deletes it. Backups are disabled for the app, so the encrypted key is not backed up to Google. To delete the key sooner, open ToneShift and tap "Remove key", or clear the app's storage in Android Settings.

## Contact

Swagat Baghel, developer of ToneShift. Contact via the GitHub repository: https://github.com/swagat27/toneshift
