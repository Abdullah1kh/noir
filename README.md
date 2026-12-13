<p align="center">
  <img src="docs/screenshots/hero.png" alt="Noir — a fast, native, all-black YouTube Music player for macOS" width="100%">
</p>

<p align="center">
  <b>A fast, native, all-black YouTube Music player for your Mac.</b><br>
  No Electron. No web wrapper. Free and open source.
</p>

<p align="center">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-white?style=flat-square&labelColor=000"></a>
  <img alt="macOS 15.4+" src="https://img.shields.io/badge/macOS-15.4%2B-white?style=flat-square&labelColor=000&logo=apple">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-white?style=flat-square&labelColor=000&logo=swift">
  <img alt="Apple silicon" src="https://img.shields.io/badge/Apple%20silicon-native-white?style=flat-square&labelColor=000">
  <a href="https://github.com/Abdullah1kh/noir/stargazers"><img alt="GitHub stars" src="https://img.shields.io/github/stars/Abdullah1kh/noir?style=flat-square&labelColor=000&color=white"></a>
</p>

---

## Why Noir?

Most YouTube Music apps for the Mac are the website in a window. They're slow to open, heavy on memory and never feel like a real Mac app.

**Noir is different.** It's written in Swift and SwiftUI and talks to YouTube Music directly, so it opens fast, scrolls smoothly and feels at home on macOS. The design is pure black: big artwork, bold type and nothing in your way.

## ✨ Features

| | |
|---|---|
| 🖤 **All-black design** | True black window, rounded dark panels, white highlights, big artwork and bold type. |
| ⚡ **Native and fast** | SwiftUI on Apple silicon. No Electron, no wrapped website, low memory use. |
| 🏠 **Smart Home** | A time-of-day greeting with one-click tiles for your recent albums and playlists. |
| 🔎 **Browse all** | Colourful genre tiles (Bollywood, Punjabi, Sufi, Pop, Hip-Hop, Chill and more) one click from Search. |
| 🎤 **Artist pages** | Full-width photo banners, huge names and one-tap shuffle play. |
| 📊 **My Stats (private)** | Your top songs, top artists and listening time for this week, this month or all time. Stored **only on your Mac**. |
| 🔁 **Listen Again** | Your recently played albums and playlists in the sidebar. |
| 🎛 **Full player** | Shuffle, repeat, queue, synced lyrics, AirPlay, mini player and video mode. |
| ⌨️ **Mac-first** | Media keys, Now Playing in Control Center, AppleScript and Shortcuts support. |
| ✨ **On-device AI commands** | Type "play some chill music" or "what's in my queue?". Runs on Apple Intelligence, on your Mac. |

## 📸 Screenshots

<table>
  <tr>
    <td><img src="docs/screenshots/home.png" alt="Home"></td>
    <td><img src="docs/screenshots/playlist.png" alt="Playlist"></td>
  </tr>
  <tr>
    <td align="center"><b>Home</b>: greeting and quick picks</td>
    <td align="center"><b>Playlist</b>: big header and track list</td>
  </tr>
  <tr>
    <td><img src="docs/screenshots/artist.png" alt="Artist"></td>
    <td><img src="docs/screenshots/search.png" alt="Search"></td>
  </tr>
  <tr>
    <td align="center"><b>Artist</b>: full-width banner</td>
    <td align="center"><b>Search</b>: Browse all</td>
  </tr>
</table>

## 🚀 Get started (free)

Noir is free and open source. You build it once on your Mac; it takes a few minutes.

### Requirements

- A Mac with **macOS 15.4 or later** (Apple silicon recommended)
- **Xcode** from the Mac App Store (free), opened once so it can finish installing its tools
- A Google account (YouTube Music Premium recommended)

### 1. Download the code

```bash
git clone https://github.com/Abdullah1kh/noir.git
cd noir
```

### 2. Build the app

```bash
./Scripts/build-app.sh release
```

The finished app is at `.build/app/Kaset.app`.

### 3. Install it

```bash
ditto .build/app/Kaset.app /Applications/Noir.app
open /Applications/Noir.app
```

### 4. Sign in

Click **Sign in** at the bottom of the sidebar and sign in on Google's own page. Noir never sees your password.

<details>
<summary><b>Optional: stay signed in across rebuilds</b></summary>

<br>

By default, the build is signed with a throwaway ("ad-hoc") signature. macOS ties your saved sign-in to that exact build, so after you rebuild you'll need to sign in again or approve a Keychain prompt.

To avoid that, sign builds with a certificate:

- **Easiest:** open **Xcode → Settings → Accounts**, add your Apple ID (free) and create an **Apple Development** certificate under *Manage Certificates*. `build-app.sh` picks it up automatically.
- **Or** use any code-signing identity in your Keychain:

```bash
security find-identity -p codesigning          # list your signing identities
KASET_SIGNING=dev APP_IDENTITY="<identity name or SHA-1>" ./Scripts/build-app.sh release
```

When macOS asks whether Noir may use its saved sign-in, choose **Always Allow**.
</details>

## 🔒 Privacy

- **You sign in on Google's own page.** Noir never sees or stores your password.
- **Your session stays on your Mac**, in the macOS Keychain and the app's sandboxed storage.
- **No tracking, no analytics, no ads SDKs**, and no servers of ours. The app talks to Google's YouTube Music servers and nothing else.
- **My Stats is local only.** Your listening history for stats is saved in the app's sandbox and never uploaded. You can clear it from the My Stats page at any time.
- **AI commands run on-device** with Apple Intelligence.

## ❓ FAQ

**Is it really free?**
Yes. Noir is open source under the MIT licence. There's nothing to buy.

**Do I need YouTube Music Premium?**
You can browse and play as a guest, and sign in to see your library and playlists. Premium is recommended, and Noir works great with it.

**Why do I have to build it myself?**
It's a free project without a paid Apple developer account, so there's no notarized download yet. Building from source takes a few commands, shown above.

**Something stopped working after a YouTube change. Why?**
Noir uses the same web interfaces the YouTube Music site uses, and Google sometimes changes them. Open an issue and it'll get fixed.

**Google says "This browser or app may not be secure".**
That's Google's own sign-in check, and it's usually temporary. Wait a while and try again.

## 🤝 Contributing

Issues and pull requests are welcome. If you've found a bug or have an idea, [open an issue](https://github.com/Abdullah1kh/noir/issues).

For development:

```bash
swift build                                   # build
swift test --skip KasetUITests --no-parallel  # run the unit tests
```

## ⭐ Like it?

If Noir makes your Mac sound better, **give it a star**. It helps other people find it.

## ⚖️ Disclaimer

Noir is an independent, unofficial project. It is **not affiliated with, endorsed by or sponsored by Google LLC, YouTube or YouTube Music**. "YouTube" and "YouTube Music" are trademarks of Google LLC. Use Noir in line with YouTube's Terms of Service.

## 📄 Licence

[MIT](LICENSE)
