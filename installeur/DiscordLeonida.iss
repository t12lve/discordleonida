; Installeur autonome Windows de DiscordLeonida (Inno Setup 6).
; - Auto-detecte le lanceur GTA VI (Tequila Classic & Native, VODKA, Beddie, Darner, LMB) + la zone du jeu.
; - Auto-detecte la version de VISE (vise-bundle.json >= 1.2.2) et la presence de WebView2 Runtime.
; - Dependances intelligentes : cochees si manquantes ou obsoletes, decochees si deja a jour.
; - Desinstallation propre : ne supprime jamais VISE, vise.ini, vos autres mods ni phone_discord_data (session).
#ifndef Version
  #define Version "0.9.3"
#endif
#define Chez "{autopf}\DiscordLeonida"

[Setup]
AppId={{C94B7E21-5A3D-4F18-9E2B-7A10D6C4F902}
AppName=DiscordLeonida
AppVersion={#Version}
AppVerName=DiscordLeonida v{#Version}
AppPublisher=t12lve (fork of CodeChrisB/DiscordPhoneMod)
AppPublisherURL=https://github.com/t12lve/discordleonida
DefaultDirName={code:DossierTrouve}
DirExistsWarning=no
DisableDirPage=no
DisableProgramGroupPage=yes
DisableWelcomePage=no
LicenseFile=..\NOTICE.md
SetupIconFile=images\DiscordLeonida.ico
UninstallFilesDir={#Chez}
UninstallDisplayName=DiscordLeonida (GTA VI Phone App)
UninstallDisplayIcon={#Chez}\DiscordLeonida.ico
OutputDir=..\dist
OutputBaseFilename=DiscordLeonida-Setup-v{#Version}
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern dark
WizardImageFile=images\cote.bmp,images\cote@2x.bmp
WizardSmallImageFile=images\petit.bmp,images\petit@2x.bmp
WizardImageBackColor=#0C0D11
WizardSmallImageBackColor=#0C0D11
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "fr"; MessagesFile: "compiler:Languages\French.isl"
Name: "en"; MessagesFile: "compiler:Default.isl"

[CustomMessages]
fr.TypeCustom=Installation personnalisée (détection automatique)
en.TypeCustom=Custom installation (auto-detected)
fr.CompMod=DiscordLeonida Lite v{#Version} (Discord 3D + UI Onyx + Zoom QR + Notifs)
en.CompMod=DiscordLeonida Lite v{#Version} (3D Discord + Onyx UI + QR Zoom + Notifs)
fr.RendTitle=Mode de rendu WebView2 (Performances)
en.RendTitle=WebView2 Renderer Mode (Performance)
fr.RendSub=Choisissez comment Discord est affiché dans le téléphone en jeu.
en.RendSub=Choose how Discord is rendered on the in-game phone.
fr.RendDesc=DiscordLeonida Lite désactive les appels vocaux et le partage d'écran pour préserver vos FPS (les notifications restent actives téléphone rangé).%n%nVous pourrez changer ce choix à tout moment dans plugins\phone_discord.ini :
en.RendDesc=DiscordLeonida Lite disables voice calls and screen sharing to preserve FPS (in-game notifications still work while the phone is put away).%n%nYou can change this anytime in plugins\phone_discord.ini:
fr.RendCpu=Rendu CPU (Recommandé) — Fluide, aucun conflit GPU / DLSS Frame Gen / Ray Tracing
en.RendCpu=CPU Renderer (Recommended) — Smooth, zero GPU / DLSS Frame Gen / Ray Tracing conflict
fr.RendGpu=Rendu GPU (WebView2 matériel) — Utilise la carte graphique (peut baisser les FPS avec DLSS FG)
en.RendGpu=GPU Renderer (WebView2 hardware) — Uses your GPU (may reduce FPS with DLSS FG)
fr.CompVise=VISE Runtime & Luau (v1.2.5 — requis >= 1.2.2, coché si manquant/ancien)
en.CompVise=VISE Runtime & Luau (v1.2.5 — requires >= 1.2.2, auto-checked if missing/old)
fr.CompWebView=Ouvrir le téléchargement officiel Microsoft Edge WebView2 Runtime (si absent)
en.CompWebView=Open official Microsoft Edge WebView2 Runtime download page (if missing)
fr.CompMnk=VISE Clavier/Souris (vise-mnk.asi — optionnel)
en.CompMnk=VISE Keyboard/Mouse (vise-mnk.asi — optional)
fr.CompVfs=VISE VFS (vise-vfs.asi — optionnel)
en.CompVfs=VISE VFS (vise-vfs.asi — optional)

fr.GameDirLbl=Zone d'installation GTA VI (confirmation optionnelle — contient data\ttdb) :
en.GameDirLbl=GTA VI game installation folder (optional confirmation — holds data\ttdb):
fr.BrowseGame=Parcourir...
en.BrowseGame=Browse...
fr.BrowseGameTitle=Sélectionnez la zone d'installation de GTA VI (contenant data\ttdb)
en.BrowseGameTitle=Select your GTA VI game installation folder (containing data\ttdb)
fr.GameFound=Zone du jeu détectée :
en.GameFound=Game zone detected:
fr.GameMissing=Zone du jeu non détectée automatiquement (optionnel si déjà configurée dans le lanceur).
en.GameMissing=Game zone not detected automatically (optional if already configured in your runner).
fr.GameInvalid=Attention : data\ttdb introuvable dans ce dossier.
en.GameInvalid=Warning: data\ttdb not found in this folder.
fr.FoundEngine=Lanceur détecté :
en.FoundEngine=Runner detected:
fr.FoundNoVise=Lanceur valide, VISE manquant ou ancien (pré-coché à l'étape suivante).
en.FoundNoVise=Valid runner found, VISE missing or outdated (pre-checked on the next page).
fr.NoLauncher=Aucun lanceur GTA VI (tequila.exe, vodka.exe, darner.exe, larp.exe, beddie-launcher.exe) ou dossier VISE trouvé ici.%n%nSélectionnez le dossier de votre lanceur.
en.NoLauncher=No GTA VI runner (tequila.exe, vodka.exe, darner.exe, larp.exe, beddie-launcher.exe) or VISE folder found here.%n%nSelect your runner folder.
fr.NoLauncherShort=Choisissez le dossier de votre lanceur (Tequila, VODKA, Darner, LMB, Beddie...).
en.NoLauncherShort=Select your runner folder (Tequila, VODKA, Darner, LMB, Beddie...).
fr.NeedVise=VISE (>= 1.2.2) n'est pas présent dans ce dossier. Laissez « VISE Runtime & Luau » coché pour l'installer automatiquement.
en.NeedVise=VISE (>= 1.2.2) is not present in this folder. Keep "VISE Runtime & Luau" checked to install it automatically.
fr.Running=Le jeu tourne actuellement. Fermez GTA VI puis recommencez.
en.Running=The game is currently running. Close GTA VI and try again.
fr.DepsStatusTitle=Détection automatique dans ce lanceur :
en.DepsStatusTitle=Auto-detected status for selected runner:
fr.StPresent=déjà à jour (décoché)
en.StPresent=up to date (unchecked)
fr.StOutdated=trop ancien, mise à jour recommandée (coché)
en.StOutdated=outdated, update recommended (checked)
fr.StMissing=manquant (coché)
en.StMissing=missing (checked)
fr.StOptAbsent=absent (optionnel)
en.StOptAbsent=not installed (optional)
fr.StWebViewOk=détecté (décoché)
en.StWebViewOk=detected (unchecked)
fr.ReadReadme=Ouvrir le guide rapide (LISEZMOI)
en.ReadReadme=Open Quick Guide (README)
fr.OpenWebView2=Télécharger Microsoft Edge WebView2 Runtime (site officiel Microsoft)
en.OpenWebView2=Download Microsoft Edge WebView2 Runtime (official Microsoft site)

[Types]
Name: "custom"; Description: "{cm:TypeCustom}"; Flags: iscustom

[Components]
Name: "mod"; Description: "{cm:CompMod}"; Types: custom; Flags: fixed
Name: "dep_vise"; Description: "{cm:CompVise}"; Types: custom
Name: "dep_webview"; Description: "{cm:CompWebView}"; Types: custom
Name: "dep_mnk"; Description: "{cm:CompMnk}"
Name: "dep_vfs"; Description: "{cm:CompVfs}"

[InstallDelete]
; Nettoie les anciennes versions du mod (jamais phone_discord_data\ pour préserver la connexion Discord!)
Type: files; Name: "{app}\plugins\phone_discord.asi"; Check: TargetClassic
Type: files; Name: "{app}\scripts\phone_discord.luau"; Check: TargetClassic
Type: filesandordirs; Name: "{app}\scripts\phone_discord"; Check: TargetClassic
Type: files; Name: "{app}\native\plugins\phone_discord.asi"; Check: TargetNative
Type: files; Name: "{app}\native\scripts\phone_discord.luau"; Check: TargetNative
Type: filesandordirs; Name: "{app}\native\scripts\phone_discord"; Check: TargetNative

[UninstallDelete]
; Ne supprime JAMAIS VISE, vise.ini, game-dir.txt, les autres mods, ni phone_discord_data\ (session)
Type: files; Name: "{app}\plugins\phone_discord.asi"
Type: files; Name: "{app}\plugins\phone_discord.ini"
Type: files; Name: "{app}\scripts\phone_discord.luau"
Type: filesandordirs; Name: "{app}\scripts\phone_discord"
Type: files; Name: "{app}\native\plugins\phone_discord.asi"
Type: files; Name: "{app}\native\plugins\phone_discord.ini"
Type: files; Name: "{app}\native\scripts\phone_discord.luau"
Type: filesandordirs; Name: "{app}\native\scripts\phone_discord"

[Files]
; VISE Runtime & Luau (MIT, propre, uniquement si dep_vise est coché)
Source: "_deps_vise\xinput1_4.dll"; DestDir: "{app}"; Components: dep_vise; Check: DepTargetClassic; Flags: ignoreversion skipifsourcedoesntexist
Source: "_deps_vise\vise_core.dll"; DestDir: "{app}"; Components: dep_vise; Check: DepTargetClassic; Flags: ignoreversion skipifsourcedoesntexist
Source: "_deps_vise\ViceHook.dll"; DestDir: "{app}"; Components: dep_vise; Check: DepTargetClassic; Flags: ignoreversion skipifsourcedoesntexist
Source: "_deps_vise\ViceHook.ini"; DestDir: "{app}"; Components: dep_vise; Check: DepTargetClassic; Flags: onlyifdoesntexist uninsneveruninstall skipifsourcedoesntexist
Source: "_deps_vise\vise-bundle.json"; DestDir: "{app}"; Components: dep_vise; Check: DepTargetClassic; Flags: ignoreversion skipifsourcedoesntexist
Source: "_deps_vise\plugins\vise-luau.asi"; DestDir: "{app}\plugins"; Components: dep_vise; Check: DepTargetClassic; Flags: ignoreversion skipifsourcedoesntexist
Source: "_deps_vise\profiles\*"; DestDir: "{app}\profiles"; Components: dep_vise; Check: DepTargetClassic; Flags: ignoreversion recursesubdirs skipifsourcedoesntexist
Source: "_deps_vise\scripts\lib\*"; DestDir: "{app}\scripts\lib"; Components: dep_vise; Check: DepTargetClassic; Flags: ignoreversion recursesubdirs skipifsourcedoesntexist

Source: "_deps_vise\xinput1_4.dll"; DestDir: "{app}\native"; Components: dep_vise; Check: DepTargetNative; Flags: ignoreversion skipifsourcedoesntexist
Source: "_deps_vise\vise_core.dll"; DestDir: "{app}\native"; Components: dep_vise; Check: DepTargetNative; Flags: ignoreversion skipifsourcedoesntexist
Source: "_deps_vise\ViceHook.dll"; DestDir: "{app}\native"; Components: dep_vise; Check: DepTargetNative; Flags: ignoreversion skipifsourcedoesntexist
Source: "_deps_vise\ViceHook.ini"; DestDir: "{app}\native"; Components: dep_vise; Check: DepTargetNative; Flags: onlyifdoesntexist uninsneveruninstall skipifsourcedoesntexist
Source: "_deps_vise\vise-bundle.json"; DestDir: "{app}\native"; Components: dep_vise; Check: DepTargetNative; Flags: ignoreversion skipifsourcedoesntexist
Source: "_deps_vise\plugins\vise-luau.asi"; DestDir: "{app}\native\plugins"; Components: dep_vise; Check: DepTargetNative; Flags: ignoreversion skipifsourcedoesntexist
Source: "_deps_vise\profiles\*"; DestDir: "{app}\native\profiles"; Components: dep_vise; Check: DepTargetNative; Flags: ignoreversion recursesubdirs skipifsourcedoesntexist
Source: "_deps_vise\scripts\lib\*"; DestDir: "{app}\native\scripts\lib"; Components: dep_vise; Check: DepTargetNative; Flags: ignoreversion recursesubdirs skipifsourcedoesntexist

; Plugins VISE optionnels
Source: "_deps_vise\plugins\vise-mnk.asi"; DestDir: "{app}\plugins"; Components: dep_mnk; Check: TargetClassic; Flags: ignoreversion skipifsourcedoesntexist
Source: "_deps_vise\plugins\vise-mnk.asi"; DestDir: "{app}\native\plugins"; Components: dep_mnk; Check: TargetNative; Flags: ignoreversion skipifsourcedoesntexist
Source: "_deps_vise\plugins\vise-vfs.asi"; DestDir: "{app}\plugins"; Components: dep_vfs; Check: TargetClassic; Flags: ignoreversion skipifsourcedoesntexist
Source: "_deps_vise\plugins\vise-vfs.asi"; DestDir: "{app}\native\plugins"; Components: dep_vfs; Check: TargetNative; Flags: ignoreversion skipifsourcedoesntexist

; DiscordLeonida mod (Classic et/ou Native — toujours installé)
Source: "..\plugin\phone_discord.asi"; DestDir: "{app}\plugins"; Check: TargetClassic; Flags: ignoreversion
Source: "..\scripts\phone_discord.luau"; DestDir: "{app}\scripts"; Check: TargetClassic; Flags: ignoreversion
Source: "..\scripts\phone_discord\*"; Excludes: "frame_*,bar_*,kb_*"; DestDir: "{app}\scripts\phone_discord"; Check: TargetClassic; Flags: ignoreversion recursesubdirs

Source: "..\plugin\phone_discord.asi"; DestDir: "{app}\native\plugins"; Check: TargetNative; Flags: ignoreversion
Source: "..\scripts\phone_discord.luau"; DestDir: "{app}\native\scripts"; Check: TargetNative; Flags: ignoreversion
Source: "..\scripts\phone_discord\*"; Excludes: "frame_*,bar_*,kb_*"; DestDir: "{app}\native\scripts\phone_discord"; Check: TargetNative; Flags: ignoreversion recursesubdirs

; Docs & métadonnées de désinstallation (jamais dans le dossier du lanceur)
Source: "images\DiscordLeonida.ico"; DestDir: "{#Chez}"; Flags: ignoreversion
Source: "..\NOTICE.md"; DestDir: "{#Chez}"; DestName: "NOTICE.txt"; Flags: ignoreversion
Source: "..\plugin\WebView2-LICENSE.txt"; DestDir: "{#Chez}"; Flags: ignoreversion
Source: "..\paquet\LISEZMOI.txt"; DestDir: "{#Chez}"; Languages: fr; Flags: ignoreversion
Source: "..\paquet\README.txt"; DestDir: "{#Chez}"; Languages: en; Flags: ignoreversion
Source: "..\README.md"; DestDir: "{#Chez}"; Flags: ignoreversion

[Run]
Filename: "https://developer.microsoft.com/en-us/microsoft-edge/webview2/#download-section"; Description: "{cm:OpenWebView2}"; Components: dep_webview; Flags: postinstall shellexec nowait skipifsilent
Filename: "{#Chez}\LISEZMOI.txt"; Description: "{cm:ReadReadme}"; Languages: fr; Flags: postinstall shellexec nowait skipifsilent unchecked
Filename: "{#Chez}\README.txt"; Description: "{cm:ReadReadme}"; Languages: en; Flags: postinstall shellexec nowait skipifsilent unchecked

[Code]
var
  LauncherStatusLbl: TNewStaticText;
  GameLbl: TNewStaticText;
  GameDirEdit: TNewEdit;
  BtnBrowseGame: TNewButton;
  GameStatusLbl: TNewStaticText;
  DepsStatusLbl: TNewStaticText;
  RendererPage: TInputOptionWizardPage;
  Cherche: Boolean;
  Trouve: string;
  LastDepsDir: string;

function Lit(Fichier: string): string;
var
  Brut: AnsiString;
begin
  Result := '';
  if LoadStringFromFile(Fichier, Brut) then Result := UTF8Decode(Brut);
end;

function EstZoneJeu(Dossier: string): Boolean;
var
  D: string;
begin
  D := RemoveBackslashUnlessRoot(Trim(Dossier));
  Result := (D <> '') and (DirExists(AddBackslash(D) + 'data\ttdb') or FileExists(AddBackslash(D) + 'game_scarlett_master.exe'));
end;

function MoteurVise(Dossier: string): Boolean;
var
  D: string;
begin
  D := AddBackslash(Dossier);
  Result := FileExists(D + 'vise_core.dll') and FileExists(D + 'plugins\vise-luau.asi');
end;

function NomLanceur(Dossier: string): string;
var
  D: string;
begin
  Result := '';
  if Trim(Dossier) = '' then Exit;
  D := AddBackslash(Dossier);
  if FileExists(D + 'tequila.exe') then Result := 'Tequila'
  else if FileExists(D + 'vodka.exe') then Result := 'VODKA'
  else if FileExists(D + 'darner.exe') or FileExists(D + 'darner-native.exe') then Result := 'Darner'
  else if FileExists(D + 'larp.exe') or FileExists(D + 'larp-native.exe') then Result := 'LMB'
  else if FileExists(D + 'beddie-launcher.exe') or FileExists(D + 'beddie.exe') then Result := 'Beddie'
  else if MoteurVise(D) or MoteurVise(D + 'native') then Result := 'VISE';
end;

function EstLanceurValide(Dossier: string): Boolean;
begin
  Result := NomLanceur(Dossier) <> '';
end;

function ParseVersionTuple(S: string; var Maj, Min, Pat: Integer): Boolean;
var
  I, Part, Cur: Integer;
  HasDigit: Boolean;
begin
  Maj := 0; Min := 0; Pat := 0;
  Part := 0; Cur := 0; HasDigit := False;
  for I := 1 to Length(S) do
  begin
    if (S[I] >= '0') and (S[I] <= '9') then
    begin
      Cur := Cur * 10 + (Ord(S[I]) - Ord('0'));
      HasDigit := True;
    end
    else if (S[I] = '.') and HasDigit then
    begin
      if Part = 0 then Maj := Cur
      else if Part = 1 then Min := Cur
      else if Part = 2 then Pat := Cur;
      Inc(Part);
      Cur := 0;
      HasDigit := False;
      if Part > 2 then Break;
    end
    else if HasDigit then
      Break;
  end;
  if HasDigit then
  begin
    if Part = 0 then Maj := Cur
    else if Part = 1 then Min := Cur
    else if Part = 2 then Pat := Cur;
    Inc(Part);
  end;
  Result := Part >= 2;
end;

function ViseVersionInDir(Dossier: string): string;
var
  S: string;
  P, Q: Integer;
begin
  Result := '';
  S := Lit(AddBackslash(Dossier) + 'vise-bundle.json');
  if S = '' then Exit;
  P := Pos('"version"', S);
  if P = 0 then Exit;
  S := Copy(S, P + 9, Length(S));
  P := Pos('"', S);
  if P = 0 then Exit;
  S := Copy(S, P + 1, Length(S));
  Q := Pos('"', S);
  if Q > 1 then Result := Copy(S, 1, Q - 1);
end;

function ViseIsUpToDate(Dossier: string): Boolean;
var
  V: string;
  Maj, Min, Pat: Integer;
begin
  Result := False;
  if not MoteurVise(Dossier) then Exit;
  V := ViseVersionInDir(Dossier);
  if V = '' then Exit;
  if not ParseVersionTuple(V, Maj, Min, Pat) then Exit;
  Result := (Maj > 1) or ((Maj = 1) and ((Min > 2) or ((Min = 2) and (Pat >= 2))));
end;

function DetectWebView2Version(): string;
var
  V: string;
begin
  Result := '';
  if RegQueryStringValue(HKLM, 'SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}', 'pv', V) and (V <> '') and (V <> '0.0.0.0') then
    Result := V
  else if RegQueryStringValue(HKLM, 'SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}', 'pv', V) and (V <> '') and (V <> '0.0.0.0') then
    Result := V
  else if RegQueryStringValue(HKCU, 'Software\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}', 'pv', V) and (V <> '') and (V <> '0.0.0.0') then
    Result := V;
end;

function TargetClassic(): Boolean;
var
  D: string;
begin
  D := AddBackslash(WizardDirValue);
  Result := MoteurVise(D) or (WizardIsComponentSelected('dep_vise') and (not DirExists(D + 'native') or not MoteurVise(D + 'native')));
end;

function TargetNative(): Boolean;
var
  D: string;
begin
  D := AddBackslash(WizardDirValue);
  Result := MoteurVise(D + 'native') or (WizardIsComponentSelected('dep_vise') and DirExists(D + 'native'));
end;

function DepTargetClassic(): Boolean;
var
  D: string;
begin
  D := AddBackslash(WizardDirValue);
  Result := (not ViseIsUpToDate(D)) and ((not DirExists(D + 'native')) or MoteurVise(D));
end;

function DepTargetNative(): Boolean;
var
  D: string;
begin
  D := AddBackslash(WizardDirValue);
  Result := DirExists(D + 'native') and (not ViseIsUpToDate(D + 'native'));
end;

function HexVal(C: Char): Integer;
begin
  if (C >= '0') and (C <= '9') then Result := Ord(C) - Ord('0')
  else if (C >= 'a') and (C <= 'f') then Result := Ord(C) - Ord('a') + 10
  else if (C >= 'A') and (C <= 'F') then Result := Ord(C) - Ord('A') + 10
  else Result := -1;
end;

procedure SauteBlancs(const S: string; var I: Integer);
begin
  while (I <= Length(S)) and ((S[I] = ' ') or (S[I] = #9) or (S[I] = #10) or (S[I] = #13)) do Inc(I);
end;

function LitChaineJson(const S: string; var I: Integer; var Val: string): Boolean;
var
  H0, H1, H2, H3: Integer;
begin
  Result := False;
  Val := '';
  if (I > Length(S)) or (S[I] <> '"') then Exit;
  Inc(I);
  while I <= Length(S) do
  begin
    if S[I] = '"' then begin Inc(I); Result := True; Exit; end;
    if (S[I] = '\') and (I < Length(S)) then
    begin
      if S[I + 1] = '\' then begin Val := Val + '\'; I := I + 2; end
      else if S[I + 1] = '"' then begin Val := Val + '"'; I := I + 2; end
      else if S[I + 1] = '/' then begin Val := Val + '/'; I := I + 2; end
      else if S[I + 1] = 'n' then begin Val := Val + #10; I := I + 2; end
      else if S[I + 1] = 'r' then begin Val := Val + #13; I := I + 2; end
      else if S[I + 1] = 't' then begin Val := Val + #9; I := I + 2; end
      else if (S[I + 1] = 'u') and (I + 5 <= Length(S)) then
      begin
        H0 := HexVal(S[I + 2]); H1 := HexVal(S[I + 3]);
        H2 := HexVal(S[I + 4]); H3 := HexVal(S[I + 5]);
        if (H0 >= 0) and (H1 >= 0) and (H2 >= 0) and (H3 >= 0) then
          Val := Val + Chr(H0 * 4096 + H1 * 256 + H2 * 16 + H3);
        I := I + 6;
      end
      else begin Val := Val + S[I + 1]; I := I + 2; end;
    end
    else begin Val := Val + S[I]; Inc(I); end;
  end;
  Val := '';
end;

function SelonTequilaCle(Cle: string): string;
var
  S, Tok, Val, Secours: string;
  I, Prof: Integer;
  DansPaths: Boolean;
begin
  Result := ''; Secours := '';
  S := Lit(ExpandConstant('{userappdata}\app.tequila.launcher\launcher-config.json'));
  I := 1; Prof := 0; DansPaths := False;
  while I <= Length(S) do
  begin
    SauteBlancs(S, I);
    if I > Length(S) then Break;
    if S[I] = '{' then begin Inc(Prof); Inc(I); end
    else if S[I] = '}' then
    begin
      if DansPaths and (Prof = 2) then DansPaths := False;
      if Prof > 0 then Dec(Prof);
      Inc(I);
    end
    else if S[I] = '"' then
    begin
      if not LitChaineJson(S, I, Tok) then Break;
      SauteBlancs(S, I);
      if (I <= Length(S)) and (S[I] = ':') then
      begin
        Inc(I); SauteBlancs(S, I);
        if (Prof = 1) and (Tok = 'paths') and (I <= Length(S)) and (S[I] = '{') then
        begin DansPaths := True; Inc(Prof); Inc(I); end
        else if (I <= Length(S)) and (S[I] = '"') then
        begin
          if not LitChaineJson(S, I, Val) then Break;
          if DansPaths and (Prof = 2) and (Tok = Cle) then begin Result := Val; Exit; end;
          if (Prof = 1) and (Tok = Cle) and (Secours = '') then Secours := Val;
        end;
      end;
    end
    else Inc(I);
  end;
  Result := Secours;
end;

function SelonTequila(): string;
var
  S: string;
begin
  S := SelonTequilaCle('larpExe');
  if S <> '' then Result := ExtractFileDir(S) else Result := '';
end;

function SelonWindows(Racine: Integer): string;
var
  Cles: TArrayOfString;
  I: Integer;
  Ou: string;
begin
  Result := '';
  if not RegGetSubkeyNames(Racine, 'Software\Microsoft\Windows\CurrentVersion\Uninstall', Cles) then Exit;
  for I := 0 to GetArrayLength(Cles) - 1 do
    if RegQueryStringValue(Racine, 'Software\Microsoft\Windows\CurrentVersion\Uninstall\' + Cles[I], 'InstallLocation', Ou) and EstLanceurValide(Ou) then
    begin Result := RemoveBackslashUnlessRoot(Ou); Exit; end;
end;

function Fouille(Base: string; Fond: Integer): string;
var
  R: TFindRec;
begin
  Result := '';
  if not FindFirst(Base + '*', R) then Exit;
  try
    repeat
      if ((R.Attributes and FILE_ATTRIBUTE_DIRECTORY) <> 0) and (R.Name <> '.') and (R.Name <> '..') and (Pos('$', R.Name) = 0) and (CompareText(R.Name, 'Windows') <> 0) then
      begin
        if EstLanceurValide(Base + R.Name) then Result := Base + R.Name
        else if Fond > 1 then Result := Fouille(Base + R.Name + '\', Fond - 1);
      end;
    until (Result <> '') or not FindNext(R);
  finally
    FindClose(R);
  end;
end;

function DossierTrouve(Param: string): string;
var
  I: Integer;
begin
  if not Cherche then
  begin
    Cherche := True;
    Trouve := SelonTequila();
    if not EstLanceurValide(Trouve) then Trouve := SelonWindows(HKCU);
    if Trouve = '' then Trouve := SelonWindows(HKLM);
    for I := Ord('C') to Ord('Z') do
      if Trouve = '' then Trouve := Fouille(Chr(I) + ':\', 2);
    if Trouve = '' then Trouve := 'C:\Tequila';
  end;
  Result := Trouve;
end;

function Racine(Choisi: string): string;
var
  Nom: string;
begin
  Result := RemoveBackslashUnlessRoot(Trim(Choisi));
  Nom := Lowercase(ExtractFileName(Result));
  if (Nom = 'packages') or (Nom = 'plugins') or (Nom = 'mods') or (Nom = 'scripts') then Result := ExtractFileDir(Result);
  if (CompareText(ExtractFileName(Result), 'native') = 0) and EstLanceurValide(ExtractFileDir(Result)) then Result := ExtractFileDir(Result);
end;

function DetectGameDir(LauncherDir: string): string;
var
  L, G: string;
begin
  Result := '';
  L := AddBackslash(LauncherDir);
  if FileExists(L + 'game-dir.txt') then
  begin
    G := Trim(Lit(L + 'game-dir.txt'));
    if EstZoneJeu(G) then begin Result := RemoveBackslashUnlessRoot(G); Exit; end;
  end;
  if FileExists(L + 'native\game-dir.txt') then
  begin
    G := Trim(Lit(L + 'native\game-dir.txt'));
    if EstZoneJeu(G) then begin Result := RemoveBackslashUnlessRoot(G); Exit; end;
  end;
  G := Trim(SelonTequilaCle('gameDir'));
  if EstZoneJeu(G) then begin Result := RemoveBackslashUnlessRoot(G); Exit; end;
  if EstZoneJeu(LauncherDir) then Result := RemoveBackslashUnlessRoot(LauncherDir);
end;

procedure RefreshGameStatus();
var
  G: string;
begin
  G := RemoveBackslashUnlessRoot(Trim(GameDirEdit.Text));
  if G = '' then GameStatusLbl.Caption := CustomMessage('GameMissing')
  else if EstZoneJeu(G) then GameStatusLbl.Caption := CustomMessage('GameFound') + ' ' + G
  else GameStatusLbl.Caption := CustomMessage('GameInvalid');
end;

procedure RefreshSmartDeps();
var
  D, VVer, WvVer, L1, L2, L3, L4: string;
  HasVise, ViseOk, HasWv, HasMnk, HasVfs: Boolean;
begin
  D := AddBackslash(Racine(WizardForm.DirEdit.Text));
  HasVise := MoteurVise(D) or MoteurVise(D + 'native');
  ViseOk := ViseIsUpToDate(D) or ViseIsUpToDate(D + 'native');
  VVer := ViseVersionInDir(D + 'native');
  if VVer = '' then VVer := ViseVersionInDir(D);
  WvVer := DetectWebView2Version();
  HasWv := WvVer <> '';
  HasMnk := FileExists(D + 'plugins\vise-mnk.asi') or FileExists(D + 'native\plugins\vise-mnk.asi');
  HasVfs := FileExists(D + 'plugins\vise-vfs.asi') or FileExists(D + 'native\plugins\vise-vfs.asi');

  { Component order: 0=mod (fixed), 1=dep_vise, 2=dep_webview, 3=dep_mnk, 4=dep_vfs }
  if WizardForm.ComponentsList.Items.Count >= 5 then
  begin
    WizardForm.ComponentsList.Checked[0] := True;
    WizardForm.ComponentsList.Checked[1] := not ViseOk;
    WizardForm.ComponentsList.Checked[2] := not HasWv;
    WizardForm.ComponentsList.Checked[3] := False;
    WizardForm.ComponentsList.Checked[4] := False;
  end;

  if ViseOk then L1 := 'v' + VVer + ' — ' + CustomMessage('StPresent')
  else if HasVise then
  begin
    if VVer <> '' then L1 := 'v' + VVer + ' — ' + CustomMessage('StOutdated')
    else L1 := CustomMessage('StOutdated');
  end
  else L1 := CustomMessage('StMissing');

  if HasWv then L2 := 'v' + WvVer + ' — ' + CustomMessage('StWebViewOk')
  else L2 := CustomMessage('StMissing');

  if HasMnk then L3 := CustomMessage('StPresent') else L3 := CustomMessage('StOptAbsent');
  if HasVfs then L4 := CustomMessage('StPresent') else L4 := CustomMessage('StOptAbsent');

  DepsStatusLbl.Caption := CustomMessage('DepsStatusTitle') + #13#10 +
    '  • VISE Runtime (>= 1.2.2) : ' + L1 + #13#10 +
    '  • Edge WebView2 Runtime   : ' + L2 + #13#10 +
    '  • vise-mnk.asi / vise-vfs : ' + L3 + ' / ' + L4;

  LastDepsDir := D;
end;

procedure MontreDossier(Sender: TObject);
var
  D, G, Runner, VVer: string;
begin
  D := AddBackslash(Racine(WizardForm.DirEdit.Text));
  Runner := NomLanceur(D);
  if Runner <> '' then
  begin
    if MoteurVise(D) or MoteurVise(D + 'native') then
    begin
      VVer := ViseVersionInDir(D + 'native');
      if VVer = '' then VVer := ViseVersionInDir(D);
      LauncherStatusLbl.Caption := CustomMessage('FoundEngine') + ' ' + Runner;
      if MoteurVise(D) then LauncherStatusLbl.Caption := LauncherStatusLbl.Caption + ' [Classic]';
      if MoteurVise(D + 'native') then LauncherStatusLbl.Caption := LauncherStatusLbl.Caption + ' [Native]';
      if VVer <> '' then LauncherStatusLbl.Caption := LauncherStatusLbl.Caption + ' — VISE v' + VVer;
    end
    else
      LauncherStatusLbl.Caption := CustomMessage('FoundNoVise') + ' (' + Runner + ')';
  end
  else
    LauncherStatusLbl.Caption := CustomMessage('NoLauncherShort');

  if (GameDirEdit <> nil) and (Trim(GameDirEdit.Text) = '') then
  begin
    G := DetectGameDir(D);
    if G <> '' then GameDirEdit.Text := G;
  end;
  if GameStatusLbl <> nil then RefreshGameStatus();
  if DepsStatusLbl <> nil then RefreshSmartDeps();
end;

procedure OnGameDirChange(Sender: TObject);
begin
  RefreshGameStatus();
end;

procedure OnBrowseGameClick(Sender: TObject);
var
  Dir: string;
begin
  Dir := RemoveBackslashUnlessRoot(Trim(GameDirEdit.Text));
  if BrowseForFolder(CustomMessage('BrowseGameTitle'), Dir, False) then
  begin
    GameDirEdit.Text := RemoveBackslashUnlessRoot(Dir);
    RefreshGameStatus();
  end;
end;

procedure InitializeWizard();
var
  TopY: Integer;
  G: string;
begin
  LauncherStatusLbl := TNewStaticText.Create(WizardForm);
  LauncherStatusLbl.Parent := WizardForm.SelectDirPage;
  LauncherStatusLbl.AutoSize := False;
  LauncherStatusLbl.WordWrap := True;
  LauncherStatusLbl.Left := WizardForm.DirEdit.Left;
  LauncherStatusLbl.Top := WizardForm.DirEdit.Top + WizardForm.DirEdit.Height + ScaleY(6);
  LauncherStatusLbl.Width := WizardForm.SelectDirPage.ClientWidth - LauncherStatusLbl.Left - ScaleX(4);
  LauncherStatusLbl.Height := ScaleY(28);

  TopY := LauncherStatusLbl.Top + LauncherStatusLbl.Height + ScaleY(6);

  GameLbl := TNewStaticText.Create(WizardForm);
  GameLbl.Parent := WizardForm.SelectDirPage;
  GameLbl.AutoSize := False;
  GameLbl.WordWrap := True;
  GameLbl.Left := WizardForm.DirEdit.Left;
  GameLbl.Top := TopY;
  GameLbl.Width := WizardForm.SelectDirPage.ClientWidth - GameLbl.Left - ScaleX(4);
  GameLbl.Height := ScaleY(16);
  GameLbl.Caption := CustomMessage('GameDirLbl');

  TopY := GameLbl.Top + GameLbl.Height + ScaleY(2);

  GameDirEdit := TNewEdit.Create(WizardForm);
  GameDirEdit.Parent := WizardForm.SelectDirPage;
  GameDirEdit.Left := WizardForm.DirEdit.Left;
  GameDirEdit.Top := TopY;
  GameDirEdit.Width := WizardForm.DirEdit.Width;
  GameDirEdit.Height := WizardForm.DirEdit.Height;
  GameDirEdit.OnChange := @OnGameDirChange;

  BtnBrowseGame := TNewButton.Create(WizardForm);
  BtnBrowseGame.Parent := WizardForm.SelectDirPage;
  BtnBrowseGame.Left := WizardForm.DirBrowseButton.Left;
  BtnBrowseGame.Top := TopY - ScaleY(1);
  BtnBrowseGame.Width := WizardForm.DirBrowseButton.Width;
  BtnBrowseGame.Height := WizardForm.DirBrowseButton.Height;
  BtnBrowseGame.Caption := CustomMessage('BrowseGame');
  BtnBrowseGame.OnClick := @OnBrowseGameClick;

  GameStatusLbl := TNewStaticText.Create(WizardForm);
  GameStatusLbl.Parent := WizardForm.SelectDirPage;
  GameStatusLbl.AutoSize := False;
  GameStatusLbl.WordWrap := True;
  GameStatusLbl.Left := WizardForm.DirEdit.Left;
  GameStatusLbl.Top := GameDirEdit.Top + GameDirEdit.Height + ScaleY(4);
  GameStatusLbl.Width := WizardForm.SelectDirPage.ClientWidth - GameStatusLbl.Left - ScaleX(4);
  GameStatusLbl.Height := ScaleY(26);

  DepsStatusLbl := TNewStaticText.Create(WizardForm);
  DepsStatusLbl.Parent := WizardForm.SelectComponentsPage;
  DepsStatusLbl.AutoSize := False;
  DepsStatusLbl.WordWrap := True;
  DepsStatusLbl.Left := WizardForm.ComponentsList.Left;
  DepsStatusLbl.Top := WizardForm.ComponentsList.Top + WizardForm.ComponentsList.Height - ScaleY(78);
  DepsStatusLbl.Width := WizardForm.ComponentsList.Width;
  DepsStatusLbl.Height := ScaleY(76);
  WizardForm.ComponentsList.Height := WizardForm.ComponentsList.Height - ScaleY(84);

  G := DetectGameDir(WizardForm.DirEdit.Text);
  if G <> '' then GameDirEdit.Text := G;

  RendererPage := CreateInputOptionPage(
    wpSelectComponents,
    CustomMessage('RendTitle'),
    CustomMessage('RendSub'),
    CustomMessage('RendDesc'),
    True,
    False
  );
  RendererPage.Add(CustomMessage('RendCpu'));
  RendererPage.Add(CustomMessage('RendGpu'));
  RendererPage.SelectedValueIndex := 0;

  WizardForm.DirEdit.OnChange := @MontreDossier;
  MontreDossier(nil);
end;

procedure CurPageChanged(CurPageID: Integer);
begin
  if CurPageID = wpSelectComponents then
  begin
    if LastDepsDir <> AddBackslash(Racine(WizardForm.DirEdit.Text)) then
      RefreshSmartDeps();
  end;
end;

function JeuOuvert(Dossier: string): Boolean;
var
  Wmi, Service, Liste: Variant;
  D: string;
begin
  D := AddBackslash(Dossier);
  StringChangeEx(D, '\', '\\', True);
  StringChangeEx(D, '[', '[[]', True);
  StringChangeEx(D, '''', '\''', True);
  try
    Wmi := CreateOleObject('WbemScripting.SWbemLocator');
    Service := Wmi.ConnectServer('.', 'root\cimv2');
    Liste := Service.ExecQuery(
      'SELECT Name FROM Win32_Process WHERE ' +
      '(ExecutablePath LIKE ''' + D + '%'' AND NOT Name LIKE ''%launcher%'') OR ' +
      'Name = ''game_scarlett_master.exe'''
    );
    Result := Liste.Count > 0;
  except
    Result := False;
  end;
end;

function Souci(Dossier: string): string;
begin
  Result := '';
  if not EstLanceurValide(Dossier) then
  begin
    Result := CustomMessage('NoLauncher');
    Exit;
  end;
  if JeuOuvert(Dossier) then Result := CustomMessage('Running');
end;

function NextButtonClick(Page: Integer): Boolean;
var
  S: string;
begin
  Result := True;
  if Page = wpSelectDir then
  begin
    WizardForm.DirEdit.Text := Racine(WizardForm.DirEdit.Text);
    S := Souci(WizardDirValue);
    Result := (S = '');
    if not Result then
      SuppressibleMsgBox(S, mbError, MB_OK, IDOK)
    else
      RefreshSmartDeps();
  end
  else if Page = wpSelectComponents then
  begin
    if (not MoteurVise(WizardDirValue)) and (not MoteurVise(AddBackslash(WizardDirValue) + 'native')) and (not WizardIsComponentSelected('dep_vise')) then
    begin
      SuppressibleMsgBox(CustomMessage('NeedVise'), mbError, MB_OK, IDOK);
      Result := False;
    end;
  end;
end;

function PrepareToInstall(var NeedsRestart: Boolean): string;
begin
  Result := Souci(WizardDirValue);
end;

procedure WritePluginIni(Dir: string; UseCpu: Boolean);
var
  Rend, Content: string;
begin
  if UseCpu then Rend := 'cpu' else Rend := 'gpu';
  Content :=
    '[discordleonida]' + #13#10 +
    '; WebView2 renderer: cpu (recommended, zero GPU / DLSS FG conflict) or gpu' + #13#10 +
    'renderer = ' + Rend + #13#10 +
    '; Lite mode disables voice calls and screen sharing for maximum FPS' + #13#10 +
    'mode = lite' + #13#10 +
    '; In-game HUD notifications while the phone is put away' + #13#10 +
    'notifications = true' + #13#10 +
    '; Pause keyboard hotkeys of other mods while Discord is open (OFF by default; toggle in Menu > Lite & Display)' + #13#10 +
    'block_other_mods = false' + #13#10;
  ForceDirectories(AddBackslash(Dir) + 'plugins');
  SaveStringToFile(AddBackslash(Dir) + 'plugins\phone_discord.ini', UTF8Encode(Content), False);
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  Rac, G, Gd: string;
  UseCpu: Boolean;
begin
  if CurStep <> ssPostInstall then Exit;
  Rac := AddBackslash(WizardDirValue);
  UseCpu := (RendererPage = nil) or (RendererPage.SelectedValueIndex = 0);
  if TargetClassic() then WritePluginIni(Rac, UseCpu);
  if TargetNative() then WritePluginIni(Rac + 'native', UseCpu);
  G := RemoveBackslashUnlessRoot(Trim(GameDirEdit.Text));
  if EstZoneJeu(G) and (not EstZoneJeu(Rac)) then
  begin
    Gd := Rac + 'game-dir.txt';
    if not FileExists(Gd) then
      SaveStringToFile(Gd, UTF8Encode(G), False);
  end;
end;
