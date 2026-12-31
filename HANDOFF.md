# HANDOFF — DiscordLeonida (`D:\discordleonida`)

> **Date :** 2026-12-31  
> **Projet local :** `D:\discordleonida`  
> **Dépôt GitHub (fork officiel) :** `https://github.com/t12lve/discordleonida`  
> **Upstream :** `https://github.com/CodeChrisB/DiscordPhoneMod` (`aeee67c`, v0.9.2)  
> **Statut :** **v0.9.3 Lite** compilé, testé end-to-end (`ui_test.mjs` + rendu CPU par défaut + mode Lite + notifs HUD), installeurs Inno Setup 6 (avec choix CPU/GPU) & portable construits ; **test en jeu sous Tequila v1.0.0 Native à valider**.

---

## 1. Contexte & Origine

- L’utilisateur voulait **Discord en natif sur le téléphone 3D du joueur dans GTA VI** (vrai compte sur `https://discord.com/channels/@me` / `https://discord.com/app`, icône dédiée sur la grille du téléphone, page réactive avec vrais messages, connexion par QR code).
- Avant de repartir de zéro, l’existant **[CodeChrisB/DiscordPhoneMod](https://github.com/CodeChrisB/DiscordPhoneMod)** a été découvert et **audité en profondeur** (code source complet + table d’imports/exports PE + toutes les chaînes ASCII/UTF-16 du binaire `phone_discord.asi` v0.9.1 + `WebView2LoaderStatic.lib`).
- **Résultat de l’audit sécurité (SAIN)** :
  - Unique URL externe : `https://discord.com/app` (navigation verrouillée sur `*.discord.com` / `*.discord.gg` en HTTPS strict ; `CreateCoreWebView2EnvironmentWithOptions(..., nullptr)` sans `--proxy-server` ni `--ignore-certificate-errors`).
  - Seule autre URL : `https://camera-roll.invalid/` (hôte virtuel 100 % local avec `DENY_CORS` pour la galerie photo).
  - Imports PE propres : zéro Winsock (`ws2_32`), zéro `winhttp`/`wininet`/`urlmon`, zéro `CreateProcess`/`ShellExecute`/`CryptUnprotectData`, zéro IP/webhook.
  - JS injecté (`HELPERS`, `PICK_JS`, `CAM_JS`) 100 % audité : ne touche ni `localStorage`, ni `document.cookie`, ni `fetch`/`WebSocket`.
  - Session WebView2 stockée uniquement en local dans `<dossier_lanceur>\phone_discord_data\` (**ne jamais partager ce dossier**).
- Un **fork officiel GitHub** (`t12lve/discordleonida`, forké depuis `CodeChrisB/DiscordPhoneMod`) a été créé, l’UI interne a été entièrement refondue en **Onyx Mobile** (zéro IA slop), le **zoom arrière QR code** a été ajouté, puis un **installeur clé en main** (Inno Setup 6 + pack portable) a été créé.

---

## 2. Licence & Conformité (CRITICAL — À RESPECTER)

- À la date du fork (`2026-12-31`), **`CodeChrisB/DiscordPhoneMod` (et `BrowserMod`/`MutePhoneMod`) n’a aucun fichier `LICENSE`** (`license: null` sur GitHub = *All Rights Reserved* par défaut).
- **Règle appliquée dans [`NOTICE.md`](NOTICE.md)** :
  - Ne **jamais** apposer un fichier `LICENSE` MIT global sur les fichiers upstream de `CodeChrisB`.
  - Les droits upstream restent intégralement à `CodeChrisB` avec historique Git et attribution préservés.
  - Seules les **modifications originales de ce fork** (`t12lve`: refonte UI Onyx, zoom QR code `0.75`/`0.65`, installeurs `installeur/` + `paquet/` + `outils/`, documentation) sont placées sous **licence MIT**.
  - **Ne pas publier de release binaire publique sur les sites de mods** tant que `CodeChrisB` n’a pas ajouté de licence open-source (ou donné son accord explicite).
- **Issue prête à poster** sur `https://github.com/CodeChrisB/DiscordPhoneMod/issues/new` :
  > **Title:** License clarification (MIT / open-source license?)
  >
  > Hi! Awesome work on `DiscordPhoneMod` — the WebView2 integration and safety lock to `discord.com` are super clean.  
  > I noticed the repository doesn't currently have a `LICENSE` file (which defaults to All Rights Reserved). Would you consider adding an open-source license (for example MIT) so forks and Tequila/UI improvements can be cleanly shared or contributed back via PRs? Thanks!

---

## 3. Architecture Technique

| Composant | Fichier(s) | Rôle |
|---|---|---|
| **Plugin C++ WebView2** | [`plugin/phone_discord.cpp`](plugin/phone_discord.cpp), `plugin/*.h` | Thread STA dédié, 4 vues WebView2 hors-écran (`BAR_HTML` 690×120, `MENU_HTML`/onglet Discord 690×1086, `KB_HTML` 690×420), capture JPEG vers `scripts/phone_discord/`, injection d’entrées CDP (`Input.dispatchMouseEvent`, `Input.dispatchKeyEvent`, `Input.insertText`), verrouillage strict `is_discord()`, gestion caméra/micro/galerie photo (`roll_dir.h` détecte `%APPDATA%\app.tequila.launcher\data`). |
| **Script Luau 3D Phone** | [`scripts/phone_discord.luau`](scripts/phone_discord.luau), `scripts/phone_discord/*.png` | Enregistre la tuile custom isolée `phone.app_add("phone_discord", "Discord", icon)` (3 args, compatible avec **ForzaVICE**), alloue le Render Target 3D `690×1206` (`GRAPHICS::_ALLOCATE_RENDER_TARGET`), affiche les frames et envoie les commandes via `scripts/.data/phone_discord.json`. |
| **Refonte UI & QR Code** | [`plugin/phone_discord.cpp`](plugin/phone_discord.cpp) | Palette Onyx calibrée pour le gamma du téléphone 3D (`#0C0D11` / `#14161D` / `#5865F2`), boutons circulaires en barre haute, menu groupé façon Discord Mobile/iOS, touches physiques sombres, clavier virtuel OLED, **paliers de zoom `0.65` / `0.75` / `1.0` … `3.5`** permettant d’afficher le vrai QR code Discord sur `discord.com/login` dès `0.75` (`Ctrl -` ou `LB`). |
| **Mode Lite & Perf CPU** | [`plugin/phone_discord.cpp`](plugin/phone_discord.cpp), [`scripts/phone_discord.luau`](scripts/phone_discord.luau) | Rendu WebView2 **CPU par défaut** (`--disable-gpu --disable-gpu-compositing --disable-gpu-vsync`, configurable via `plugins\phone_discord.ini` : `renderer = cpu|gpu`) pour éviter les conflits GPU/WDDM avec DLSS Frame Gen / RT ; mode **Lite** désactivant appels vocaux & partage d'écran ; capture adaptative (~15 FPS actif / ~2,5 FPS repos / 0 téléphone rangé) + push `phone_discord_pic` ; **notifications HUD natives GTA VI** (`phone_discord_notif`) quand le téléphone est rangé ; retour auto au zoom `1.0` après login QR + raccourci AZERTY (`Ctrl + 6/-`). |
| **Installeur Inno Setup 6** | [`installeur/DiscordLeonida.iss`](installeur/DiscordLeonida.iss), [`outils/images_installeur.py`](outils/images_installeur.py) | Détection auto multi-lanceurs (**Tequila Classic & Native**, **VODKA**, **Darner**, **LMB**, **Beddie**), zone du jeu (`data\ttdb`), **version de VISE (`vise-bundle.json >= 1.2.2`)** et **WebView2 Runtime** (registre Windows) ; **page de choix Rendu CPU (recommandé) / GPU** écrivant `plugins\phone_discord.ini` ; préserve `phone_discord_data\`, `vise.ini`, VISE et tous les autres mods à la désinstallation. |
| **Pack portable & empaqueteur** | [`paquet/installer.ps1`](paquet/installer.ps1), `paquet/*.cmd`, [`outils/empaqueter.py`](outils/empaqueter.py) | Construit en une commande `dist/DiscordLeonida-Setup-v0.9.3.exe`, `dist/DiscordLeonida-v0.9.3-Portable.zip` (< 1,95 Mo sans binaires VISE) et `dist/SHA256SUMS.txt`. |

---

## 4. Commandes Clés (Build, Test, Packaging)

### Compiler le plugin `.asi` et le host de test (MSVC 2022 BuildTools)
```powershell
cmd /c D:\discordleonida\plugin\build.cmd
cmd /c D:\discordleonida\test\build_host.cmd
```

### Lancer la suite de tests UI end-to-end contre le vrai `discord.com`
```powershell
$tmp = "$env:TEMP\discordleonida_ui_test"
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $tmp | Out-Null
node D:\discordleonida\test\ui_test.mjs $tmp
```
*(Dernier résultat validé : **32 / 32 `ok`** + QR code live vérifié à `zoom = 0.75`.)*

### Construire l’installeur clé en main + ZIP portable + SHA-256
```powershell
python D:\discordleonida\outils\empaqueter.py --version 0.9.2
# Option --rebuild pour recompiler phone_discord.asi avant d'empaqueter
# Option --vise-dir <dossier> (défaut : D:\Kiffeur\runtime\native, VISE v1.2.5 MIT)
```
Sorties dans `D:\discordleonida\dist\` (ignoré par Git) :
- `DiscordLeonida-Setup-v0.9.2.exe`
- `DiscordLeonida-v0.9.2-Portable.zip`
- `SHA256SUMS.txt`

### Synchroniser l’upstream `CodeChrisB/DiscordPhoneMod`
```powershell
git -C D:\discordleonida fetch upstream
git -C D:\discordleonida log --oneline main..upstream/main
```

---

## 5. État de l’environnement local (PC de `t12lve`)

- **MSVC 2022 BuildTools** : `C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat` (OK)
- **Inno Setup 6 (`ISCC.exe`)** : `C:\Users\t12lve\AppData\Local\Programs\Inno Setup 6\ISCC.exe` (OK)
- **Source VISE propre (MIT v1.2.5)** : `D:\Kiffeur\runtime\native\` (liste blanche stricte dans `outils/empaqueter.py`, jamais de mods tiers embarqués)
- **Environnements Tequila repérés sur la machine** :
  - `D:\Kiffeur\runtime\` (Classic + `native\`)
  - `D:\ShutterSix_essai\runtime\` (Classic + `native\`, bac à sable)
  - Config lanceur : `%APPDATA%\app.tequila.launcher\launcher-config.json`

---

## 6. Prochaines Étapes (pour reprendre immédiatement)

1. **Test en jeu sous Tequila v1.0.0 Native** :
   - Lancer `dist\DiscordLeonida-Setup-v0.9.2.exe` vers le dossier Tequila voulu (ou bac à sable `D:\ShutterSix_essai\runtime\`).
   - Vérifier que l’installeur détecte automatiquement Tequila, VISE v1.2.5 (`déjà à jour -> décoché`) et Edge WebView2 (`détecté -> décoché`).
   - En jeu : vérifier `vise.log` (`phone_discord: starting`, `webview ready`, `phone tile presses: left to VISE`), la **cohabitation des icônes Discord + ForzaVICE (Horizon)**, la connexion par **QR code** (`Ctrl -` ou `LB`), l’envoi d’un vrai message, et le non-conflit clavier/souris avec Tequila (`bindings.ini`).
2. **Licence upstream** : ouvrir l’Issue ci-dessus sur `CodeChrisB/DiscordPhoneMod` (et éventuellement proposer une PR avec le zoom QR code + améliorations UI).
3. **Si ajustements UI en jeu** : vérifier le rendu gamma sur la vitre 3D réelle (les tons sombres `#0C0D11` / `#14161D` ont été choisis pour compenser le gamma lift du shader téléphone GTA VI, mais ajuster si besoin après test réel).
