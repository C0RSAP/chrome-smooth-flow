$ErrorActionPreference = 'Stop'

try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $OutputEncoding = [System.Text.Encoding]::UTF8
} catch {}

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
} catch {}

$RepoZipUrl = 'https://github.com/C0RSAP/chrome-smooth-flow/archive/refs/heads/main.zip'
$InstallRoot = Join-Path $env:LOCALAPPDATA 'ChromeSmoothFlow'
$ExtDir = Join-Path $InstallRoot 'extension'
$ThemeDir = Join-Path $InstallRoot 'theme'
$ChromeUserData = Join-Path $env:LOCALAPPDATA 'Google\Chrome\User Data'
$DesiredFlags = @(
    'smooth-scrolling@1',
    'enable-gpu-rasterization@1',
    'enable-zero-copy@1',
    'enable-parallel-downloading@1',
    'enable-quic@1'
)

function Write-Step([string]$Text) { Write-Host "  [>] $Text" -ForegroundColor Cyan }
function Write-Ok([string]$Text)   { Write-Host "  [+] $Text" -ForegroundColor Green }
function Write-Warn([string]$Text) { Write-Host "  [!] $Text" -ForegroundColor Yellow }

function Find-ChromeExe {
    $candidates = @(
        (Join-Path $env:ProgramFiles 'Google\Chrome\Application\chrome.exe'),
        (Join-Path ${env:ProgramFiles(x86)} 'Google\Chrome\Application\chrome.exe'),
        (Join-Path $env:LOCALAPPDATA 'Google\Chrome\Application\chrome.exe')
    )
    foreach ($c in $candidates) {
        if ($c -and (Test-Path $c)) { return $c }
    }
    return $null
}

function Close-ChromeGracefully {
    $procs = Get-Process chrome -ErrorAction SilentlyContinue
    if (-not $procs) { return $true }

    Write-Step 'Аккуратно закрываю Chrome (вкладки сохранятся)...'
    foreach ($p in $procs) {
        if ($p.MainWindowHandle -ne 0) {
            try { $null = $p.CloseMainWindow() } catch {}
        }
    }

    $deadline = (Get-Date).AddSeconds(10)
    while ((Get-Process chrome -ErrorAction SilentlyContinue) -and (Get-Date) -lt $deadline) {
        Start-Sleep -Milliseconds 300
    }

    if (-not (Get-Process chrome -ErrorAction SilentlyContinue)) {
        return $true
    }

    Write-Warn 'Chrome ещё открыт (возможно, ждёт подтверждения закрытия вкладки).'
    Write-Host '      Закрой Chrome вручную и нажми Enter (или введи S чтобы пропустить настройку Chrome): ' -NoNewline -ForegroundColor Gray
    $ans = Read-Host
    if ($ans -match '^[sS]$') { return $false }

    $deadline2 = (Get-Date).AddSeconds(5)
    while ((Get-Process chrome -ErrorAction SilentlyContinue) -and (Get-Date) -lt $deadline2) {
        Start-Sleep -Milliseconds 300
    }
    return (-not (Get-Process chrome -ErrorAction SilentlyContinue))
}

function Patch-ChromeJsonFiles([string]$LocalStateFile, [string]$UserDataRoot, [string[]]$Flags) {
    if ($PSVersionTable.PSVersion.Major -ge 7) {
        $utf8 = New-Object System.Text.UTF8Encoding($false)
        function Ensure-Ht($ht, [string]$k) {
            if (-not $ht.ContainsKey($k) -or -not ($ht[$k] -is [hashtable])) { $ht[$k] = @{} }
            return $ht[$k]
        }

        $ls = [System.IO.File]::ReadAllText($LocalStateFile, $utf8) | ConvertFrom-Json -AsHashtable
        (Ensure-Ht $ls 'hardware_acceleration_mode')['enabled'] = $true
        (Ensure-Ht $ls 'background_mode')['enabled'] = $false
        $he = Ensure-Ht (Ensure-Ht $ls 'performance_tuning') 'high_efficiency_mode'
        $he['state'] = 2
        $he['aggressiveness'] = 2

        $br = Ensure-Ht $ls 'browser'
        $prefixes = $Flags | ForEach-Object { ($_.Split('@')[0]) + '@' }
        $kept = @()
        if ($br.ContainsKey('enabled_labs_experiments') -and $null -ne $br['enabled_labs_experiments']) {
            foreach ($item in $br['enabled_labs_experiments']) {
                $s = [string]$item
                $isManaged = $false
                foreach ($pr in $prefixes) { if ($s.StartsWith($pr)) { $isManaged = $true; break } }
                if (-not $isManaged -and $s.Length -gt 0) { $kept += $s }
            }
        }
        $br['enabled_labs_experiments'] = @($kept + $Flags)

        $profileName = 'Default'
        if ($ls.ContainsKey('profile') -and ($ls['profile'] -is [hashtable]) -and $ls['profile']['last_used']) {
            $cand = [string]$ls['profile']['last_used']
            if (Test-Path (Join-Path $UserDataRoot "$cand\Preferences")) { $profileName = $cand }
        }
        [System.IO.File]::WriteAllText($LocalStateFile, ($ls | ConvertTo-Json -Depth 100 -Compress), $utf8)

        $prefsFile = Join-Path $UserDataRoot "$profileName\Preferences"
        if (Test-Path $prefsFile) {
            $pfBak = "$prefsFile.smoothflow.bak"
            if (-not (Test-Path $pfBak)) { Copy-Item $prefsFile $pfBak -Force }
            $pf = [System.IO.File]::ReadAllText($prefsFile, $utf8) | ConvertFrom-Json -AsHashtable
            (Ensure-Ht $pf 'NewTabPage')['FooterVisible'] = $false
            (Ensure-Ht $pf 'net')['network_prediction_options'] = 0
            $fonts = Ensure-Ht (Ensure-Ht (Ensure-Ht $pf 'webkit') 'webprefs') 'fonts'
            (Ensure-Ht $fonts 'standard')['Zyyy'] = 'Manrope'
            (Ensure-Ht $fonts 'sansserif')['Zyyy'] = 'Manrope'
            $th = Ensure-Ht (Ensure-Ht $pf 'browser') 'theme'
            $th['color_scheme'] = 2
            $th['color_scheme2'] = 2
            [System.IO.File]::WriteAllText($prefsFile, ($pf | ConvertTo-Json -Depth 100 -Compress), $utf8)
        }
        return $profileName
    }

    if (-not ('CsfChromePatcher' -as [type])) {
        $csharp = @'
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;
using System.Web.Script.Serialization;

public static class CsfChromePatcher {
    private static JavaScriptSerializer Ser() {
        var s = new JavaScriptSerializer();
        s.MaxJsonLength = 67108864;
        return s;
    }
    private static Dictionary<string, object> Ensure(Dictionary<string, object> d, string key) {
        if (!d.ContainsKey(key) || !(d[key] is Dictionary<string, object>)) {
            d[key] = new Dictionary<string, object>();
        }
        return (Dictionary<string, object>)d[key];
    }
    public static string PatchLocalState(string path, string[] desiredFlags) {
        var utf8 = new UTF8Encoding(false);
        var ser = Ser();
        var root = (Dictionary<string, object>)ser.DeserializeObject(File.ReadAllText(path, utf8));
        Ensure(root, "hardware_acceleration_mode")["enabled"] = true;
        Ensure(root, "background_mode")["enabled"] = false;
        var he = Ensure(Ensure(root, "performance_tuning"), "high_efficiency_mode");
        he["state"] = 2;
        he["aggressiveness"] = 2;

        var br = Ensure(root, "browser");
        var list = new List<object>();
        if (br.ContainsKey("enabled_labs_experiments") && br["enabled_labs_experiments"] is object[]) {
            foreach (var item in (object[])br["enabled_labs_experiments"]) {
                string s = item == null ? "" : item.ToString();
                bool managed = false;
                foreach (var df in desiredFlags) {
                    var prefix = df.Split('@')[0] + "@";
                    if (s.StartsWith(prefix, StringComparison.OrdinalIgnoreCase)) { managed = true; break; }
                }
                if (!managed && s.Length > 0) list.Add(s);
            }
        }
        foreach (var df in desiredFlags) list.Add(df);
        br["enabled_labs_experiments"] = list.ToArray();

        string profile = "Default";
        if (root.ContainsKey("profile") && root["profile"] is Dictionary<string, object>) {
            var pr = (Dictionary<string, object>)root["profile"];
            if (pr.ContainsKey("last_used") && pr["last_used"] != null) profile = pr["last_used"].ToString();
        }
        File.WriteAllText(path, ser.Serialize(root), utf8);
        return profile;
    }
    public static void PatchPreferences(string path) {
        var utf8 = new UTF8Encoding(false);
        var ser = Ser();
        var root = (Dictionary<string, object>)ser.DeserializeObject(File.ReadAllText(path, utf8));
        Ensure(root, "NewTabPage")["FooterVisible"] = false;
        Ensure(root, "net")["network_prediction_options"] = 0;
        var fonts = Ensure(Ensure(Ensure(root, "webkit"), "webprefs"), "fonts");
        Ensure(fonts, "standard")["Zyyy"] = "Manrope";
        Ensure(fonts, "sansserif")["Zyyy"] = "Manrope";
        var th = Ensure(Ensure(root, "browser"), "theme");
        th["color_scheme"] = 2;
        th["color_scheme2"] = 2;
        File.WriteAllText(path, ser.Serialize(root), utf8);
    }
}
'@
        Add-Type -TypeDefinition $csharp -ReferencedAssemblies 'System.Web.Extensions'
    }

    $profileName = [CsfChromePatcher]::PatchLocalState($LocalStateFile, $Flags)
    if (-not (Test-Path (Join-Path $UserDataRoot "$profileName\Preferences"))) {
        $profileName = 'Default'
    }
    $prefsFile = Join-Path $UserDataRoot "$profileName\Preferences"
    if (Test-Path $prefsFile) {
        $pfBak = "$prefsFile.smoothflow.bak"
        if (-not (Test-Path $pfBak)) { Copy-Item $prefsFile $pfBak -Force }
        [CsfChromePatcher]::PatchPreferences($prefsFile)
    }
    return $profileName
}

Write-Host ''
Write-Host '  ============================================' -ForegroundColor DarkGray
Write-Host '    Chrome Smooth Flow — Установщик (v2.2)' -ForegroundColor White
Write-Host '    github.com/C0RSAP/chrome-smooth-flow' -ForegroundColor DarkGray
Write-Host '  ============================================' -ForegroundColor DarkGray
Write-Host ''

# 1. Download and extract extension + theme
$tmpRoot = Join-Path $env:TEMP ("csf_" + [Guid]::NewGuid().ToString('N').Substring(0, 8))
$zipPath = Join-Path $tmpRoot 'repo.zip'
$extractDir = Join-Path $tmpRoot 'extracted'

try {
    New-Item -ItemType Directory -Force -Path $tmpRoot | Out-Null
    Write-Step 'Скачиваю Chrome Smooth Flow с GitHub...'
    Invoke-WebRequest -Uri $RepoZipUrl -OutFile $zipPath -UseBasicParsing

    Write-Step 'Распаковываю расширение и тему...'
    Expand-Archive -Path $zipPath -DestinationPath $extractDir -Force
    $repoFolder = Get-ChildItem -Path $extractDir -Directory | Select-Object -First 1
    if (-not $repoFolder) { throw 'Не удалось найти папку внутри архива.' }

    $srcExt = Join-Path $repoFolder.FullName 'extension'
    $srcTheme = Join-Path $repoFolder.FullName 'theme'

    New-Item -ItemType Directory -Force -Path $InstallRoot | Out-Null
    if (Test-Path $ExtDir) { Remove-Item $ExtDir -Recurse -Force }
    if (Test-Path $ThemeDir) { Remove-Item $ThemeDir -Recurse -Force }

    Copy-Item -Path $srcExt -Destination $ExtDir -Recurse -Force
    Copy-Item -Path $srcTheme -Destination $ThemeDir -Recurse -Force
    Write-Ok "Файлы установлены в: $InstallRoot"
} finally {
    if (Test-Path $tmpRoot) { Remove-Item $tmpRoot -Recurse -Force -ErrorAction SilentlyContinue }
}

# 2. Install Manrope font for current Windows user
$fontSrc = Join-Path $ExtDir 'fonts\Manrope.ttf'
if (Test-Path $fontSrc) {
    try {
        Write-Step 'Устанавливаю шрифт Manrope для Windows...'
        $winFontsDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
        New-Item -ItemType Directory -Force -Path $winFontsDir | Out-Null
        $fontDst = Join-Path $winFontsDir 'Manrope.ttf'
        Copy-Item -Path $fontSrc -Destination $fontDst -Force -ErrorAction SilentlyContinue
        New-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts' `
            -Name 'Manrope (TrueType)' -Value $fontDst -PropertyType String -Force | Out-Null
        if (-not ('CsfFontReg' -as [type])) {
            Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; public class CsfFontReg { [DllImport("gdi32.dll")] public static extern int AddFontResource(string lpFileName); }'
        }
        $null = [CsfFontReg]::AddFontResource($fontDst)
        Write-Ok 'Шрифт Manrope установлен'
    } catch {
        Write-Warn "Не удалось зарегистрировать системный шрифт (не критично, на новой вкладке шрифт встроен): $($_.Exception.Message)"
    }
}

# 3. Configure Google Chrome smoothness flags, Memory Saver, NTP footer & fonts
$chromeExe = Find-ChromeExe
$localStatePath = Join-Path $ChromeUserData 'Local State'
$chromeConfigured = $false

if (Test-Path $localStatePath) {
    $closed = Close-ChromeGracefully
    if ($closed) {
        try {
            Write-Step 'Настраиваю флаги плавности, экономию ОЗУ и профиль Chrome...'
            $lsBak = "$localStatePath.smoothflow.bak"
            if (-not (Test-Path $lsBak)) { Copy-Item $localStatePath $lsBak -Force }
            $profileName = Patch-ChromeJsonFiles $localStatePath $ChromeUserData $DesiredFlags
            $chromeConfigured = $true
            Write-Ok "Настройки Chrome применены (профиль: $profileName, бэкапы сохранены)"
        } catch {
            Write-Warn "Не удалось пропатчить конфиг Chrome: $($_.Exception.Message)"
        }
    } else {
        Write-Warn 'Настройка конфига Chrome пропущена (Chrome остался открыт).'
    }
} else {
    Write-Warn 'Папка профиля Google Chrome не найдена — файлы всё равно скачаны и готовы к загрузке.'
}

# 4. Copy extension path to clipboard, open Chrome Extensions & Explorer
try { Set-Clipboard -Value $ExtDir } catch {}

if ($chromeExe) {
    Write-Step 'Запускаю Chrome и открываю chrome://extensions...'
    if ($chromeConfigured) {
        Start-Process $chromeExe -ArgumentList '--restore-last-session', 'chrome://extensions'
    } else {
        Start-Process $chromeExe -ArgumentList 'chrome://extensions'
    }
}

try {
    Start-Process explorer.exe -ArgumentList $InstallRoot
} catch {}

Write-Host ''
Write-Host '  ============================================' -ForegroundColor DarkGray
Write-Host '  ПОЧТИ ГОТОВО — остался 1 быстрый шаг (5 сек):' -ForegroundColor Green
Write-Host '  ============================================' -ForegroundColor DarkGray
Write-Host '  Chrome запрещает скриптам втихую ставить локальные расширения,' -ForegroundColor Gray
Write-Host '  поэтому я уже открыл тебе chrome://extensions и папку с файлами:' -ForegroundColor Gray
Write-Host ''
Write-Host '    1. В правом верхнем углу Chrome включи "Режим разработчика".' -ForegroundColor White
Write-Host '    2. Перетащи папку "extension" из проводника прямо на страницу' -ForegroundColor White
Write-Host '       chrome://extensions (или нажми "Загрузить распакованное" -> Ctrl+V).' -ForegroundColor White
Write-Host '    3. (По желанию) Так же перетащи папку "theme" для темы Space Gray.' -ForegroundColor White
Write-Host ''
Write-Host "  Папка установки: $InstallRoot" -ForegroundColor DarkGray
Write-Host '  (Путь к extension уже скопирован в буфер обмена)' -ForegroundColor DarkGray
Write-Host ''
