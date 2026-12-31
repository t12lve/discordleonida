**Discord Lite as an app on your in-game phone in GTA 6.** Read and send real messages in Leonida, receive in-game HUD notifications even when your phone is put away, and keep your FPS intact.

> 📖 **Interactive Discord-style Guide & QR Code Zoom Tutorial:** **https://t12lve.github.io/discordleonida/**  
> **Official fork of [CodeChrisB/DiscordPhoneMod](https://github.com/CodeChrisB/DiscordPhoneMod) (`DiscordLeonida Lite v0.9.3`)** — original mod & architecture by **CodeChrisB**. This fork adds a **Lite performance mode** (voice calls & screen sharing disabled by default), **CPU WebView2 rendering by default** (with a CPU / GPU choice in the installer to avoid GPU / DLSS Frame Gen conflicts), **adaptive frame capture & push events**, **in-game notifications while the phone is put away**, optional **other-mods hotkey pause**, custom pink-violet **Leonida Croc** phone icon, Onyx mobile UI chrome, QR-code zoom-out (`0.75` / `0.65` with auto-reset after login), turnkey Inno Setup 6 / portable installers, and explicit attribution/licensing notices (see [NOTICE.md](NOTICE.md)).

![Login, menu and controls](pictures/screens.png)

## Features

- Opens Discord and nothing else, links to other websites are refused
- **Lite performance mode (default):** voice calls and screen sharing are disabled to maximize FPS
- **CPU renderer by default (CPU / GPU choice in the installer):** avoids GPU / WDDM / DLSS Frame Generation conflicts (`plugins\phone_discord.ini`)
- **In-game notifications while the phone is put away:** native GTA VI HUD alerts when a Discord DM or mention arrives (toggleable in the menu or `.ini`)
- **QR-code login zoom-out** (`Ctrl -` incl. AZERTY `6`, or `LB` on controller, or via Menu > Lite & Display > Zoom) with automatic reset to `100%` after login
- Type with your keyboard, or with the on-screen keyboard on a controller
- Upload photos from the phone's camera roll
- Works alongside [Real Web Browser](https://github.com/CodeChrisB/BrowserMod) and ForzaVICE, with its own login

## Controls

| Action | Keyboard | Controller |
|---|---|---|
| Move the cursor | Mouse / arrow keys | Left stick / D-pad |
| Click | Left click / Enter | A |
| Select text | Hold left click and move | Hold A and move |
| Scroll | Mouse wheel / Page Up, Page Down | Right stick |
| Zoom (zoom out on login for QR code) | Ctrl and + / - / 0 (AZERTY `6` supported) | RB / LB |
| Back | Right click / Backspace | Tap B |
| Menu (Notifications, Zoom, Lite status) | Home | Tap Y |
| On-screen keyboard | - | X |
| Reload | F5 | In the menu |
| Close | End | Hold B |

Camera (file upload > "Take photo"):

| Action | Keyboard / mouse | Controller |
|---|---|---|
| Photo | Left click | A |
| Start / stop a video | V | Y |
| Turn the phone | R | X |
| Zoom | Mouse wheel | LT / RT |
| Filter | Left / right arrow | D-pad left / right |
| Run (while filming) | Shift | X |
| Back | Right click | B |

## You need

- Game build 1.0.2.1
- VISE 1.1.0 or newer. 1.2.2 or newer is recommended, and needed with Darner and Larp More Better (LMB)
- Microsoft Edge WebView2 Runtime (already on Windows 11)
- A Discord account

## Install

- **Turnkey Windows installer (recommended):** build or run `dist\DiscordLeonida-Setup-v0.9.3.exe` (`python outils/empaqueter.py`). Auto-detects Tequila (Classic & Native), VODKA, Darner, LMB and Beddie, checks your installed VISE version (`>= 1.2.2`) and Edge WebView2 Runtime, only pre-checks missing or outdated dependencies, and lets you choose **CPU (recommended)** or **GPU** rendering.
- **Portable / manual install:** close the game, then run `Installer.cmd` (or `powershell -File installer.ps1 -Renderer cpu|gpu`). Start the game, open **Discord** on the phone and log in once (press `Ctrl -` or `LB` on the login screen to show Discord's QR code).

## Configuration (`plugins\phone_discord.ini`)

```ini
[discordleonida]
renderer = cpu           ; cpu (recommended: zero GPU / DLSS FG conflict) or gpu
mode = lite              ; lite (chat + notifications, calls/screen share off) or full
notifications = true     ; in-game HUD alerts while the phone is put away
block_other_mods = false ; pause other mods' keyboard shortcuts while Discord is open (toggleable in-app)
```

## Good to know

- Calls and screen sharing are little tested in this app. Please report problems as a GitHub issue.
- Files behind download links do not open or save yet.
- Never share your "phone_discord_data" folder. It holds your login.
- Discord is real. Watch what is on screen when you record or stream.
- Photo uploads: The photos are looked for in the data folder of your runner (VODKA, also portable, LMB, Darner and others; made and tested with VODKA).
- Single player only. Unofficial fan project, not connected to Rockstar or Discord. The Discord name and logo are trademarks of Discord Inc.

## Credits & License

- **Upstream project:** [CodeChrisB/DiscordPhoneMod](https://github.com/CodeChrisB/DiscordPhoneMod) © CodeChrisB (no upstream license file present at fork time — all upstream rights remain with CodeChrisB).
- **Fork modifications (`t12lve/discordleonida`):** UI chrome redesign, QR-code zoom-out step, installers, and fork docs are offered under the **MIT License** — see [NOTICE.md](NOTICE.md) for full license text and third-party notices (WebView2 SDK, VISE, Bundle Vice).
