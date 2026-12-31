DiscordLeonida Lite v0.9.3 — Native Discord App on GTA VI's 3D Phone
=====================================================================
Official fork of CodeChrisB/DiscordPhoneMod (Lite edition: chat + in-game HUD
notifications while phone is away, CPU rendering by default to preserve FPS with
DLSS FG / RT, Onyx mobile UI and QR code zoom).

QUICK INSTALL
-------------
- Option 1 (recommended): run DiscordLeonida-Setup-v0.9.3.exe.
  Auto-detects your runner (Tequila Classic/Native, VODKA, Darner, LMB, Beddie),
  checks VISE (>= 1.2.2) and Edge WebView2, and lets you pick CPU (default,
  recommended) or GPU rendering.
- Option 2 (portable pack): double-click Installer.cmd while the game is closed.
  To select GPU rendering via CLI: powershell -File installer.ps1 -Renderer gpu

CONFIGURATION (plugins\phone_discord.ini)
-----------------------------------------
- renderer = cpu        (default, recommended: zero GPU / DLSS Frame Gen conflict)
  renderer = gpu        (WebView2 hardware acceleration)
- mode = lite           (default: voice calls & screen sharing disabled for FPS)
- notifications = true      (in-game HUD alerts while the phone is put away)
- block_other_mods = false  (pause other mods' keyboard shortcuts while Discord is open; toggle in Menu > Lite & Display)

QR CODE LOGIN
-------------
1. In-game, open your phone and launch the Discord icon.
2. On the login page, zoom out once: Ctrl + - (or LB on controller, or Menu > Zoom).
3. Scan Discord's QR code with your real phone: zoom resets to 100% automatically.

PRIVACY & LICENSE
-----------------
- Your Discord session lives locally in phone_discord_data\: NEVER share it.
- Upstream project © CodeChrisB (https://github.com/CodeChrisB/DiscordPhoneMod).
- Fork modifications by t12lve offered under MIT License — see NOTICE.txt.
