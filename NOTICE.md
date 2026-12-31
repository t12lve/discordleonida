# License, Attribution & Third-Party Notices

## Upstream Work (`CodeChrisB/DiscordPhoneMod`)

This repository is an official GitHub fork of **[CodeChrisB/DiscordPhoneMod](https://github.com/CodeChrisB/DiscordPhoneMod)** by **CodeChrisB**.

At the time of forking (`2026-12-31`), the upstream repository does not include a `LICENSE` file. Under copyright law, all rights to the original upstream source code and assets remain with **CodeChrisB** unless and until the upstream author adds an explicit open-source license. Accordingly:

- No global open-source `LICENSE` file is asserted over upstream files.
- This fork preserves full Git history and attribution to `CodeChrisB/DiscordPhoneMod`.
- No standalone public binary releases of upstream code should be redistributed without the upstream author's permission or an explicit upstream license.

---

## Fork Modifications (`t12lve/discordleonida`) — MIT License

All original modifications authored in this fork (`t12lve/discordleonida`) — including the Onyx mobile UI chrome redesign (`BAR_HTML`, `MENU_HTML`, `KB_HTML`, `ROLL_HTML`, `EYE_HTML`, `DIALOG_HTML`), QR-code login zoom-out steps (`0.75` / `0.65`), Inno Setup 6 / portable installers (`installeur/`, `paquet/`, `outils/`), and fork documentation — are licensed under the **MIT License** so that upstream (`CodeChrisB`) or contributors may freely adopt or merge them:

```text
MIT License

Copyright (c) 2026 t12lve (fork modifications only; upstream code © CodeChrisB)

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## Third-Party Components & Trademarks

- **Microsoft Edge WebView2 SDK** (`plugin/sdk_include/`, `plugin/WebView2-LICENSE.txt`): Copyright (c) Microsoft Corporation — see [`plugin/WebView2-LICENSE.txt`](plugin/WebView2-LICENSE.txt).
- **Bundle Vice (`vice_phone.luau`)**: 3D handset screen render-target technique referenced in `scripts/phone_discord.luau` — MIT License.
- **VISE (VI Script Extender)**: Runtime by `letilav0` (`github.com/letilav0/VISE`) — MIT License.
- **Discord**: The Discord name and logo are trademarks of Discord Inc. Unofficial single-player fan project, not affiliated with Rockstar Games or Discord Inc.
