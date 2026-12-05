# Friday Inventory: install and run on Windows.
#   Double-click start.bat, or in PowerShell: .\start.ps1
#   .\start.ps1 -NoRun   install only
# Safe to run again: it only installs what is missing and keeps your .env files and data.
param([switch]$NoRun)
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

function Need($cmd, $hint) {
  if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) { Write-Host "Missing $cmd. $hint"; Read-Host "Press Enter to close"; exit 1 }
}
function Run { & $args[0] $args[1..($args.Count - 1)]; if ($LASTEXITCODE -ne 0) { throw "Failed: $args" } }

# 'py' is the Python launcher from python.org; fall back to 'python'.
$SysPy = if (Get-Command py -ErrorAction SilentlyContinue) { "py" } else { "python" }
Need $SysPy "Install Python 3.12+ from https://www.python.org/downloads/ (tick 'Add python.exe to PATH')."
Need node "Install Node.js 20+ from https://nodejs.org/"
& $SysPy -c "import sys; sys.exit(sys.version_info < (3, 12))"
if ($LASTEXITCODE -ne 0) { Write-Host "Python 3.12 or newer is needed."; exit 1 }
node -e "process.exit(process.versions.node.split('.')[0] < 20 ? 1 : 0)"
if ($LASTEXITCODE -ne 0) { Write-Host "Node.js 20 or newer is needed."; exit 1 }

Write-Host "==> Backend: Python packages"
if (-not (Test-Path backend\.venv)) { Run $SysPy -m venv backend\.venv }
$Py = (Resolve-Path backend\.venv\Scripts\python.exe).Path
Run $Py -m pip install -q --upgrade pip
Run $Py -m pip install -q -r backend\requirements.txt

# Both apps must share one JWT key; reuse the backend's if it already has one.
$Key = $null
if (Test-Path backend\.env) {
  $line = Select-String -Path backend\.env -Pattern '^JWT_SIGNING_KEY=(.+)$' | Select-Object -First 1
  if ($line) { $Key = $line.Matches[0].Groups[1].Value }
}
if (-not $Key) { $Key = & $Py -c "import secrets; print(secrets.token_urlsafe(48))" }
if (-not (Test-Path backend\.env)) {
  Write-Host "==> Creating backend\.env (SQLite, debug on)"
  $Secret = & $Py -c "import secrets; print(secrets.token_urlsafe(50))"
  (Get-Content backend\.env.example) -replace '^DJANGO_SECRET_KEY=.*', "DJANGO_SECRET_KEY=$Secret" `
    -replace '^JWT_SIGNING_KEY=.*', "JWT_SIGNING_KEY=$Key" | Set-Content backend\.env -Encoding ascii
}
if (-not (Test-Path frontend\.env.local)) {
  Write-Host "==> Creating frontend\.env.local"
  (Get-Content frontend\.env.example) -replace '^JWT_SIGNING_KEY=.*', "JWT_SIGNING_KEY=$Key" | Set-Content frontend\.env.local -Encoding ascii
}

Write-Host "==> Backend: database and demo data"
Push-Location backend
Run $Py manage.py migrate --noinput
Run $Py manage.py seed_demo
Pop-Location

Write-Host "==> Frontend: npm packages"
Push-Location frontend
Run npm.cmd install --no-audit --no-fund
Pop-Location

if ($NoRun) { Write-Host "==> Installed. Start it with start.bat"; exit 0 }

Write-Host "==> Starting the API on http://localhost:8000"
$Api = Start-Process -FilePath $Py -ArgumentList "manage.py", "runserver", "8000" -WorkingDirectory backend -PassThru -NoNewWindow

# Open the browser once the site answers.
$Opener = Start-Job {
  for ($i = 0; $i -lt 120; $i++) {
    try { Invoke-WebRequest http://localhost:3000 -UseBasicParsing -TimeoutSec 2 | Out-Null; break } catch { Start-Sleep 1 }
  }
  Start-Process http://localhost:3000
}

Write-Host "==> Starting the website on http://localhost:3000 (Ctrl+C stops both)"
Write-Host "    Log in as owner@friday.app / owner123 (more demo logins are in README.md)"
try {
  Push-Location frontend
  npm.cmd run dev
} finally {
  Pop-Location
  Stop-Job $Opener -ErrorAction SilentlyContinue
  # runserver starts a child process for auto-reload; /T stops it too.
  taskkill /PID $Api.Id /T /F 2>$null | Out-Null
}
