# Security Policy

## Reporting a Vulnerability

If you discover a security or privacy issue in ToneShift, **please do not open a public GitHub issue**.

Use GitHub's **Private vulnerability reporting** on this repository:
**Security** tab → **Advisories** → **Report a vulnerability** (`https://github.com/swagat27/toneshift/security/advisories/new`).

Please include:
- A description of the issue and the affected file(s) or flow (`ProcessTextActivity`, `ToneShiftAccessibilityService`, `SecureStore`, `GeminiClient`, or CI/build workflow).
- Steps to reproduce or a minimal proof of concept.
- Your Android version and ToneShift build number, if applicable.

## Supported Versions

Security fixes are applied to the `main` branch and published in the next release build (`build-*`).

## Scope Notes

- ToneShift has no backend server and collects no telemetry.
- When you tap a rewrite button, the selected or focused text and your Gemini API key (via `x-goog-api-key` header) are sent over HTTPS directly to Google Gemini (`generativelanguage.googleapis.com`). Google's handling of that data is governed by Google's terms.
