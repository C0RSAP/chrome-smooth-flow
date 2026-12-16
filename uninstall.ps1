$ErrorActionPreference = 'Stop'

try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $OutputEncoding = [System.Text.Encoding]::UTF8
} catch {}

$InstallRoot = Join-Path $env:LOCALAPPDATA 'ChromeSmoothFlow'
$ChromeUserData = Join-Path $env:LOCALAPPDATA 'Google\Chrome\User Data'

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

Write-Host ''
Write-Host '  ============================================' -ForegroundColor DarkGray
Write-Host '    Chrome Smooth Flow — Удаление и откат' -ForegroundColor White
Write-Host '  ============================================' -ForegroundColor DarkGray
Write-Host ''

# 1. Gracefully close Chrome
$procs = Get-Process chrome -ErrorAction SilentlyContinue
if ($procs) {
    Write-Host '  [>] Аккуратно закрываю Chrome...' -ForegroundColor Cyan
    foreach ($p in $procs) {
        if ($p.MainWindowHandle -ne 0) {
            try { $null = $p.CloseMainWindow() } catch {}
        }
    }
    $deadline = (Get-Date).AddSeconds(10)
    while ((Get-Process chrome -ErrorAction SilentlyContinue) -and (Get-Date) -lt $deadline) {
        Start-Sleep -Milliseconds 300
    }
    if (Get-Process chrome -ErrorAction SilentlyContinue) {
        Write-Host '  [!] Закрой Chrome вручную и нажми Enter...' -ForegroundColor Yellow
        $null = Read-Host
    }
}

# 2. Restore Chrome config backups if present
if (Test-Path $ChromeUserData) {
    $ls = Join-Path $ChromeUserData 'Local State'
    $lsBak = "$ls.smoothflow.bak"
    if (Test-Path $lsBak) {
        Copy-Item $lsBak $ls -Force
        Remove-Item $lsBak -Force
        Write-Host '  [+] Восстановлен оригинальный Local State' -ForegroundColor Green
    }

    $prefBaks = Get-ChildItem -Path $ChromeUserData -Filter 'Preferences.smoothflow.bak' -Recurse -Depth 2 -ErrorAction SilentlyContinue
    foreach ($bak in $prefBaks) {
        $orig = Join-Path $bak.DirectoryName 'Preferences'
        Copy-Item $bak.FullName $orig -Force
        Remove-Item $bak.FullName -Force
        Write-Host "  [+] Восстановлен Preferences ($($bak.Directory.Name))" -ForegroundColor Green
    }
}

# 3. Remove installed extension/theme directory
if (Test-Path $InstallRoot) {
    Remove-Item $InstallRoot -Recurse -Force
    Write-Host "  [+] Удалена папка $InstallRoot" -ForegroundColor Green
} else {
    Write-Host '  [i] Папка ChromeSmoothFlow не найдена' -ForegroundColor DarkGray
}

# 4. Relaunch Chrome
$chromeExe = Find-ChromeExe
if ($chromeExe) {
    Start-Process $chromeExe -ArgumentList '--restore-last-session', 'chrome://extensions'
}

Write-Host ''
Write-Host '  Готово! Если расширение осталось в chrome://extensions — просто нажми "Удалить".' -ForegroundColor Green
Write-Host ''
