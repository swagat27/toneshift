# Contributing to ToneShift

Thanks for wanting to help. ToneShift is a small personal project, so the process is intentionally light.

## How to contribute

1. Fork the repo and create a branch for your change.
2. Make one focused change per pull request.
3. Open a pull request against `main` and describe what changed and how you tested it.

## What makes a good pull request

- Small and focused. A bug fix, a preset improvement, a clearer README line, or a better error message are all welcome.
- Say how you tested it. The GitHub Actions build runs on every push to `main`, but it cannot test the app on a real phone, so say what you tried on device if you did.
- Match the existing style. Flutter code follows `flutter_lints`, Kotlin follows the existing files in `android/app/src/main/kotlin/`.
- Do not change the app's privacy promises without saying so plainly in the pull request: no new network hosts, no analytics, no background reading, no keystroke logging.

## What not to commit

- No API keys, no keystores, no `key.properties`. Those are git-ignored for a reason.
- No personal data, no screenshots with real messages, no test data with real names or numbers.

## Reporting bugs

Open an issue with what you tapped, what you expected, and what happened instead. Include your Android version and the ToneShift build number if you can.

## Security issues

If you find a security problem, please do not open a public issue about it. Use GitHub's private vulnerability reporting on this repo (Security tab, Report a vulnerability), or contact the maintainer through the repo. Give enough detail to reproduce it and allow time for a fix before disclosing it publicly.

## License

By contributing, you agree that your contribution will be licensed under the MIT License, the same license as the rest of ToneShift. See [LICENSE](LICENSE).
