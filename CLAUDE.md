# BudsMicSwitcher

A menu-bar app for macOS 14.2+ that keeps Bluetooth earbuds in stereo (A2DP) mode by using the built-in mic, and switches the input to the earbuds' mic only while a call app is recording. Built for CMF Buds 2 Plus, but it works for any Bluetooth headset.

## Why it exists

When any app opens a Bluetooth Classic headset's mic, macOS moves the headset to HFP (mono, 16 kHz). This can't be fixed on the earbud side: the CMF Buds 2 Plus have no LE Audio, the firmware is closed, and macOS doesn't let apps add Bluetooth profiles. So the app avoids opening the earbuds' mic except during calls.

## Flow

- `Sources/main.swift` is the only source file. `decide()` holds the whole rule. `AppDelegate.check()` runs it every second and changes the default input only when it differs.
- Call detection uses CoreAudio process objects (`kAudioHardwarePropertyProcessObjectList` + `kAudioProcessPropertyIsRunningInput`). This needs macOS 14.2+ and no mic permission.
- The app only acts when the default output is a Bluetooth device. The headset mic is found by matching the output device's name.
- `build.sh` compiles with plain `swiftc` (no Xcode project) and ad-hoc signs. `install.sh` adds a LaunchAgent `io.yashura.budsmicswitcher`. `uninstall.sh` removes it.

## Gotchas

- Compiled with `-swift-version 5`; the Swift 6 language mode's strict concurrency rejects the top-level AppKit setup.
- Call apps must use "Same as System" (or the default mic) for their mic setting. If an app has a specific mic picked, switching the system default does nothing for it.
- Browsers are in the call list (for Google Meet), so any website using the mic also switches to the earbuds' mic.
- Safari records the mic in `com.apple.WebKit.GPU`, not `com.apple.Safari`.
- Use `BudsMicSwitcher --status` to see the bundle IDs of apps using the mic, then add missing ones to `callAppPrefixes`.
- `branding/logo.svg` is the source of the logo. `branding/make-icon.sh` turns it into `branding/logo.png` and `Assets/AppIcon.icns` (needs Google Chrome).
- `docs/guide.html` is the source of the consumer PDF. `docs/make-pdf.sh` prints it to `docs/BudsMicSwitcher-User-Guide.pdf` (needs Google Chrome). Re-run it after editing the guide.

## Release rules

- Author is YASHURA (hello@yashura.io). Bundle ID and LaunchAgent label are `io.yashura.budsmicswitcher`.
- When releasing, bump the version in `Sources/main.swift` (`appVersion`), `build.sh` (`CFBundleShortVersionString`), `docs/guide.html`, and `CHANGELOG.md`.
- The CI workflow pins actions by commit hash; keep it that way when updating.

## Website

- `website/` is the product page for https://budsmicswitcher.yashura.io: one static `index.html`, no build step. Hosted on Coolify: Static build pack, Base Directory `/website`, served by Nginx, no build step.
- `website/assets/` holds copies of `branding/logo.png`, `docs/hero.svg` and `docs/hero-mobile.svg` (portrait version shown on phones via `<picture>`) so the folder works on its own. Re-copy them when the originals change. `og.png` is the 1200x630 social preview image.
- SEO/GEO: `index.html` has meta, Open Graph and Twitter tags plus one JSON-LD `@graph` (Organization, WebSite, SoftwareApplication, HowTo, FAQPage). The FAQPage answers must match the visible FAQ word for word; regenerate them when the FAQ changes. `llms.txt` is a plain-text summary for AI assistants; `robots.txt` allows AI crawlers by name. Update `dateModified` and sitemap `lastmod` on changes.
- The install commands appear in README, `docs/guide.html` and `website/index.html`; keep all three in sync.
- The AI prompts (install, safety review, uninstall) live once in `website/index.html` as hidden `<pre id="prompt-…">` blocks; every "Copy prompt" button points at one with `data-target`. The install and review prompts are also copied into README code blocks; keep them identical.

## Contributions

- This project takes issues only, no outside pull requests (see CONTRIBUTING.md and the PR template). Don't write docs that invite PRs.

## Donations

- Ko-fi: https://ko-fi.com/yanukadeneth99 (website Support section, README, `.github/FUNDING.yml`). Goal is the $99/year Apple Developer account so the app can ship as a signed, notarized download.
- Ko-fi has no read API for totals, only payment webhooks, so the website shows no live progress bar.
