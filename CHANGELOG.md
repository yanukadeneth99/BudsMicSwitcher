# Changelog

All notable changes to this project are listed here. Versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added

- Product website in `website/` for budsmicswitcher.yashura.io.
- Ko-fi support links (website, README, GitHub Sponsor button) to fund a signed one-click download.
- Website FAQs: what to do if a call app isn't supported, and why installing uses Terminal commands.
- One-click "Copy prompt" buttons for AI assistants: install, safety review and uninstall (website and README).
- FAQs for people without git, and for checking the code is legit and private.
- Launch image for X (`branding/x-post.png`, source `branding/x-post.html`).
- SEO and AI-search (GEO) setup: structured data (app, how-to, FAQ), full social tags, llms.txt, AI crawlers allowed in robots.txt.

### Changed

- Website works on every screen size: no sideways scrolling on phones or tablets, wrapping commands, stacked prompt buttons, and a portrait before/after picture for phones.
- Website footer: "Made with ❤️ by Sunny".
- README rewritten to lead with a simple before/after picture; technical details moved into collapsible sections.
- The project now takes issues only, not pull requests.

## [1.0.0] - 2026-11-28

### Added

- Menu-bar app that keeps Bluetooth earbuds in stereo by using the built-in mic, and switches to the earbuds' mic only while a call app is recording.
- Detection for Zoom, Microsoft Teams, Discord, Slack, FaceTime, WhatsApp, Telegram, and the Chrome, Safari, Arc, Brave, Edge and Firefox browsers.
- `--status` command that shows devices, apps using a mic, and what the app would do.
- `install.sh` (starts at login) and `uninstall.sh`.
- User guide PDF, logo and app icon.
