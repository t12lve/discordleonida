**Discord as an app on your in-game phone in GTA 6.** Chat, join calls and share your gameplay while you walk or drive in Leonida.

> **Official fork of [CodeChrisB/DiscordPhoneMod](https://github.com/CodeChrisB/DiscordPhoneMod) (`DiscordLeonida`)** — original mod & architecture by **CodeChrisB**. This fork adds an Onyx mobile UI chrome calibrated for the 3D handset screen, QR-code login zoom-out (`0.75` / `0.65`), turnkey Inno Setup 6 / portable installers, and explicit attribution/licensing notices (see [NOTICE.md](NOTICE.md)).

![Login, menu and controls](pictures/screens.png)

## Features

- Opens Discord and nothing else, links to other websites are refused
- Type with your keyboard, or with the on-screen keyboard on a controller
- Join calls and **share your gameplay with sound**
- Use the gameplay or the phone's Camera app as your webcam
- **Leave & keep Discord:** put the phone away and stay in the call
- **Take photos and videos in the app** and send them: zoom, filters, upright or sideways, walk and run while filming
- Upload photos from the phone's camera roll
- Use it with the mouse
- Works next to [Real Web Browser](https://github.com/CodeChrisB/BrowserMod), with its own login

## Controls

| Action | Keyboard | Controller |
|---|---|---|
| Move the cursor | Mouse / arrow keys | Left stick / D-pad |
| Click | Left click / Enter | A |
| Select text | Hold left click and move | Hold A and move |
| Scroll | Mouse wheel / Page Up, Page Down | Right stick |
| Zoom (zoom out on login for QR code) | Ctrl and + / - | RB / LB |
| Back | Right click / Backspace | Tap B |
| Menu | Home | Tap Y |
| On-screen keyboard | - | X |
| Reload | F5 | In the menu |
| Close | End | Hold B |
| **Leave, stay in the call** | Hold Y | Hold Y |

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

- **Turnkey Windows installer (recommended):** build or run `dist\DiscordLeonida-Setup-v0.9.2.exe` (`python outils/empaqueter.py`). Auto-detects Tequila (Classic & Native), VODKA, Darner, LMB and Beddie, checks your installed VISE version (`>= 1.2.2`) and Edge WebView2 Runtime, and only pre-checks missing or outdated dependencies.
- **Portable / manual install:** close the game, then run `Installer.cmd` (or copy `plugins\phone_discord.asi`, `scripts\phone_discord.luau` and `scripts\phone_discord\` into your runner's VISE folder). Start the game, open **Discord** on the phone and log in once (press `Ctrl -` or `LB` on the login screen to show Discord's QR code).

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
