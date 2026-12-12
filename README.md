# ToneShift

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

<img src="icon-512.png" alt="ToneShift icon: gold TS with a rewrite arrow on navy" width="128">

Rewrite text inline in any Android app, without giving up Gboard.
Website: https://swagat27.github.io/toneshift/

ToneShift is open source under the MIT License. You are free to use it, fork it, modify it, and share it, including for commercial use, as long as you keep the copyright notice in the LICENSE file. See [LICENSE](LICENSE) for the full text, and [PRIVACY.md](PRIVACY.md) for what the app does with your data.

ToneShift is a Flutter + Kotlin hybrid app that adds AI rewriting to the keyboard you already use. Highlight text anywhere and pick a tone from the popup menu, or tap a floating pill while typing. It uses your own Gemini API key, stored encrypted on your phone only.

## Download the APK

Go to the Releases page of this repo and download `app-release.apk` from the latest build, or download the `toneshift-release-apk` artifact from the latest GitHub Actions run (Actions tab, latest "Build ToneShift APK" run, Artifacts section).

The release contains only the APK. There is no AAB file in the release on purpose: an AAB cannot be installed on a phone, it is only for uploading to Google Play. The AAB for each build is in that workflow run's artifacts, under `toneshift-release-aab`.

### Why Play Protect warns, and the safe way past it

This is not a bug in the app, it is how Android treats any app that did not come from Google Play. Play Protect checks the developer's signing identity and reputation. Until recently ToneShift was signed with the **debug key** (`signingConfigs.debug` in `android/app/build.gradle`), which changes with every GitHub Actions run and is a publicly known key. Every build therefore looked like a brand new, unknown developer, so Play Protect blocked it and Samsung asked for "unknown source" permission again.

That is fixed from the next build on: releases are now signed with one persistent release keystore (see "Release signing" below), so the signature stays the same across updates and Play Protect can build reputation for it. The first install from GitHub will still show a warning, that is expected for any non-Play app, but updates after that should be smoother.

**Safe install, do this, do not turn Play Protect off:**

1. Samsung only: Settings, Security and privacy, Auto Blocker, turn it **off** for this install (Auto Blocker blocks sideloading entirely on Samsung phones). Turn it back on after if you like.
2. Download the APK in Chrome, tap it. When Android asks, allow "Install unknown apps" **for Chrome only**, not for every app.
3. If Play Protect says "Unsafe app blocked" or "Unknown app", tap **More details, then Install anyway**. That installs this one app, it does not disable Play Protect.
4. Do **not** turn off "Scan apps with Play Protect" globally, and do **not** disable Play Protect to install ToneShift. If you did that before, turn it back on: Play Store, profile icon, Play Protect, Settings, turn "Scan apps with Play Protect" back on.

**The proper fix, no warning at all:** publish to Google Play. That is the only distribution that fully removes the Play Protect prompt. The cheapest path is the Play Console Internal Testing track (free after the one-time $25 developer account, up to 100 testers, no public listing, fast review). Even faster for a few friends: Play Console, Internal App Sharing, upload the APK/AAB and share the link, it installs without the Play Protect warning and expires after 60 days. The workflow now also builds `app-release.aab` for Play uploads.

**What Play will ask for:** ToneShift uses an AccessibilityService, so Play requires an Accessibility declaration explaining why (rewriting text in the focused field, only on tap, no keystroke logging), an in-app prominent disclosure before opening Accessibility settings, and a privacy policy URL (in `PRIVACY.md`). Target SDK is 36 (Android 16), meeting Google Play's current requirement.

## Setup (2 minutes)

1. Get a free Gemini API key: open Google AI Studio (aistudio.google.com), sign in, Create API key. Copy it.
2. Open ToneShift, paste the key, tap Save key, then Test connection.
3. Popup menu (no extra permission needed): go to WhatsApp, Notes, Gmail, anywhere. Type something, highlight it, and look for ToneShift in the text selection popup. Tap it, pick Shorten, Formal, Grammar Fix, or any preset. The highlighted text is replaced in place.
4. Floating pill (optional, one permission): in ToneShift tap "Enable floating pill", find ToneShift in Settings, Accessibility, Installed apps, and turn it on.
   - Android 13/14 note for sideloaded apps: if the Accessibility toggle is greyed out, go to Settings, Apps, ToneShift, tap the 3 dots at the top right, tap "Allow restricted settings", then go back to Accessibility and enable it.
   - Now a small "TS Rewrite" pill appears when a text field is focused. Drag it to move it. Tap it, pick a tone, and the whole field is rewritten. Tap Undo to restore your original.

## The custom instruction trick

End any draft with `//` and an instruction, in either flow:

- `cant come today sick // formal excuse to professor`
- `kal meeting hai bhai bhoolna mat // make it polite and professional`
- `project is delayed by 2 days because vendor is late // polite email to client, add subject line`

Everything before `//` is the draft, everything after is the instruction for that one rewrite.

## Presets

Built in: Shorten, Formal, Grammar Fix, Professional Bullet, Polite No.

Open ToneShift to edit any preset's instruction, add your own (for example Hinglish, LinkedIn Post, WhatsApp Casual), or reset to defaults. The popup menu and the pill use your edited presets automatically.

## How it works

Architecture, 3 parts, no custom keyboard:

1. `ProcessTextActivity` (Kotlin): registers for `android.intent.action.PROCESS_TEXT`. Android shows it in every app's selection menu and replaces the highlighted text with the result we return.
2. `ToneShiftAccessibilityService` (Kotlin): watches for a focused editable field, shows a draggable pill using `TYPE_ACCESSIBILITY_OVERLAY` (so no draw-over-apps permission is needed), reads the field only when you tap a tone, and writes the rewrite back with `ACTION_SET_TEXT`. Undo keeps the last original in memory only.
3. Flutter dashboard (`lib/main.dart`): API key, presets, setup status, and usage log (mode and character counts only, never your text). It talks to the native layer over a MethodChannel (`com.toneshift/native`), and the native layer owns storage in `EncryptedSharedPreferences` (`SecureStore.kt`), so background pieces never need to wake Flutter.

Gemini call (`GeminiClient.kt`): model `gemini-3.5-flash-lite`, temperature 0.25, max 500 output tokens, and a strict system instruction: output only the rewritten text, no greetings, no explanations, no quotes, no markdown, preserve names, numbers, dates, and facts, preserve Hinglish unless Formal is asked for.

## Build it yourself

Prerequisites: Flutter SDK 3.50+, Android Studio or Android SDK (API 36), Java 17.

```bash
git clone https://github.com/swagat27/toneshift.git
cd toneshift
flutter pub get
flutter build apk --release
# APK at: build/app/outputs/flutter-apk/app-release.apk
```

Requires Android 8.0 (API 26) or newer (`minSdk 26`, `targetSdk 36`). Push to `main` to let GitHub Actions build, verify the release signature fingerprint, and publish a Release with the APK and `SHA256SUMS.txt`.

## Privacy and security

- Your API key is stored only in encrypted storage on your phone (`EncryptedSharedPreferences`, AES256-GCM, via Android Keystore). It is never in this repo, never sent anywhere except Google Gemini's API as the `x-goog-api-key` header. If encrypted storage ever fails, the app refuses to save the key instead of falling back to plaintext (older builds had a plaintext fallback, removed in Dec 2026). Note: `androidx.security:security-crypto` 1.1.0 is deprecated upstream and retained deliberately here for `EncryptedSharedPreferences` until a planned migration to DataStore + Tink. Backups are disabled for the app (`allowBackup=false`), and no cleartext traffic is allowed.
- **Honest limit: your text does leave your phone.** When you tap a tone, the selected / focused text is sent over HTTPS to Google Gemini (`generativelanguage.googleapis.com`, model `gemini-3.5-flash-lite`) and the rewrite comes back. That is the whole point of the app, but it means do not rewrite passwords, OTPs, bank details, or private messages you would not paste into an AI chatbot. The pill does not appear on fields Android marks as password fields or fields whose metadata/input type looks like OTP or PIN entry, and refuses to send text matching common code/secret patterns (heuristics are best-effort; the popup-menu flow warns and asks for confirmation on suspicious text).
- Text is sent to Gemini only when you tap a tone button. Nothing is read in the background, no keystrokes are logged. The AccessibilityService listens only for focus / window changes, not for every keystroke, and it reads the focused field only on tap.
- The usage log stores only the preset name, input/output character counts, time, and success or failure. Never the text itself. Rewrites are capped at 5,000 input characters per tap.
- No analytics, ads, or third-party trackers. The only network host is Google Gemini. No data is shared with ToneShift's developer: there is no server, the app talks directly from your phone to Google.
- Your Gemini API key is yours: restrict it in Google Cloud Console to the Gemini API only, and to this Android app (package `com.toneshift.toneshift` + the release SHA-1) if you can. If a key ever leaks, revoke it in AI Studio and make a new one.
- This is a personal sideloaded app, not a Play Store app. Review the Accessibility permission screen before enabling the pill, it is your phone and your call.

Full privacy policy: [PRIVACY.md](PRIVACY.md).

## License

ToneShift is open source under the MIT License. See [LICENSE](LICENSE).

That means anyone can use, copy, modify, and share it, including for commercial use, as long as they keep the copyright notice. There is no warranty: the software is provided as is. If someone forks it and breaks it, that is on them, not on you.

## Contributing

Issues and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for the short version:

1. Fork the repo, make your change on a branch, and open a pull request against `main`.
2. Keep changes small and focused, one thing per pull request.
3. Do not commit API keys, keystores, or `key.properties`. Those are git-ignored for a reason.
4. If you change the Kotlin or Flutter code, say how you tested it, the GitHub Actions build runs on every push to `main`.

## Release signing (maintainer only, do once)

The release keystore is the app's identity. Lose it and you can never update the installed app, you would have to uninstall and reinstall, losing the saved key and presets. Back it up in two safe places, never commit it, never share it in chat.

```bash
# On your own machine (Android Studio's keytool, or JDK keytool):
keytool -genkeypair -v -keystore toneshift-release.keystore \
  -alias toneshift -keyalg RSA -keysize 2048 -validity 10000
# Then base64 it (macOS: base64 -i toneshift-release.keystore)
base64 -w 0 toneshift-release.keystore > toneshift-release.keystore.b64
```

In GitHub, repo Settings, Secrets and variables, Actions, add:
`KEYSTORE_BASE64` (contents of the .b64 file), `KEYSTORE_PASSWORD`, `KEY_ALIAS` (`toneshift`), `KEY_PASSWORD`. Delete `toneshift-release.keystore.b64` right after uploading the secret (`*.b64` is also in `.gitignore`).

The workflow decodes the keystore, creates `android/key.properties`, builds the APK and the AAB, verifies the APK matches the pinned release signing certificate SHA-256 fingerprint, and publishes `SHA256SUMS.txt` with each release so downloads can be verified:

- Official signing certificate `SHA-1`: `44:98:96:6F:EF:8D:E8:A6:A8:F4:5C:0A:AF:CB:2E:44:9C:16:1D:63`
- Official signing certificate `SHA-256`: `D6:0C:F6:AD:4C:38:AE:C5:26:4C:7F:C5:68:F3:37:23:6F:61:AB:16:E4:ED:C6:73:3D:9A:9A:A3:B1:09:EB:A0`

If the secrets are missing or the certificate differs, the build fails on purpose instead of shipping an untrusted release.

To sign a local release build the same way, put the keystore at `android/app/toneshift-release.keystore` and create `android/key.properties` with the same four fields. Both files are git-ignored.

## Troubleshooting

- "Unsafe app blocked" / Play Protect warning: see "Why Play Protect warns" above. Tap More details, Install anyway. Do not turn Play Protect off globally.
- Samsung: install blocked with no prompt: Settings, Security and privacy, Auto Blocker, turn it off, then try again.
- "App not installed" when updating: the old build was debug-signed and the new one is release-signed (or vice versa). Uninstall the old ToneShift once, then install the new release build. After that one reinstall, updates will work normally because the key stays the same.
- ToneShift does not appear in the popup menu: highlight text in a normal editable field (Notes or WhatsApp), some apps like Chrome web pages and PDFs use their own selection menu. Try a different app first.
- Pill does not appear: check ToneShift is ON in Settings, Accessibility, Installed apps, then tap into a text field. Some banking apps block accessibility overlays.
- "API key is invalid (403)": create a fresh key in Google AI Studio, make sure you copied the whole key, save and test again in ToneShift.
- "Rate limit (429)": free Gemini keys have per-minute limits, wait 30 seconds and retry.
- Rewrite changed a name or date: it should not, the system prompt forbids it, but always give the result a quick glance before sending, same as any AI tool.

## Project structure

```
lib/main.dart                                                     Flutter dashboard
android/app/src/main/AndroidManifest.xml                          Both hooks registered here
android/app/src/main/kotlin/com/toneshift/toneshift/
  MainActivity.kt                                                 MethodChannel bridge to Flutter
  SecureStore.kt                                                  Encrypted key, presets, usage log
  SensitiveTextGuard.kt                                           Password, OTP, PIN, and secret heuristics
  GeminiClient.kt                                                 Gemini 3.5 Flash Lite call, // parsing, cleanup
  ProcessTextActivity.kt                                          Hook 1: selection popup menu
  ToneShiftAccessibilityService.kt                                Hook 2: floating pill, Undo
SECURITY.md                                                       Private security vulnerability reporting
android/app/src/main/res/layout/activity_process_text.xml         Popup sheet UI
android/app/src/main/res/layout/floating_pill.xml                 Pill UI
android/app/src/main/res/xml/accessibility_service_config.xml   Service config
.github/workflows/build-apk.yml                                   Automatic APK builds + Releases
```

Made for personal use by Swagat Baghel.
