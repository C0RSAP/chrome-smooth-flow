$ErrorActionPreference = 'Stop'

try {
    [Console]::InputEncoding = [System.Text.Encoding]::UTF8
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $OutputEncoding = [System.Text.Encoding]::UTF8
} catch {}

$InstallRoot = Join-Path $env:LOCALAPPDATA 'ChromeSmoothFlow'
$BoxWidth    = 62

function Write-BoxTop { Write-Host ("  ╭" + ("─" * $BoxWidth) + "╮") -ForegroundColor DarkGray }
function Write-BoxMid { Write-Host ("  ├" + ("─" * $BoxWidth) + "┤") -ForegroundColor DarkGray }
function Write-BoxBot { Write-Host ("  ╰" + ("─" * $BoxWidth) + "╯") -ForegroundColor DarkGray }
function Write-BoxLine([string]$Text = '', [ConsoleColor]$Color = [ConsoleColor]::Gray, [string]$Accent = '', [ConsoleColor]$AccentColor = [ConsoleColor]::Cyan) {
    $inner = $BoxWidth - 2
    $fullLen = $Accent.Length + $Text.Length
    $pad = if ($fullLen -lt $inner) { ' ' * ($inner - $fullLen) } else { '' }
    Write-Host '  │ ' -NoNewline -ForegroundColor DarkGray
    if ($Accent.Length -gt 0) { Write-Host $Accent -NoNewline -ForegroundColor $AccentColor }
    Write-Host ($Text + $pad) -NoNewline -ForegroundColor $Color
    Write-Host ' │' -ForegroundColor DarkGray
}
function Write-Step([string]$Text) { Write-Host '    → ' -NoNewline -ForegroundColor Cyan; Write-Host $Text -ForegroundColor Gray }
function Write-Ok([string]$Text)   { Write-Host '    ✓ ' -NoNewline -ForegroundColor Green; Write-Host $Text -ForegroundColor White }
function Write-Warn([string]$Text) { Write-Host '    ! ' -NoNewline -ForegroundColor Yellow; Write-Host $Text -ForegroundColor Yellow }
function Write-Info([string]$Text) { Write-Host '    • ' -NoNewline -ForegroundColor DarkGray; Write-Host $Text -ForegroundColor DarkGray }

function Find-FirstPath([string[]]$Paths) {
    foreach ($p in $Paths) {
        if ($p -and (Test-Path $p -ErrorAction SilentlyContinue)) { return $p }
    }
    return $null
}

$browsers = @(
    [ordered]@{
        Key         = '1'
        Id          = 'chrome'
        Name        = 'Google Chrome'
        ProcessName = 'chrome'
        ExtUrl      = 'chrome://extensions'
        UserData    = (Join-Path $env:LOCALAPPDATA 'Google\Chrome\User Data')
        Exe         = (Find-FirstPath @(
            (Join-Path $env:ProgramFiles 'Google\Chrome\Application\chrome.exe'),
            (Join-Path ${env:ProgramFiles(x86)} 'Google\Chrome\Application\chrome.exe'),
            (Join-Path $env:LOCALAPPDATA 'Google\Chrome\Application\chrome.exe')
        ))
    },
    [ordered]@{
        Key         = '2'
        Id          = 'edge'
        Name        = 'Microsoft Edge'
        ProcessName = 'msedge'
        ExtUrl      = 'edge://extensions'
        UserData    = (Join-Path $env:LOCALAPPDATA 'Microsoft\Edge\User Data')
        Exe         = (Find-FirstPath @(
            (Join-Path ${env:ProgramFiles(x86)} 'Microsoft\Edge\Application\msedge.exe'),
            (Join-Path $env:ProgramFiles 'Microsoft\Edge\Application\msedge.exe'),
            (Join-Path $env:LOCALAPPDATA 'Microsoft\Edge\Application\msedge.exe')
        ))
    },
    [ordered]@{
        Key         = '3'
        Id          = 'yandex'
        Name        = 'Яндекс Браузер'
        ProcessName = 'browser'
        ExtUrl      = 'browser://extensions'
        UserData    = (Join-Path $env:LOCALAPPDATA 'Yandex\YandexBrowser\User Data')
        Exe         = (Find-FirstPath @(
            (Join-Path $env:LOCALAPPDATA 'Yandex\YandexBrowser\Application\browser.exe'),
            (Join-Path ${env:ProgramFiles(x86)} 'Yandex\YandexBrowser\Application\browser.exe'),
            (Join-Path $env:ProgramFiles 'Yandex\YandexBrowser\Application\browser.exe')
        ))
    }
)

foreach ($b in $browsers) {
    $lsBak = Join-Path $b.UserData 'Local State.smoothflow.bak'
    $prefBaks = if (Test-Path $b.UserData -ErrorAction SilentlyContinue) {
        @(Get-ChildItem -Path $b.UserData -Filter 'Preferences.smoothflow.bak' -Recurse -Depth 2 -ErrorAction SilentlyContinue)
    } else { @() }
    $b.HasBackup = [bool]((Test-Path $lsBak -ErrorAction SilentlyContinue) -or ($prefBaks.Count -gt 0))
}

try { Clear-Host } catch {}
Write-Host ''
Write-BoxTop
Write-BoxLine -Accent '↺  ' -AccentColor Yellow -Text 'SMOOTH FLOW  ·  УДАЛЕНИЕ И ОТКАТ (v2.3)' -Color White
Write-BoxLine -Text '   Восстановление оригинальных настроек браузеров' -Color Gray
Write-BoxBot
Write-Host ''

foreach ($b in $browsers) {
    $badge  = if ($b.HasBackup) { '● Есть бэкап' } else { '○ Без бэкапа' }
    $bColor = if ($b.HasBackup) { 'Yellow' } else { 'DarkGray' }
    Write-Host ("    [" + $b.Key + "] ") -NoNewline -ForegroundColor Cyan
    Write-Host ($b.Name.PadRight(18)) -NoNewline -ForegroundColor White
    Write-Host $badge -ForegroundColor $bColor
}
Write-Host ''
Write-Host '    [A] ' -NoNewline -ForegroundColor Cyan
Write-Host 'Откатить все браузеры и удалить файлы Smooth Flow' -ForegroundColor White
Write-Host '    [0] ' -NoNewline -ForegroundColor DarkGray
Write-Host 'Выход' -ForegroundColor DarkGray
Write-Host ''

Write-Host '  Что откатить (Enter или A = всё, либо 1/2/3): ' -NoNewline -ForegroundColor White
$choice = (Read-Host).Trim()
if ($choice -match '^(0|q|quit|exit)$') {
    Write-Host ''
    Write-Info 'Откат отменён.'
    Write-Host ''
    return
}

$targets = @()
$removeInstallFolder = $false
if ([string]::IsNullOrWhiteSpace($choice) -or $choice -match '^(a|all|все|всё|\*)$') {
    $targets = @($browsers | Where-Object { $_.HasBackup })
    $removeInstallFolder = $true
} else {
    $tokens = $choice -split '[,\s;]+' | Where-Object { $_ -ne '' }
    foreach ($t in $tokens) {
        $m = $browsers | Where-Object { $_.Key -eq $t -or $_.Id -ieq $t } | Select-Object -First 1
        if ($m) { $targets += $m }
    }
    $remainingWithBackup = @($browsers | Where-Object { $_.HasBackup -and ($targets.Id -notcontains $_.Id) })
    if ($remainingWithBackup.Count -eq 0) { $removeInstallFolder = $true }
}

Write-Host ''
foreach ($b in $targets) {
    $procs = Get-Process -Name $b.ProcessName -ErrorAction SilentlyContinue
    if ($procs) {
        Write-Step ("Закрываю " + $b.Name + "...")
        foreach ($p in $procs) {
            if ($p.MainWindowHandle -ne 0) { try { $null = $p.CloseMainWindow() } catch {} }
        }
        $deadline = (Get-Date).AddSeconds(8)
        while ((Get-Process -Name $b.ProcessName -ErrorAction SilentlyContinue) -and (Get-Date) -lt $deadline) {
            Start-Sleep -Milliseconds 250
        }
        $left = Get-Process -Name $b.ProcessName -ErrorAction SilentlyContinue
        if ($left -and (@($left | Where-Object { $_.MainWindowHandle -ne 0 }).Count -eq 0)) {
            $left | Stop-Process -Force -ErrorAction SilentlyContinue
            Start-Sleep -Milliseconds 500
        } elseif ($left) {
            Write-Warn ("Закрой " + $b.Name + ' вручную и нажми Enter...')
            $null = Read-Host
        }
    }

    if (Test-Path $b.UserData) {
        $ls = Join-Path $b.UserData 'Local State'
        $lsBak = "$ls.smoothflow.bak"
        if (Test-Path $lsBak) {
            Copy-Item $lsBak $ls -Force
            Remove-Item $lsBak -Force
            Write-Ok ($b.Name + ': восстановлен Local State')
        }

        $prefBaks = Get-ChildItem -Path $b.UserData -Filter 'Preferences.smoothflow.bak' -Recurse -Depth 2 -ErrorAction SilentlyContinue
        foreach ($bak in $prefBaks) {
            $orig = Join-Path $bak.DirectoryName 'Preferences'
            Copy-Item $bak.FullName $orig -Force
            Remove-Item $bak.FullName -Force
            Write-Ok ($b.Name + ": восстановлен Preferences ($($bak.Directory.Name))")
        }
    }

    if ($b.Exe) {
        Start-Process $b.Exe -ArgumentList '--restore-last-session', $b.ExtUrl
    }
}

if ($removeInstallFolder) {
    if (Test-Path $InstallRoot) {
        Remove-Item $InstallRoot -Recurse -Force
        Write-Ok "Удалена папка $InstallRoot"
    } else {
        Write-Info 'Папка ChromeSmoothFlow уже удалена'
    }
}

Write-Host ''
Write-BoxTop
Write-BoxLine -Accent '✓  ' -AccentColor Green -Text 'Откат завершён! Если расширение осталось на странице' -Color Green
Write-BoxLine -Text '   расширений браузера — просто нажми «Удалить».' -Color Gray
Write-BoxBot
Write-Host ''
