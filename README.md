<p align="center">
  <img src="branding/logo.png" width="128" alt="BudsMicSwitcher logo">
</p>

<h1 align="center">BudsMicSwitcher</h1>

<p align="center">Keep your Bluetooth earbuds sounding great on a Mac. Use their mic only when you're on a call.</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-FF6A3D" alt="MIT License"></a>
  <img src="https://img.shields.io/badge/macOS-14.2%2B-14110F" alt="macOS 14.2+">
  <img src="https://img.shields.io/badge/Swift-single%20file-8C7F75" alt="Swift">
</p>

---

## The problem

When an app on your Mac uses your Bluetooth earbuds' microphone, macOS switches the earbuds into "headset mode" (HFP). Music then plays in **mono at 16 kHz**, which sounds hollow and muffled. Bluetooth Classic works this way, so every non-LE-Audio headset is affected, not just one brand.

```
Earbuds mic NOT in use  →  A2DP  →  🎧 stereo, full quality
Earbuds mic in use      →  HFP   →  📞 mono, 16 kHz, muffled
```

## What BudsMicSwitcher does

A tiny menu-bar app that picks the right microphone for you, automatically:

```
Listening to music, videos, anything  →  MacBook mic  →  🎧 earbuds stay in stereo
Zoom / Meet / Teams / Discord call    →  earbuds mic  →  🎤 only while the call lasts
Call ends                             →  MacBook mic  →  🎧 back to full quality
```

- Works with any Bluetooth earbuds or headset (built and tested with CMF Buds 2 Plus).
- Needs no microphone permission and never records or listens to audio. It only reads *which* apps are using a mic.
- No network access, no analytics, no settings files. One Swift source file you can read in five minutes.

## Install

You need macOS 14.2 or newer. Open **Terminal** and run these three commands:

```bash
xcode-select --install
```

```bash
git clone https://github.com/yanukadeneth99/BudsMicSwitcher.git
```

```bash
cd BudsMicSwitcher && ./install.sh
```

The first command installs Apple's free developer tools; skip it if you already have them. The last command builds the app, copies it to `~/Applications`, and starts it at every login. A 🎧 icon appears in your menu bar.

📄 A step-by-step guide with pictures is in [docs/BudsMicSwitcher-User-Guide.pdf](docs/BudsMicSwitcher-User-Guide.pdf).

## Use it

| Menu-bar icon | Meaning |
|---|---|
| 🎧 `headphones` | No call. MacBook mic is used, earbuds stay in stereo. |
| 🎤 `mic` | A call app is using the mic. Earbuds mic is used. |
| ⏸ `pause` | You paused switching from the menu. |

In each call app, set the microphone to **"Same as System"** (or "Default"). If an app has a specific mic picked, BudsMicSwitcher can't move it.

Supported call apps: Zoom, Microsoft Teams, Discord, Slack, FaceTime, WhatsApp, Telegram, and the Chrome, Safari, Arc, Brave, Edge and Firefox browsers (for Google Meet and other web calls).

## Uninstall

```bash
cd BudsMicSwitcher && ./uninstall.sh
```

## Troubleshooting

**My call app isn't detected.** During a call, run:

```bash
~/Applications/BudsMicSwitcher.app/Contents/MacOS/BudsMicSwitcher --status
```

It prints the apps using a mic. Open an issue with that ID, or add it to `callAppPrefixes` in [Sources/main.swift](Sources/main.swift) and run `./install.sh` again.

**Where is the log?** `~/Library/Logs/BudsMicSwitcher.log`, with one line for every switch.

## Why not just fix the earbuds?

Getting stereo music and the mic at the same time needs **Bluetooth LE Audio (LC3)** on both the earbuds and the computer. Most earbuds don't have it, and macOS doesn't offer it for regular headphones. The earbud firmware is closed, and macOS doesn't let apps add new Bluetooth modes. Avoiding the mic switch except during calls is the best fix possible today.

## How it works

Once a second, the app asks CoreAudio two things: is the sound going to a Bluetooth device, and is a known call app recording right now? It then sets the system's default input to the earbuds' mic or the built-in mic. All of the logic is in `decide()` in [Sources/main.swift](Sources/main.swift).

## Contributing

Bug reports and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md). Security issues: see [SECURITY.md](SECURITY.md).

## Author

Made by **YASHURA** · [hello@yashura.io](mailto:hello@yashura.io)

Released under the [MIT License](LICENSE).
