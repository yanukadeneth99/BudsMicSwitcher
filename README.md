<p align="center">
  <img src="branding/logo.png" width="120" alt="BudsMicSwitcher logo">
</p>

<h1 align="center">BudsMicSwitcher</h1>

<p align="center"><b>Your Bluetooth earbuds sound muffled on your Mac? This fixes it.</b><br>A tiny free app that keeps your music in full stereo and lends your earbuds' mic to calls only.</p>

<p align="center">
  <a href="#install"><img src="https://img.shields.io/badge/Install-3%20steps-FF6A3D" alt="Install in 3 steps"></a>
  <img src="https://img.shields.io/badge/macOS-14.2%2B-14110F" alt="macOS 14.2+">
  <a href="LICENSE"><img src="https://img.shields.io/badge/free-open%20source-8C7F75" alt="Free and open source"></a>
  <a href="https://ko-fi.com/yanukadeneth99"><img src="https://img.shields.io/badge/Ko--fi-support-FF6A3D?logo=kofi&logoColor=white" alt="Support on Ko-fi"></a>
</p>

<p align="center">
  <img src="docs/hero.svg" alt="Without the app, music sounds muffled whenever an app has the earbuds' mic open. With the app, music stays in full stereo and the earbuds' mic is used only during calls." width="100%">
</p>

## What you get

- 🎧 **Music sounds great.** Your earbuds stay in full stereo while you listen.
- 🎤 **Calls just work.** Join Zoom, Meet, Teams or Discord and your earbuds' mic turns on.
- 🪄 **Fully automatic.** It switches by itself and starts when your Mac starts.
- 🔒 **Private.** It never records or listens, and it never goes online.
- 🎧 **Any earbuds.** Works with any Bluetooth earbuds or headset.

## Install

> ✨ **Use an AI assistant?** Paste one prompt into a tool that can run commands on your Mac (like Claude Code, Codex or Cursor) and it installs everything for you.
>
> <details><summary><b>Show the install prompt</b> (use the copy button on the box)</summary>
>
> ```text
> Please install BudsMicSwitcher on my Mac for me. It's a free, open-source menu-bar app: https://github.com/yanukadeneth99/BudsMicSwitcher
>
> 1. Check my macOS version is 14.2 or newer (run: sw_vers).
> 2. Check git works (run: git --version). If it doesn't, run: xcode-select --install, then tell me to click "Install" in the popup and wait until it finishes. This installs Apple's free developer tools, which include git.
> 3. Download the code into my home folder: git clone https://github.com/yanukadeneth99/BudsMicSwitcher.git ~/BudsMicSwitcher
> 4. Before running anything, read ~/BudsMicSwitcher/install.sh, build.sh and Sources/main.swift, and tell me in two or three plain sentences what they do and whether anything looks unsafe.
> 5. If it looks fine, run: ~/BudsMicSwitcher/install.sh (never with sudo).
> 6. Confirm it's running with: ~/Applications/BudsMicSwitcher.app/Contents/MacOS/BudsMicSwitcher --status
> 7. Remind me to set the microphone in my call apps (Zoom, Discord, Meet, Teams) to "Same as System" or "Default".
>
> Explain each step simply. I'm not technical.
> ```
>
> </details>

Or do it yourself. Open the **Terminal** app on your Mac and paste these, one at a time:

```bash
xcode-select --install
```

```bash
git clone https://github.com/yanukadeneth99/BudsMicSwitcher.git
```

```bash
cd BudsMicSwitcher && ./install.sh
```

When it says **Installed**, a 🎧 icon shows up in your menu bar. That's it.

**No git?** No problem: the first command installs Apple's free developer tools, and git comes with them. Check with `git --version`.

📄 **Prefer pictures?** Follow the [step-by-step guide (PDF)](docs/BudsMicSwitcher-User-Guide.pdf).

> **Why commands instead of a download?** Apple only lets an app open without warnings if it's signed with a paid developer account ($99/year). Until then, these commands build the app on your own Mac from this public code, which macOS trusts. [Help fund a one-click download ☕](#support-the-project)

## One quick setting

In your call app, set the microphone to **"Same as System"** or **"Default"**.

| App | Where |
|---|---|
| Zoom | Settings → Audio → Microphone → **Same as System** |
| Discord | User Settings → Voice & Video → Input Device → **Default** |
| Google Meet | ⋮ → Settings → Audio → Microphone → **Default** |

## The menu-bar icon

| Icon | Means |
|---|---|
| 🎧 | No call. Your music is in full stereo. |
| 🎤 | You're on a call. Your earbuds' mic is on. |
| ⏸ | You paused it from the menu. |

## Remove it

```bash
cd BudsMicSwitcher && ./uninstall.sh
```

---

## For the curious

<details>
<summary><b>Is it safe? How can I check the code is legit?</b></summary>

<br>

You don't have to trust us. The whole app is one file, [Sources/main.swift](Sources/main.swift), with a plain-English comment on every part. Your Mac builds the app from that same public code, so what you read is what runs. It never opens a network connection, never reads audio, and needs no admin rights.

Want a second opinion? Paste this into any AI assistant that can read web pages (like ChatGPT, Claude or Gemini):

```text
Please check whether this open-source Mac app is safe and respects my privacy before I install it: https://github.com/yanukadeneth99/BudsMicSwitcher

Read Sources/main.swift, install.sh, uninstall.sh, build.sh and .github/workflows/build.yml, then answer in plain language:
1. Does it record, store or send any audio?
2. Does it connect to the internet or send any data anywhere?
3. What files does it create or change on my Mac, and does it need admin (sudo) rights?
4. Does it download or run anything hidden at install time?
5. Your overall verdict: is it safe to install, and why?

Quote the exact lines of code that back up each answer. I'm not technical, so keep it simple.
```
</details>

<details>
<summary><b>Why do earbuds sound bad when the mic is on?</b></summary>

<br>

Bluetooth earbuds have two modes. **A2DP** plays stereo music but has no mic. **HFP** turns the mic on, but sound drops to mono at 16 kHz. When any app on your Mac opens the earbuds' mic, macOS switches to HFP. Every Bluetooth headset without LE Audio works this way.

```
Earbuds mic NOT in use  →  A2DP  →  🎧 stereo, full quality
Earbuds mic in use      →  HFP   →  📞 mono, 16 kHz, muffled
```

Getting both at once needs **Bluetooth LE Audio (LC3)** on both the earbuds and the computer. Most earbuds don't have it, and macOS doesn't offer it for regular headphones. Earbud firmware is closed, and macOS doesn't let apps add new Bluetooth modes. So the best fix today is to keep the earbuds' mic closed except during calls.
</details>

<details>
<summary><b>How does it work?</b></summary>

<br>

Once a second, the app asks macOS (CoreAudio) two questions. Is sound going to a Bluetooth device? Is a known call app recording right now? Then it sets the system's default input to the earbuds' mic during a call, or to the built-in mic otherwise. All of the logic is in `decide()` in [Sources/main.swift](Sources/main.swift), a single file of about 240 lines.

It needs no microphone permission. It reads only *which* apps are using a mic, never the audio.
</details>

<details>
<summary><b>Which call apps are supported?</b></summary>

<br>

Zoom, Microsoft Teams, Discord, Slack, FaceTime, WhatsApp and Telegram, plus calls in Chrome, Safari, Arc, Brave, Edge and Firefox (Google Meet and other web calls). Because browsers are included, any website that uses your mic also gets the earbuds' mic.
</details>

<details>
<summary><b>My call app isn't detected</b></summary>

<br>

During a call, run:

```bash
~/Applications/BudsMicSwitcher.app/Contents/MacOS/BudsMicSwitcher --status
```

It shows which apps are using a mic. Open an issue with that ID, or add it to `callAppPrefixes` in [Sources/main.swift](Sources/main.swift) and run `./install.sh` again. The log is at `~/Library/Logs/BudsMicSwitcher.log`.
</details>

<details>
<summary><b>What does the installer change on my Mac?</b></summary>

<br>

Only things inside your home folder: the app in `~/Applications`, a login item in `~/Library/LaunchAgents`, and a log in `~/Library/Logs`. No admin rights needed. `./uninstall.sh` removes all of it. See [SECURITY.md](SECURITY.md) for details.
</details>

## Support the project

Right now you install BudsMicSwitcher with Terminal commands. A **$99/year Apple Developer account** would let us sign the app, so you could just download it and open it.

<a href="https://ko-fi.com/yanukadeneth99"><img src="https://img.shields.io/badge/☕%20Support%20on%20Ko--fi-FF6A3D?style=for-the-badge" alt="Support on Ko-fi"></a>

BudsMicSwitcher stays free and open source either way.

## Feedback

Found a bug or want another call app supported? [Open an issue](https://github.com/yanukadeneth99/BudsMicSwitcher/issues) or email [hello@yashura.io](mailto:hello@yashura.io). This project takes issues but not pull requests; see [CONTRIBUTING.md](CONTRIBUTING.md).

## Author

Made by **YASHURA** · [hello@yashura.io](mailto:hello@yashura.io) · [MIT License](LICENSE)

🌐 Website: [budsmicswitcher.yashura.io](https://budsmicswitcher.yashura.io)
