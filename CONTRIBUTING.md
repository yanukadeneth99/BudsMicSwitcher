# Contributing to BudsMicSwitcher

Thanks for helping! This project is small on purpose. Please keep changes simple and easy to read.

## Report a bug

Open an issue and include:

- your macOS version and earbud or headset model,
- what you expected and what happened,
- the output of `BudsMicSwitcher --status` taken while the problem is happening.

## Add a call app

1. Start a call in the app, then run `~/Applications/BudsMicSwitcher.app/Contents/MacOS/BudsMicSwitcher --status`.
2. Copy the bundle ID shown under "Apps using a mic now".
3. Add it to `callAppPrefixes` in `Sources/main.swift` with a short comment naming the app.
4. Run `./install.sh` and test a real call.

## Pull requests

- One change per pull request, with a clear title.
- Build with `./build.sh` before opening it; it must compile with no errors.
- Every code change gets a short comment saying **what** it does and **why**, written for a new developer.
- No new dependencies, frameworks or network access.
- Describe how you tested it (which Mac, which earbuds, which call app).

## Code of conduct

By taking part you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).
