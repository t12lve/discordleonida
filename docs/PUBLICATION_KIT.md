# Kit de mise en ligne — DiscordLeonida Lite v0.9.3

> **⚠️ PRÉREQUIS LÉGAL AVANT PUBLICATION PUBLIQUE (À VÉRIFIER AVANT UPLOAD)**  
> Au `2026-12-31`, le dépôt upstream **[CodeChrisB/DiscordPhoneMod](https://github.com/CodeChrisB/DiscordPhoneMod)** n'a **pas encore de fichier `LICENSE`** (`license: null` = *All Rights Reserved* par défaut).  
> **Action recommandée avant d'uploader des binaires sur les hébergeurs de mods :**  
> 1. Ouvrir l'issue de demande de licence / autorisation sur `https://github.com/CodeChrisB/DiscordPhoneMod/issues/new` (texte prêt dans [`HANDOFF.md`](../HANDOFF.md#L28-L35)), **ou** obtenir l'accord explicite de `CodeChrisB`.  
> 2. Une fois l'accord / licence confirmé(e) : publier la Release GitHub `v0.9.3` (joindre `DiscordLeonida-Setup-v0.9.3.exe`, `DiscordLeonida-v0.9.3-Portable.zip`, `SHA256SUMS.txt`), publier sur les plateformes listées ci-dessous, puis consigner toutes les URLs dans `D:\ShutterSix\docs\MOD_URLS_DISCORDLEONIDA.md` et `D:\ShutterSix\docs\MOD_URLS.md`.

---

## 1. Métadonnées communes

- **Nom du mod :** `DiscordLeonida Lite` (ou `DiscordLeonida Lite — Native 3D Phone Discord App`)
- **Version :** `0.9.3`
- **Catégorie :** Scripts / Phone Apps / Misc / UI
- **Jeu / Dépendances :** GTA VI `1.0.2.1`, VISE `>= 1.2.2` (inclus en option dans l'installeur), Microsoft Edge WebView2 Runtime
- **Dépôt GitHub :** `https://github.com/t12lve/discordleonida`
- **Release GitHub (à créer après accord upstream) :** `https://github.com/t12lve/discordleonida/releases/latest`
- **Page Tutoriel (GitHub Pages) :** `https://t12lve.github.io/discordleonida/`
- **Auteur & Crédits :** Fork officiel de [CodeChrisB/DiscordPhoneMod](https://github.com/CodeChrisB/DiscordPhoneMod) par **CodeChrisB** — édition Lite, rendu CPU/GPU, notifications HUD, ModGuard, UI Onyx, zoom QR Code et installeurs par **t12lve**
- **Tags suggérés :** `discord`, `phone`, `app`, `vise`, `luau`, `webview2`, `qr code`, `hud`, `notifications`, `lite`, `cpu`, `tequila`, `vodka`

---

## 2. Visuels propres prêts à uploader (zéro donnée personnelle)

Disponibles dans `docs/assets/` :
1. `docs/assets/banner_fr.png` — **Bannière de couverture 16:9 FR** (`1280×720`, capture réelle en jeu + panneau droit plat `#111214` + QR Code)
2. `docs/assets/banner_en.png` — **Bannière de couverture 16:9 EN** (`1280×720`, capture réelle en jeu + panneau droit plat `#111214` + QR Code)
3. `docs/assets/ingame_qr.jpg` & `docs/assets/ingame_chat.jpg` — Captures réelles en jeu recadrées proprement 16:9 (sans overlay FPS ni HUD)
4. `docs/assets/cover_icon_512.png` — Vignette carrée 512×512 (croco rose-violet sans texte, universel FR/EN)
5. `docs/assets/icon.png` — Icône circulaire 256×256 du téléphone 3D
6. `docs/assets/1-login-qr-fr.png` & `docs/assets/1-login-qr-en.png` — Vrai écran de connexion Discord **dézoomé à 75 % avec QR Code visible** (FR et EN)
7. `docs/assets/3-menu.png` — Menu Onyx (`Lite • CPU • Notifications • Zoom`)
8. `docs/assets/4-media.png` — Sous-menu *Lite & Display* (Notifs, Blocage mods, Zoom QR, badge CPU)
9. `docs/assets/4-keys.png` — Raccourcis clavier / manette intégrés

> **Note :** si vous ajoutez des captures en jeu (téléphone 3D en main), floutez vos serveurs/pseudos privés ou utilisez un serveur de démonstration.

---

## 3. Fiche FR (pour `gta6-mods.fr` et plateformes francophones)

### Résumé court (1–2 lignes)
Utilisez votre vrai compte Discord directement sur le téléphone 3D de GTA VI en version **Lite** (rendu **CPU par défaut** fluide avec DLSS Frame Gen / RT), avec **notifications HUD téléphone rangé** et **connexion par QR Code** par simple dézoom.

### Description complète (FR)
```markdown
**DiscordLeonida Lite v0.9.3** intègre le vrai Discord directement sur le téléphone 3D de GTA VI — en version **Lite** optimisée pour préserver vos FPS (notamment avec DLSS Frame Generation et Ray Tracing).

> Fork officiel de [CodeChrisB/DiscordPhoneMod](https://github.com/CodeChrisB/DiscordPhoneMod) (mod original par **CodeChrisB**).  
> 📖 **Guide interactif complet (en mode Discord) :** https://t12lve.github.io/discordleonida/

### Points forts de la v0.9.3 Lite
- **Version Lite (FPS préservés)** : appels vocaux et partage d'écran désactivés par défaut pour un impact minimal sur les performances.
- **Rendu CPU par défaut (choix CPU / GPU dans l'installeur)** : WebView2 n'entre plus en conflit avec votre GPU ni avec DLSS Frame Gen / Ray Tracing (modifiable à tout moment dans `plugins\phone_discord.ini`).
- **Capture adaptative** : ~15 FPS max lors de vos interactions, ~2,5 FPS au repos, et **0 capture** dès que le téléphone est rangé.
- **Notifications téléphone rangé** : recevez des **alertes HUD natives GTA VI** à chaque MP ou mention Discord, même téléphone rangé (désactivable dans le menu).
- **Connexion par QR Code ultra-simple** : dézoomez d'un cran (`75%` ou `65%`) sur l'écran de connexion pour révéler le vrai QR Code Discord, avec retour automatique à `100%` une fois connecté.
- **Pause optionnelle des raccourcis des autres mods** *(désactivée par défaut, activable dans Menu → Lite & Display)* : empêche `O` (ForzaVICE), ShutterSix, etc. de se déclencher pendant que vous tapez dans Discord.
- **Verrouillage de sécurité strict** : seules les pages `https://discord.com` et `https://discord.gg` peuvent s'ouvrir.

### Comment se connecter avec le QR Code (important !)
Sur l'écran du téléphone 3D (`100%`), Discord affiche sa mise en page mobile qui masque le QR Code. Pour le faire apparaître :
1. Ouvrez l'icône **Discord** sur votre téléphone en jeu.
2. **Dézoomez d'un cran** :
   - **Clavier AZERTY** : `Ctrl` + `-` (pavé numérique) **ou** `Ctrl` + `6`
   - **Clavier QWERTY** : `Ctrl` + `-`
   - **Manette** : `LB` (dézoomer) / `RB` (zoomer)
   - **Via le menu** : bouton `≡` → **Lite & Display** → **Zoom 75%** (ou **65%**)
3. Scannez le QR Code avec l'application Discord sur votre vrai téléphone.
4. Une fois connecté, le zoom repasse automatiquement à **100 %** et votre session reste mémorisée localement.

### Installation
- **Installeur Windows clé en main (recommandé)** : fermez GTA VI, lancez `DiscordLeonida-Setup-v0.9.3.exe`. Détecte automatiquement Tequila (Classic & Native), VODKA, Darner, LMB et Beddie, vérifie VISE (`>= 1.2.2`) et Edge WebView2, et laisse le choix **Rendu CPU (Recommandé)** ou **GPU**.
- **Pack portable** : décompressez et lancez `Installer.cmd` (jeu fermé).

### Confidentialité & Crédits
- Ne partagez **jamais** votre dossier `phone_discord_data\` (il contient votre session Discord locale).
- Projet original © **CodeChrisB** ([DiscordPhoneMod](https://github.com/CodeChrisB/DiscordPhoneMod)) — améliorations du fork par **t12lve** sous licence MIT (`NOTICE.md`).
```

---

## 4. Fiche EN (pour `gta6mods.site`, `gtaviki.com`, `vicemods.net`, `gta6repo.com`, `gta6modding.net`, `libertycity.net`, `aVIary`)

### Short Summary (1–2 lines)
Real Discord on GTA VI's 3D phone in a **Lite** FPS-friendly edition (**CPU rendering by default** for DLSS FG / RT), with **in-game HUD notifications while the phone is put away** and **one-step QR Code zoom-out login**.

### Full Description (EN)
```markdown
**DiscordLeonida Lite v0.9.3** brings your real Discord account natively onto GTA VI's 3D in-game phone — engineered in a **Lite** performance edition so your FPS stay smooth even with DLSS Frame Generation and Ray Tracing.

> Official fork of [CodeChrisB/DiscordPhoneMod](https://github.com/CodeChrisB/DiscordPhoneMod) (original mod by **CodeChrisB**).  
> 📖 **Interactive Discord-style Guide & QR Zoom Tutorial:** https://t12lve.github.io/discordleonida/

### Highlights (v0.9.3 Lite)
- **Lite Performance Mode:** voice calls and screen sharing are disabled by default to eliminate background WebRTC/WASAPI/GPU overhead.
- **CPU Renderer by Default (CPU / GPU Choice in Installer):** WebView2 runs off your GPU (`--disable-gpu`) to avoid WDDM / DLSS Frame Generation / Ray Tracing stalls. Switchable anytime in `plugins\phone_discord.ini`.
- **Adaptive Capture & Push Frames:** ~15 FPS max while active, ~2.5 FPS at rest, and **0 captures** while the phone is put away.
- **Notifications While Phone Is Put Away:** native GTA VI HUD alerts pop up when a Discord DM or mention arrives (toggleable in Menu or `.ini`).
- **One-Step QR Code Login Zoom-Out:** zoom out once (`75%` / `65%`) on the login page to reveal Discord's official QR Code — automatically resets to `100%` once logged in.
- **Optional Other-Mods Hotkey Pause** *(OFF by default; toggle in Menu → Lite & Display)*: pauses keyboard hotkeys of other mods (ForzaVICE, ShutterSix, etc.) only while Discord is open.
- **Strict Domain Lock:** only `https://discord.com` and `https://discord.gg` can load; all other URLs are refused.

### How to Log In with the QR Code (Important!)
At `100%` zoom, Discord renders its narrow mobile login view which hides the QR panel. To reveal it:
1. Open the **Discord** icon on your in-game phone.
2. **Zoom out one step:**
   - **Keyboard:** `Ctrl` + `-` (or `Ctrl` + `6` on AZERTY) — `Ctrl` + `0` resets to `100%`
   - **Controller:** `LB` (zoom out) / `RB` (zoom in)
   - **Menu:** `≡` → **Lite & Display** → **Zoom 75%** (or **65%**)
3. Scan the QR Code with the Discord app on your real phone.
4. Zoom resets automatically to **100%** after login, and your session stays saved locally.

### Installation
- **Turnkey Windows Installer (Recommended):** close GTA VI and run `DiscordLeonida-Setup-v0.9.3.exe`. Auto-detects Tequila (Classic & Native), VODKA, Darner, LMB and Beddie, checks VISE (`>= 1.2.2`) and Edge WebView2 Runtime, and lets you select **CPU (Recommended)** or **GPU** rendering.
- **Portable Pack:** extract and run `Installer.cmd` while the game is closed.

### Requirements & Privacy
- GTA VI build `1.0.2.1`, VISE `>= 1.2.2`, Microsoft Edge WebView2 Runtime.
- **NEVER share** your `phone_discord_data\` folder (contains your local Discord session).
- Upstream project © **CodeChrisB** ([DiscordPhoneMod](https://github.com/CodeChrisB/DiscordPhoneMod)) — fork modifications by **t12lve** under MIT License (`NOTICE.md`).
```

---

## 5. État des publications (`2027-01-01`, `v0.9.3`)

| Plateforme | Lien / Action | Format | Statut |
|---|---|---|---|
| **GitHub Release** | https://github.com/t12lve/discordleonida/releases/tag/v0.9.3 | Setup `.exe` + ZIP portable + `SHA256SUMS.txt` | ✅ **En ligne** |
| **gta6repo.com** | https://gta6repo.com/mods/discordleonida-lite-real-discord-on-gta-vis-3d-phone-cpu-renderer-qr-zoom-hud-notifs | ZIP (`692.1 KB`) + Auto-Sync GitHub ON | ✅ **En ligne** |
| **gtaviki.com** | https://gtaviki.com/mods/1215/DiscordLeonida-Lite-Real-Discord-on-GTA-VI-s-3D-Phone | Lien externe `/releases/latest` (ID `1215`) | ✅ **En ligne** |
| **vicemods.net** | https://vicemods.net/mods/discordleonida-lite-real-discord-on-gta-vis-3d-phone-cpu-renderer-qr-zoom-hud-notifs | Lien externe `/releases/latest` | ⏳ **En modération** |
| **gta6modding.net** | https://gta6modding.net/forum/resources/discordleonida-lite-real-discord-on-gta-vis-3d-phone-cpu-renderer-qr-zoom-hud-notifs.2435/ | Lien externe `/releases/latest` (ID `2435`) | ⏳ **En modération** |
| **libertycity.net** | https://libertycity.net/files/gta-6/252284-discordleonida-lite-real-discord-on-gta.html | ZIP (`0.68 MB`, File ID `252284`) | ⏳ **En modération** |
| **gta6-mods.fr** | https://gta6-mods.fr/?post_type=mods&p=22530 | ZIP (`692,14 Ko`, Post ID `22530`) + lien GitHub | ⏳ **En modération** |
| **gta6mods.site** | *(panne HTTP 503)* | API en panne (`HTTP 503` sur `/api/profile`, `/api/settings/public`) | ⚠️ **En pause (HTTP 503)** |
| **aVIary** | https://github.com/CrumbleCode/aVIary-registry/issues/590 | Issue `#590` (`CrumbleCode/aVIary-registry`) | ⏳ **Soumis** |

> URLs consignées dans `D:\ShutterSix\docs\MOD_URLS_DISCORDLEONIDA.md` et `D:\ShutterSix\docs\MOD_URLS.md` pour le suivi stats Discord.
