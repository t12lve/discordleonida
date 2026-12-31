# Installe ou retire DiscordLeonida Lite (v0.9.3) dans votre lanceur GTA VI (Tequila, VODKA, Darner, LMB, Beddie).
# Ne touche ni aux sauvegardes, ni à VISE, ni à votre session phone_discord_data\ (sauf -PurgeSession).
#   installer.ps1 [-Retirer] [-PurgeSession] [-Lanceur <dossier>] [-Jeu <dossier>]
#                 [-Renderer cpu|gpu] [-InstallVise] [-InstallMnk] [-InstallVfs]
param(
    [switch]$Retirer,
    [switch]$PurgeSession,
    [string]$Lanceur,
    [string]$Jeu,
    [ValidateSet('cpu', 'gpu')]
    [string]$Renderer = 'cpu',
    [switch]$InstallVise,
    [switch]$InstallMnk,
    [switch]$InstallVfs
)

$ErrorActionPreference = 'Stop'

function Dire([string]$fr, [string]$en) {
    if ((Get-UICulture).TwoLetterISOLanguageName -eq 'fr') { $fr } else { $en }
}

function Normalize-PathSafe([string]$p) {
    if ([string]::IsNullOrWhiteSpace($p)) { return '' }
    return $p.Trim().TrimEnd('\', '/')
}

function Is-GameDir([string]$dir) {
    $d = Normalize-PathSafe $dir
    if (-not $d -or -not (Test-Path -LiteralPath $d -PathType Container)) { return $false }
    return (Test-Path -LiteralPath (Join-Path $d 'data\ttdb') -PathType Container) -or
           (Test-Path -LiteralPath (Join-Path $d 'game_scarlett_master.exe') -PathType Leaf)
}

function Has-ViseCore([string]$engineDir) {
    $d = Normalize-PathSafe $engineDir
    if (-not $d) { return $false }
    return (Test-Path -LiteralPath (Join-Path $d 'vise_core.dll') -PathType Leaf) -and
           (Test-Path -LiteralPath (Join-Path $d 'plugins\vise-luau.asi') -PathType Leaf)
}

function Get-ViseVersion([string]$engineDir) {
    $manifest = Join-Path (Normalize-PathSafe $engineDir) 'vise-bundle.json'
    if (-not (Test-Path -LiteralPath $manifest -PathType Leaf)) { return '' }
    try { return [string]((Get-Content -LiteralPath $manifest -Raw -Encoding UTF8 | ConvertFrom-Json).version) } catch { return '' }
}

function Test-ViseMinVersion([string]$ver, [version]$minVer) {
    if (-not $ver) { return $false }
    if ($ver -match '^(\d+\.\d+(?:\.\d+)?)') {
        try { return ([version]$Matches[1]) -ge $minVer } catch { return $false }
    }
    return $false
}

function Get-RunnerName([string]$dir) {
    $d = Normalize-PathSafe $dir
    if (-not $d -or -not (Test-Path -LiteralPath $d -PathType Container)) { return '' }
    if (Test-Path -LiteralPath (Join-Path $d 'tequila.exe') -PathType Leaf) { return 'Tequila' }
    if (Test-Path -LiteralPath (Join-Path $d 'vodka.exe') -PathType Leaf) { return 'VODKA' }
    if ((Test-Path -LiteralPath (Join-Path $d 'darner.exe') -PathType Leaf) -or (Test-Path -LiteralPath (Join-Path $d 'darner-native.exe') -PathType Leaf)) { return 'Darner' }
    if ((Test-Path -LiteralPath (Join-Path $d 'larp.exe') -PathType Leaf) -or (Test-Path -LiteralPath (Join-Path $d 'larp-native.exe') -PathType Leaf)) { return 'LMB' }
    if ((Test-Path -LiteralPath (Join-Path $d 'beddie-launcher.exe') -PathType Leaf) -or (Test-Path -LiteralPath (Join-Path $d 'beddie.exe') -PathType Leaf)) { return 'Beddie' }
    if ((Has-ViseCore $d) -or (Has-ViseCore (Join-Path $d 'native'))) { return 'VISE' }
    return ''
}

function Get-WebView2Version() {
    $paths = @(
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}',
        'HKLM:\SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}',
        'HKCU:\Software\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}'
    )
    foreach ($rp in $paths) {
        try {
            $pv = (Get-ItemProperty -LiteralPath $rp -Name pv -ErrorAction SilentlyContinue).pv
            if ($pv -and $pv -ne '0.0.0.0') { return [string]$pv }
        } catch {}
    }
    return ''
}

function Find-LauncherDir($cfgObj) {
    if ($cfgObj -and $cfgObj.paths -and $cfgObj.paths.larpExe) {
        $cand = Normalize-PathSafe (Split-Path -Parent ([string]$cfgObj.paths.larpExe))
        if (Get-RunnerName $cand) { return $cand }
    }
    foreach ($root in @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
                        'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*')) {
        foreach ($it in (Get-ItemProperty -Path $root -ErrorAction SilentlyContinue)) {
            $loc = Normalize-PathSafe ([string]$it.InstallLocation)
            if (Get-RunnerName $loc) { return $loc }
        }
    }
    foreach ($drv in (Get-PSDrive -PSProvider FileSystem -ErrorAction SilentlyContinue)) {
        if (-not (Test-Path -LiteralPath $drv.Root)) { continue }
        $lvl1 = Get-ChildItem -LiteralPath $drv.Root -Directory -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -notmatch '^\$' -and $_.Name -notin @('Windows','ProgramData','System Volume Information','Recovery','PerfLogs') }
        foreach ($d1 in $lvl1) {
            if (Get-RunnerName $d1.FullName) { return $d1.FullName }
            foreach ($d2 in (Get-ChildItem -LiteralPath $d1.FullName -Directory -ErrorAction SilentlyContinue)) {
                if (Get-RunnerName $d2.FullName) { return $d2.FullName }
            }
        }
    }
    return ''
}

function Test-GameRunning([string]$launcherDir) {
    $norm = (Normalize-PathSafe $launcherDir).ToLowerInvariant()
    foreach ($p in (Get-Process -ErrorAction SilentlyContinue)) {
        if ($p.ProcessName -eq 'game_scarlett_master') { return $true }
        if ($p.ProcessName -match '^(tequila|vodka|darner|larp|beddie)' -and $p.ProcessName -notmatch 'launcher') {
            $pp = $null
            try { $pp = $p.Path } catch {}
            if (-not $pp -or ($norm -and $pp.ToLowerInvariant().StartsWith($norm))) { return $true }
        }
    }
    return $false
}

function Install-ViseBundle([string]$srcDeps, [string]$targetDir, [bool]$withCore, [bool]$withMnk, [bool]$withVfs) {
    if (-not (Test-Path -LiteralPath $srcDeps -PathType Container)) {
        throw (Dire "Dossier _deps_vise introuvable : utilisez DiscordLeonida-Setup-v0.9.2.exe pour installer VISE automatiquement." "_deps_vise not found: use DiscordLeonida-Setup-v0.9.2.exe to install VISE automatically.")
    }
    if ($withCore) {
        foreach ($f in @('xinput1_4.dll', 'vise_core.dll', 'ViceHook.dll', 'vise-bundle.json')) {
            $sf = Join-Path $srcDeps $f
            if (Test-Path -LiteralPath $sf -PathType Leaf) { Copy-Item -LiteralPath $sf -Destination (Join-Path $targetDir $f) -Force }
        }
        $vhSrc = Join-Path $srcDeps 'ViceHook.ini'
        $vhDst = Join-Path $targetDir 'ViceHook.ini'
        if ((Test-Path -LiteralPath $vhSrc -PathType Leaf) -and -not (Test-Path -LiteralPath $vhDst -PathType Leaf)) {
            Copy-Item -LiteralPath $vhSrc -Destination $vhDst
        }
        New-Item -ItemType Directory -Force (Join-Path $targetDir 'plugins') | Out-Null
        Copy-Item -LiteralPath (Join-Path $srcDeps 'plugins\vise-luau.asi') -Destination (Join-Path $targetDir 'plugins\vise-luau.asi') -Force
        foreach ($sub in @('profiles', 'scripts\lib')) {
            $sDir = Join-Path $srcDeps $sub
            if (Test-Path -LiteralPath $sDir -PathType Container) {
                $dDir = Join-Path $targetDir $sub
                New-Item -ItemType Directory -Force $dDir | Out-Null
                Copy-Item -Path (Join-Path $sDir '*') -Destination $dDir -Recurse -Force
            }
        }
    }
    foreach ($opt in @(@($withMnk, 'vise-mnk.asi'), @($withVfs, 'vise-vfs.asi'))) {
        if ($opt[0]) {
            $sf = Join-Path $srcDeps ("plugins\" + $opt[1])
            if (Test-Path -LiteralPath $sf -PathType Leaf) {
                New-Item -ItemType Directory -Force (Join-Path $targetDir 'plugins') | Out-Null
                Copy-Item -LiteralPath $sf -Destination (Join-Path $targetDir ("plugins\" + $opt[1])) -Force
            }
        }
    }
}

try {
    $cfgPath = Join-Path $env:APPDATA 'app.tequila.launcher\launcher-config.json'
    $cfgObj = $null
    if (Test-Path -LiteralPath $cfgPath -PathType Leaf) {
        try { $cfgObj = Get-Content -LiteralPath $cfgPath -Raw -Encoding UTF8 | ConvertFrom-Json } catch {}
    }

    if (-not $Lanceur) {
        $Lanceur = Find-LauncherDir $cfgObj
        if (-not $Lanceur) {
            throw (Dire "Aucun lanceur GTA VI trouvé automatiquement. Passez -Lanceur <dossier>." "No GTA VI runner found automatically. Pass -Lanceur <folder>.")
        }
    } else {
        $Lanceur = Normalize-PathSafe $Lanceur
        $leaf = (Split-Path -Leaf $Lanceur).ToLowerInvariant()
        if ($leaf -in @('packages', 'plugins', 'mods', 'scripts')) { $Lanceur = Split-Path -Parent $Lanceur }
        elseif ($leaf -eq 'native' -and (Get-RunnerName (Split-Path -Parent $Lanceur))) { $Lanceur = Split-Path -Parent $Lanceur }
    }

    $runner = Get-RunnerName $Lanceur
    if (-not $runner) {
        throw (Dire "Lanceur GTA VI invalide dans « $Lanceur »." "Invalid GTA VI runner folder: `"$Lanceur`".")
    }
    if (Test-GameRunning $Lanceur) {
        throw (Dire "GTA VI tourne actuellement. Fermez le jeu puis recommencez." "GTA VI is running. Close the game and try again.")
    }

    $nativeDir = Join-Path $Lanceur 'native'
    $hasNative = Test-Path -LiteralPath $nativeDir -PathType Container
    $hasClassicVise = Has-ViseCore $Lanceur
    $hasNativeVise = $hasNative -and (Has-ViseCore $nativeDir)
    $vClassic = Get-ViseVersion $Lanceur
    $vNative = if ($hasNative) { Get-ViseVersion $nativeDir } else { '' }
    $vDetected = if ($vNative) { $vNative } else { $vClassic }
    $viseOk = (Test-ViseMinVersion $vNative ([version]'1.2.2')) -or (Test-ViseMinVersion $vClassic ([version]'1.2.2'))
    $wvVer = Get-WebView2Version

    Write-Host "=== DiscordLeonida Lite v0.9.3 ==="
    Write-Host ((Dire "Lanceur détecté  : " "Detected runner  : ") + "$runner ($Lanceur)")
    Write-Host ("  VISE (>= 1.2.2)  : " + $(if ($viseOk) { "v$vDetected [OK]" } elseif ($hasClassicVise -or $hasNativeVise) { "v$vDetected " + (Dire "[ANCIEN - MAJ conseillée]" "[OUTDATED - update recommended]") } else { Dire "[MANQUANT]" "[MISSING]" }))
    Write-Host ("  Edge WebView2    : " + $(if ($wvVer) { "v$wvVer [OK]" } else { Dire "[MANQUANT - https://developer.microsoft.com/microsoft-edge/webview2/]" "[MISSING - https://developer.microsoft.com/microsoft-edge/webview2/]" }))
    if (-not $Retirer) {
        Write-Host ((Dire "  Rendu WebView2   : " "  WebView2 render  : ") + $Renderer.ToUpperInvariant() + $(if ($Renderer -eq 'cpu') { Dire " (recommandé — fluide avec DLSS FG / RT)" " (recommended — smooth with DLSS FG / RT)" } else { Dire " (accélération matérielle GPU)" " (GPU hardware acceleration)" }))
    }

    if (-not $Retirer -and ($InstallVise -or $InstallMnk -or $InstallVfs)) {
        $depsSrc = Join-Path $PSScriptRoot '_deps_vise'
        $targetsForDeps = @()
        if ($hasNative -and ($hasNativeVise -or -not $hasClassicVise)) { $targetsForDeps += $nativeDir }
        if ($hasClassicVise -or -not $hasNative) { $targetsForDeps += $Lanceur }
        foreach ($td in ($targetsForDeps | Select-Object -Unique)) {
            Install-ViseBundle $depsSrc $td ([bool]$InstallVise) ([bool]$InstallMnk) ([bool]$InstallVfs)
            Write-Host ((Dire "Dépendances VISE mises à jour : " "VISE dependencies updated: ") + $td)
        }
        $hasClassicVise = Has-ViseCore $Lanceur
        $hasNativeVise = $hasNative -and (Has-ViseCore $nativeDir)
    }

    $moteurs = @()
    if ($hasClassicVise) { $moteurs += $Lanceur }
    if ($hasNativeVise)  { $moteurs += $nativeDir }
    if (-not $moteurs) {
        if ($Retirer) { Write-Host (Dire "Aucun moteur VISE détecté : rien à retirer." "No VISE engine found: nothing to remove."); exit 0 }
        throw (Dire "VISE n'est pas installé dans « $Lanceur ». Utilisez DiscordLeonida-Setup-v0.9.2.exe ou installez VISE >= 1.2.2." "VISE is not installed in `"$Lanceur`". Use DiscordLeonida-Setup-v0.9.2.exe or install VISE >= 1.2.2.")
    }

    $srcAsi = Join-Path $PSScriptRoot 'plugins\phone_discord.asi'
    $srcLuau = Join-Path $PSScriptRoot 'scripts\phone_discord.luau'
    $srcDir = Join-Path $PSScriptRoot 'scripts\phone_discord'
    if (-not $Retirer -and (-not (Test-Path -LiteralPath $srcAsi) -or -not (Test-Path -LiteralPath $srcLuau) -or -not (Test-Path -LiteralPath $srcDir))) {
        throw (Dire "Fichiers du mod manquants dans « $PSScriptRoot »." "Mod files missing in `"$PSScriptRoot`".")
    }

    foreach ($m in $moteurs) {
        $dstAsi = Join-Path $m 'plugins\phone_discord.asi'
        $dstIni = Join-Path $m 'plugins\phone_discord.ini'
        $dstLuau = Join-Path $m 'scripts\phone_discord.luau'
        $dstDir = Join-Path $m 'scripts\phone_discord'
        if ($Retirer) {
            foreach ($p in @($dstAsi, $dstIni, $dstLuau, $dstDir)) {
                if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Recurse -Force }
            }
            if ($PurgeSession) {
                $sess = Join-Path $m 'phone_discord_data'
                if (Test-Path -LiteralPath $sess) { Remove-Item -LiteralPath $sess -Recurse -Force }
            }
            Write-Host ((Dire "Retiré : " "Removed: ") + $m)
            continue
        }
        New-Item -ItemType Directory -Force (Join-Path $m 'plugins') | Out-Null
        New-Item -ItemType Directory -Force (Join-Path $m 'scripts') | Out-Null
        Copy-Item -LiteralPath $srcAsi -Destination $dstAsi -Force
        Copy-Item -LiteralPath $srcLuau -Destination $dstLuau -Force
        $iniContent = @(
            "[discordleonida]",
            "; WebView2 renderer: cpu (recommended, zero GPU / DLSS FG conflict) or gpu",
            "renderer = $Renderer",
            "; Lite mode disables voice calls and screen sharing for maximum FPS",
            "mode = lite",
            "; In-game HUD notifications while the phone is put away",
            "notifications = true",
            "; Pause keyboard hotkeys of other mods while Discord is open (OFF by default; toggle in Menu > Lite & Display)",
            "block_other_mods = false"
        ) -join "`r`n"
        [System.IO.File]::WriteAllText($dstIni, $iniContent + "`r`n", (New-Object System.Text.UTF8Encoding($false)))
        if (Test-Path -LiteralPath $dstDir) { Remove-Item -LiteralPath $dstDir -Recurse -Force }
        Copy-Item -LiteralPath $srcDir -Destination $dstDir -Recurse -Force
        Write-Host ((Dire "Installé : " "Installed: ") + "$m (Lite / $($Renderer.ToUpperInvariant()))")
    }

    if (-not $Retirer -and -not $wvVer) {
        Write-Warning (Dire "Microsoft Edge WebView2 Runtime non détecté : installez-le depuis https://developer.microsoft.com/microsoft-edge/webview2/" "Microsoft Edge WebView2 Runtime not detected: install it from https://developer.microsoft.com/microsoft-edge/webview2/")
    }

    Write-Host (Dire "Terminé ! Lancez le jeu et ouvrez l'icône Discord sur votre téléphone." "Done! Launch the game and open the Discord icon on your phone.")
} catch {
    Write-Error $_
    exit 1
}
