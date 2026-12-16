$ErrorActionPreference = 'Stop'

try {
    [Console]::InputEncoding = [System.Text.Encoding]::UTF8
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $OutputEncoding = [System.Text.Encoding]::UTF8
} catch {}

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
} catch {}

$RepoZipUrl  = 'https://github.com/C0RSAP/chrome-smooth-flow/archive/refs/heads/main.zip'
$InstallRoot = Join-Path $env:LOCALAPPDATA 'ChromeSmoothFlow'
$ExtDir      = Join-Path $InstallRoot 'extension'
$ThemeDir    = Join-Path $InstallRoot 'theme'
$BoxWidth    = 62

# --- UI Helpers ---
function Write-BoxTop {
    Write-Host ("  ╭" + ("─" * $BoxWidth) + "╮") -ForegroundColor DarkGray
}
function Write-BoxMid {
    Write-Host ("  ├" + ("─" * $BoxWidth) + "┤") -ForegroundColor DarkGray
}
function Write-BoxBot {
    Write-Host ("  ╰" + ("─" * $BoxWidth) + "╯") -ForegroundColor DarkGray
}
function Write-BoxLine([string]$Text = '', [ConsoleColor]$Color = [ConsoleColor]::Gray, [string]$Accent = '', [ConsoleColor]$AccentColor = [ConsoleColor]::Cyan) {
    $inner = $BoxWidth - 2
    $fullLen = $Accent.Length + $Text.Length
    $pad = if ($fullLen -lt $inner) { ' ' * ($inner - $fullLen) } else { '' }
    Write-Host '  │ ' -NoNewline -ForegroundColor DarkGray
    if ($Accent.Length -gt 0) {
        Write-Host $Accent -NoNewline -ForegroundColor $AccentColor
    }
    Write-Host ($Text + $pad) -NoNewline -ForegroundColor $Color
    Write-Host ' │' -ForegroundColor DarkGray
}
function Write-Section([int]$Num, [int]$Total, [string]$Title) {
    Write-Host ''
    Write-Host ("  [ $Num / $Total ] ") -NoNewline -ForegroundColor Cyan
    Write-Host $Title -ForegroundColor White
    Write-Host ("  " + ("─" * 64)) -ForegroundColor DarkGray
}
function Write-Step([string]$Text) {
    Write-Host '    → ' -NoNewline -ForegroundColor Cyan
    Write-Host $Text -ForegroundColor Gray
}
function Write-Ok([string]$Text) {
    Write-Host '    ✓ ' -NoNewline -ForegroundColor Green
    Write-Host $Text -ForegroundColor White
}
function Write-Warn([string]$Text) {
    Write-Host '    ! ' -NoNewline -ForegroundColor Yellow
    Write-Host $Text -ForegroundColor Yellow
}
function Write-Info([string]$Text) {
    Write-Host '    • ' -NoNewline -ForegroundColor DarkGray
    Write-Host $Text -ForegroundColor DarkGray
}

# --- Browser Discovery ---
function Find-FirstPath([string[]]$Paths) {
    foreach ($p in $Paths) {
        if ($p -and (Test-Path $p -ErrorAction SilentlyContinue)) { return $p }
    }
    return $null
}

function Get-BrowserCatalog {
    $items = @(
        [ordered]@{
            Key           = '1'
            Id            = 'chrome'
            Name          = 'Google Chrome'
            ShortName     = 'Chrome'
            ProcessName   = 'chrome'
            ExtUrl        = 'chrome://extensions'
            SupportsTheme = $true
            Tagline       = 'расширение + тема Space Gray + флаги + Memory Saver'
            UserData      = (Join-Path $env:LOCALAPPDATA 'Google\Chrome\User Data')
            ExeCandidates = @(
                (Join-Path $env:ProgramFiles 'Google\Chrome\Application\chrome.exe'),
                (Join-Path ${env:ProgramFiles(x86)} 'Google\Chrome\Application\chrome.exe'),
                (Join-Path $env:LOCALAPPDATA 'Google\Chrome\Application\chrome.exe')
            )
            Flags = @(
                'smooth-scrolling@1',
                'enable-gpu-rasterization@1',
                'enable-zero-copy@1',
                'enable-parallel-downloading@1',
                'enable-quic@1'
            )
            PatchMemorySaver = $true
            PatchNtpFooter   = $true
        },
        [ordered]@{
            Key           = '2'
            Id            = 'edge'
            Name          = 'Microsoft Edge'
            ShortName     = 'Edge'
            ProcessName   = 'msedge'
            ExtUrl        = 'edge://extensions'
            SupportsTheme = $true
            Tagline       = 'расширение + тема Space Gray + GPU-флаги'
            UserData      = (Join-Path $env:LOCALAPPDATA 'Microsoft\Edge\User Data')
            ExeCandidates = @(
                (Join-Path ${env:ProgramFiles(x86)} 'Microsoft\Edge\Application\msedge.exe'),
                (Join-Path $env:ProgramFiles 'Microsoft\Edge\Application\msedge.exe'),
                (Join-Path $env:LOCALAPPDATA 'Microsoft\Edge\Application\msedge.exe')
            )
            Flags = @(
                'enable-gpu-rasterization@1',
                'enable-zero-copy@1',
                'enable-parallel-downloading@1',
                'enable-quic@1',
                'ms-edge-smooth-scrolling@2'
            )
            PatchMemorySaver = $false
            PatchNtpFooter   = $false
        },
        [ordered]@{
            Key           = '3'
            Id            = 'yandex'
            Name          = 'Яндекс Браузер'
            ShortName     = 'Яндекс'
            ProcessName   = 'browser'
            ExtUrl        = 'browser://extensions'
            SupportsTheme = $false
            Tagline       = 'расширение + автоподмена Табло + GPU-флаги'
            UserData      = (Join-Path $env:LOCALAPPDATA 'Yandex\YandexBrowser\User Data')
            ExeCandidates = @(
                (Join-Path $env:LOCALAPPDATA 'Yandex\YandexBrowser\Application\browser.exe'),
                (Join-Path ${env:ProgramFiles(x86)} 'Yandex\YandexBrowser\Application\browser.exe'),
                (Join-Path $env:ProgramFiles 'Yandex\YandexBrowser\Application\browser.exe')
            )
            Flags = @(
                'smooth-scrolling@1',
                'enable-gpu-rasterization@1',
                'enable-zero-copy@1',
                'enable-parallel-downloading@1',
                'enable-quic@1'
            )
            PatchMemorySaver = $false
            PatchNtpFooter   = $false
        }
    )

    foreach ($b in $items) {
        $b.ExePath = Find-FirstPath $b.ExeCandidates
        $b.LocalStatePath = Join-Path $b.UserData 'Local State'
        $b.Installed = [bool]($b.ExePath -or (Test-Path $b.LocalStatePath -ErrorAction SilentlyContinue))
    }
    return $items
}

function Close-BrowserGracefully($Browser) {
    $pname = $Browser.ProcessName
    $procs = Get-Process -Name $pname -ErrorAction SilentlyContinue
    if (-not $procs) { return $true }

    Write-Step ("Аккуратно закрываю " + $Browser.Name + " (вкладки сохранятся)...")
    $hadWindow = $false
    foreach ($p in $procs) {
        if ($p.MainWindowHandle -ne 0) {
            $hadWindow = $true
            try { $null = $p.CloseMainWindow() } catch {}
        }
    }

    $deadline = (Get-Date).AddSeconds(8)
    while ((Get-Process -Name $pname -ErrorAction SilentlyContinue) -and (Get-Date) -lt $deadline) {
        Start-Sleep -Milliseconds 250
    }

    $left = Get-Process -Name $pname -ErrorAction SilentlyContinue
    if (-not $left) { return $true }

    # Edge and Yandex often keep headless Startup Boost / background processes alive after all windows close
    $visibleLeft = @($left | Where-Object { $_.MainWindowHandle -ne 0 })
    if ($visibleLeft.Count -eq 0) {
        Write-Step ("Завершаю фоновые процессы " + $Browser.ShortName + "...")
        foreach ($p in $left) {
            try { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } catch {}
        }
        Start-Sleep -Milliseconds 600
        if (-not (Get-Process -Name $pname -ErrorAction SilentlyContinue)) { return $true }
    }

    Write-Warn ($Browser.Name + ' всё ещё открыт (возможно, ждёт подтверждения вкладки).')
    Write-Host '      Закрой окно вручную и нажми Enter (S — пропустить, K — закрыть принудительно): ' -NoNewline -ForegroundColor Gray
    $ans = Read-Host
    if ($ans -match '^[sS]$') { return $false }
    if ($ans -match '^[kK]$') {
        Get-Process -Name $pname -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
        Start-Sleep -Milliseconds 600
        return (-not (Get-Process -Name $pname -ErrorAction SilentlyContinue))
    }

    $deadline2 = (Get-Date).AddSeconds(5)
    while ((Get-Process -Name $pname -ErrorAction SilentlyContinue) -and (Get-Date) -lt $deadline2) {
        Start-Sleep -Milliseconds 250
    }
    return (-not (Get-Process -Name $pname -ErrorAction SilentlyContinue))
}

function Patch-BrowserJsonFiles($Browser) {
    $localStateFile = $Browser.LocalStatePath
    $userDataRoot   = $Browser.UserData
    $flags          = [string[]]$Browser.Flags
    $patchMemSaver  = [bool]$Browser.PatchMemorySaver
    $patchNtpFooter = [bool]$Browser.PatchNtpFooter

    if ($PSVersionTable.PSVersion.Major -ge 7) {
        $utf8 = New-Object System.Text.UTF8Encoding($false)
        function Ensure-Ht($ht, [string]$k) {
            if (-not $ht.ContainsKey($k) -or -not ($ht[$k] -is [hashtable])) { $ht[$k] = @{} }
            return $ht[$k]
        }

        $ls = [System.IO.File]::ReadAllText($localStateFile, $utf8) | ConvertFrom-Json -AsHashtable
        (Ensure-Ht $ls 'hardware_acceleration_mode')['enabled'] = $true
        (Ensure-Ht $ls 'background_mode')['enabled'] = $false

        if ($patchMemSaver) {
            $he = Ensure-Ht (Ensure-Ht $ls 'performance_tuning') 'high_efficiency_mode'
            $he['state'] = 2
            $he['aggressiveness'] = 2
        }

        $br = Ensure-Ht $ls 'browser'
        $prefixes = $flags | ForEach-Object { ($_.Split('@')[0]) + '@' }
        $kept = @()
        if ($br.ContainsKey('enabled_labs_experiments') -and $null -ne $br['enabled_labs_experiments']) {
            foreach ($item in $br['enabled_labs_experiments']) {
                $s = [string]$item
                $isManaged = $false
                foreach ($pr in $prefixes) { if ($s.StartsWith($pr)) { $isManaged = $true; break } }
                if (-not $isManaged -and $s.Length -gt 0) { $kept += $s }
            }
        }
        $br['enabled_labs_experiments'] = @($kept + $flags)

        $profileName = 'Default'
        if ($ls.ContainsKey('profile') -and ($ls['profile'] -is [hashtable]) -and $ls['profile']['last_used']) {
            $cand = [string]$ls['profile']['last_used']
            if (Test-Path (Join-Path $userDataRoot "$cand\Preferences")) { $profileName = $cand }
        }
        [System.IO.File]::WriteAllText($localStateFile, ($ls | ConvertTo-Json -Depth 100 -Compress), $utf8)

        $prefsFile = Join-Path $userDataRoot "$profileName\Preferences"
        if (Test-Path $prefsFile) {
            $pfBak = "$prefsFile.smoothflow.bak"
            if (-not (Test-Path $pfBak)) { Copy-Item $prefsFile $pfBak -Force }
            $pf = [System.IO.File]::ReadAllText($prefsFile, $utf8) | ConvertFrom-Json -AsHashtable
            if ($patchNtpFooter) {
                (Ensure-Ht $pf 'NewTabPage')['FooterVisible'] = $false
            }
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

    if (-not ('CsfBrowserPatcherV23' -as [type])) {
        $csharp = @'
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;
using System.Web.Script.Serialization;

public static class CsfBrowserPatcherV23 {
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
    public static string PatchLocalState(string path, string[] desiredFlags, bool patchMemorySaver) {
        var utf8 = new UTF8Encoding(false);
        var ser = Ser();
        var root = (Dictionary<string, object>)ser.DeserializeObject(File.ReadAllText(path, utf8));
        Ensure(root, "hardware_acceleration_mode")["enabled"] = true;
        Ensure(root, "background_mode")["enabled"] = false;
        if (patchMemorySaver) {
            var he = Ensure(Ensure(root, "performance_tuning"), "high_efficiency_mode");
            he["state"] = 2;
            he["aggressiveness"] = 2;
        }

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
    public static void PatchPreferences(string path, bool patchNtpFooter) {
        var utf8 = new UTF8Encoding(false);
        var ser = Ser();
        var root = (Dictionary<string, object>)ser.DeserializeObject(File.ReadAllText(path, utf8));
        if (patchNtpFooter) {
            Ensure(root, "NewTabPage")["FooterVisible"] = false;
        }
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

    $profileName = [CsfBrowserPatcherV23]::PatchLocalState($localStateFile, $flags, $patchMemSaver)
    if (-not (Test-Path (Join-Path $userDataRoot "$profileName\Preferences"))) {
        $profileName = 'Default'
    }
    $prefsFile = Join-Path $userDataRoot "$profileName\Preferences"
    if (Test-Path $prefsFile) {
        $pfBak = "$prefsFile.smoothflow.bak"
        if (-not (Test-Path $pfBak)) { Copy-Item $prefsFile $pfBak -Force }
        [CsfBrowserPatcherV23]::PatchPreferences($prefsFile, $patchNtpFooter)
    }
    return $profileName
}

# --- Header Banner ---
try { Clear-Host } catch {}
Write-Host ''
Write-BoxTop
Write-BoxLine -Accent '✦  ' -AccentColor Cyan -Text 'SMOOTH FLOW  ·  УСТАНОВЩИК v2.3' -Color White
Write-BoxLine -Text '   Chrome · Microsoft Edge · Яндекс Браузер' -Color Gray
Write-BoxMid
Write-BoxLine -Text '   github.com/C0RSAP/chrome-smooth-flow' -Color DarkGray
Write-BoxBot
Write-Host ''

# --- Browser Selection Menu ---
$catalog = Get-BrowserCatalog
$installedBrowsers = @($catalog | Where-Object { $_.Installed })

Write-Host '  Найденные браузеры на этом ПК:' -ForegroundColor White
Write-Host ''

foreach ($b in $catalog) {
    $badge  = if ($b.Installed) { '● Найден   ' } else { '○ Не найден' }
    $bColor = if ($b.Installed) { 'Green' } else { 'DarkGray' }
    $nColor = if ($b.Installed) { 'White' } else { 'DarkGray' }

    Write-Host ("    [" + $b.Key + "] ") -NoNewline -ForegroundColor Cyan
    Write-Host ($b.Name.PadRight(17)) -NoNewline -ForegroundColor $nColor
    Write-Host ($badge + '  ') -NoNewline -ForegroundColor $bColor
    Write-Host $b.Tagline -ForegroundColor DarkGray
}

Write-Host ''
if ($installedBrowsers.Count -gt 1) {
    Write-Host '    [A] ' -NoNewline -ForegroundColor Cyan
    Write-Host ("Настроить все найденные (" + $installedBrowsers.Count + " шт.)") -ForegroundColor White
}
Write-Host '    [0] ' -NoNewline -ForegroundColor DarkGray
Write-Host 'Выход' -ForegroundColor DarkGray
Write-Host ''

$defaultHint = if ($installedBrowsers.Count -eq 1) {
    "Enter = $($installedBrowsers[0].Name)"
} elseif ($installedBrowsers.Count -gt 1) {
    'например 1, 2, 1,2 или A'
} else {
    '1, 2 или 3 — всё равно скачать файлы'
}

$selectedBrowsers = @()
while ($selectedBrowsers.Count -eq 0) {
    Write-Host "  Выбери браузер ($defaultHint): " -NoNewline -ForegroundColor White
    $choice = (Read-Host).Trim()

    if ($choice -match '^(0|q|quit|exit)$') {
        Write-Host ''
        Write-Info 'Установка отменена.'
        Write-Host ''
        return
    }

    if ([string]::IsNullOrWhiteSpace($choice)) {
        if ($installedBrowsers.Count -eq 1) {
            $selectedBrowsers = @($installedBrowsers[0])
            break
        } elseif ($installedBrowsers.Count -gt 1) {
            $selectedBrowsers = @($installedBrowsers)
            break
        }
    }

    if ($choice -match '^(a|all|все|всё|\*)$') {
        if ($installedBrowsers.Count -gt 0) {
            $selectedBrowsers = @($installedBrowsers)
        } else {
            $selectedBrowsers = @($catalog[0])
        }
        break
    }

    $tokens = $choice -split '[,\s;]+' | Where-Object { $_ -ne '' }
    $picked = @()
    foreach ($t in $tokens) {
        $match = $catalog | Where-Object { $_.Key -eq $t -or $_.Id -ieq $t } | Select-Object -First 1
        if ($match -and -not ($picked | Where-Object { $_.Id -eq $match.Id })) {
            $picked += $match
        }
    }

    if ($picked.Count -gt 0) {
        $selectedBrowsers = $picked
    } else {
        Write-Warn 'Не понял выбор. Введи 1, 2, 3, несколько через запятую (например 1,2) или A.'
    }
}

$chosenNames = ($selectedBrowsers | ForEach-Object { $_.Name }) -join ', '
Write-Host ''
Write-Ok "Выбрано: $chosenNames"

# --- Step 1: Download & Extract ---
Write-Section 1 4 'Скачивание файлов Smooth Flow'

$tmpRoot    = Join-Path $env:TEMP ('csf_' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
$zipPath    = Join-Path $tmpRoot 'repo.zip'
$extractDir = Join-Path $tmpRoot 'extracted'

try {
    New-Item -ItemType Directory -Force -Path $tmpRoot | Out-Null
    Write-Step 'Загружаю свежую версию с GitHub...'
    Invoke-WebRequest -Uri $RepoZipUrl -OutFile $zipPath -UseBasicParsing

    Write-Step 'Распаковываю расширение и тему Space Gray...'
    Expand-Archive -Path $zipPath -DestinationPath $extractDir -Force
    $repoFolder = Get-ChildItem -Path $extractDir -Directory | Select-Object -First 1
    if (-not $repoFolder) { throw 'Не удалось найти папку внутри архива.' }

    $srcExt   = Join-Path $repoFolder.FullName 'extension'
    $srcTheme = Join-Path $repoFolder.FullName 'theme'

    New-Item -ItemType Directory -Force -Path $InstallRoot | Out-Null
    if (Test-Path $ExtDir)   { Remove-Item $ExtDir -Recurse -Force }
    if (Test-Path $ThemeDir) { Remove-Item $ThemeDir -Recurse -Force }

    Copy-Item -Path $srcExt   -Destination $ExtDir   -Recurse -Force
    Copy-Item -Path $srcTheme -Destination $ThemeDir -Recurse -Force
    Write-Ok "Файлы готовы: $InstallRoot"
} finally {
    if (Test-Path $tmpRoot) { Remove-Item $tmpRoot -Recurse -Force -ErrorAction SilentlyContinue }
}

# --- Step 2: Install Manrope Font ---
Write-Section 2 4 'Установка шрифта Manrope'

$fontSrc = Join-Path $ExtDir 'fonts\Manrope.ttf'
if (Test-Path $fontSrc) {
    try {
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
        Write-Ok 'Шрифт Manrope зарегистрирован в Windows'
    } catch {
        Write-Warn "Не удалось зарегистрировать системный шрифт (на новой вкладке шрифт встроен): $($_.Exception.Message)"
    }
}

# --- Step 3: Patch Selected Browsers ---
Write-Section 3 4 'Оптимизация выбранных браузеров'

$configuredIds = @()
foreach ($b in $selectedBrowsers) {
    if (Test-Path $b.LocalStatePath) {
        $closed = Close-BrowserGracefully $b
        if ($closed) {
            try {
                Write-Step ("Применяю GPU-флаги плавности и шрифт для " + $b.Name + "...")
                $lsBak = $b.LocalStatePath + '.smoothflow.bak'
                if (-not (Test-Path $lsBak)) { Copy-Item $b.LocalStatePath $lsBak -Force }
                $profileName = Patch-BrowserJsonFiles $b
                $configuredIds += $b.Id
                Write-Ok ($b.Name + " настроен (профиль: $profileName, бэкапы сохранены)")
            } catch {
                Write-Warn ("Не удалось пропатчить " + $b.Name + ": " + $_.Exception.Message)
            }
        } else {
            Write-Warn ("Настройка конфига " + $b.Name + ' пропущена (браузер остался открыт).')
        }
    } else {
        Write-Warn ("Профиль " + $b.Name + ' не найден — файлы всё равно готовы в папке установки.')
    }
}

# --- Step 4: Launch Browsers & Final Card ---
Write-Section 4 4 'Запуск и финальный шаг'

try { Set-Clipboard -Value $ExtDir } catch {}

foreach ($b in $selectedBrowsers) {
    if ($b.ExePath) {
        Write-Step ("Открываю " + $b.Name + ' -> ' + $b.ExtUrl)
        if ($configuredIds -contains $b.Id) {
            Start-Process $b.ExePath -ArgumentList '--restore-last-session', $b.ExtUrl
        } else {
            Start-Process $b.ExePath -ArgumentList $b.ExtUrl
        }
    }
}

try {
    Start-Process explorer.exe -ArgumentList $InstallRoot
} catch {}

$hasThemeBrowser = (@($selectedBrowsers | Where-Object { $_.SupportsTheme }).Count -gt 0)
$hasYandex       = (@($selectedBrowsers | Where-Object { $_.Id -eq 'yandex' }).Count -gt 0)

Write-Host ''
Write-BoxTop
Write-BoxLine -Accent '✓  ' -AccentColor Green -Text 'ПОЧТИ ГОТОВО — остался 1 быстрый шаг (5 сек)' -Color Green
Write-BoxMid
Write-BoxLine -Text '1. Включи "Режим разработчика" на странице расширений.' -Color White
Write-BoxLine -Text '2. Перетащи папку "extension" из проводника в окно браузера' -Color White
Write-BoxLine -Text '   (или "Загрузить распакованное" -> Ctrl+V).' -Color Gray
if ($hasThemeBrowser) {
    Write-BoxLine -Text '3. Для Chrome / Edge: перетащи папку "theme" (Space Gray).' -Color White
}
if ($hasYandex) {
    Write-BoxMid
    Write-BoxLine -Accent 'i  ' -AccentColor Cyan -Text 'Яндекс Браузер: стеклянная вкладка подменит Табло' -Color Gray
    Write-BoxLine -Text '   автоматически (выключается в меню расширения).' -Color Gray
    Write-BoxLine -Text '   Тёмная тема Яндекса включается в его настройках.' -Color DarkGray
}
Write-BoxMid
Write-BoxLine -Text ('Папка: ' + $InstallRoot) -Color DarkGray
Write-BoxLine -Text 'Путь к extension уже скопирован в буфер обмена (Ctrl+V).' -Color DarkGray
Write-BoxBot
Write-Host ''
