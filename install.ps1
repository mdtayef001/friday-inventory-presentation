# Friday Inventory: one command for Windows (PowerShell).
#   irm https://raw.githubusercontent.com/mdtayef001/friday-inventory-presentation/main/install.ps1 | iex
# Installs Git, Node.js and Python if they are missing, downloads the project into .\friday-inventory,
# installs everything, offers to put it online (when gh and vercel are logged in), then runs it.
& {
  # Continue, not Stop: Windows PowerShell 5.1 turns a program's stderr into an error under Stop. Exit codes are checked instead.
  $ErrorActionPreference = "Continue"
  $RepoUrl = if ($env:FRIDAY_REPO) { $env:FRIDAY_REPO } else { "https://github.com/mdtayef001/friday-inventory-presentation.git" }
  $Dir = if ($env:FRIDAY_DIR) { $env:FRIDAY_DIR } else { "friday-inventory" }

  function Say($t) { Write-Host "`n==> $t" }
  function Has($c) { [bool](Get-Command $c -ErrorAction SilentlyContinue) }
  function RefreshPath { $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User") }
  function WingetInstall($id, $what, $cmd) {
    if (-not (Has winget)) { throw "Please install $what yourself (winget is missing), then run this again." }
    Say "Installing $what"
    winget install --id $id -e --silent --accept-package-agreements --accept-source-agreements
    RefreshPath
    if (-not (Has $cmd)) {
      throw "$what was installed but isn't on PATH yet. Close this window, open a new PowerShell and run the command again."
    }
  }
  function NodeOk {
    if (-not (Has node)) { return $false }
    node -e "process.exit(process.versions.node.split('.')[0] < 20 ? 1 : 0)"
    return $LASTEXITCODE -eq 0
  }
  function PyOk {
    if (-not (Has py)) { return $false }
    py -3 -c "import sys; sys.exit(sys.version_info < (3, 12))"
    return $LASTEXITCODE -eq 0
  }

  if (-not (Has git)) { WingetInstall "Git.Git" "Git" git }
  if (-not (NodeOk)) { WingetInstall "OpenJS.NodeJS.LTS" "Node.js (LTS)" node }
  if (-not (PyOk)) { WingetInstall "Python.Python.3.12" "Python 3.12" py }

  if (Test-Path "$Dir\.git") {
    Say "Updating $Dir"
    git -C $Dir pull --ff-only
  } else {
    Say "Downloading the project into $Dir"
    git clone $RepoUrl $Dir
    if ($LASTEXITCODE -ne 0) { throw "git clone failed." }
  }
  Set-Location $Dir

  # Run the project's scripts in a child PowerShell so the execution policy can't block them.
  function RunScript($file, [string[]]$rest) { powershell -NoProfile -ExecutionPolicy Bypass -File $file @rest }

  RunScript .\start.ps1 @("-NoRun")
  if ($LASTEXITCODE -ne 0) { throw "Install failed, see above." }

  $online = (Has gh) -and (Has vercel)
  if ($online) { gh auth status *> $null; $online = $LASTEXITCODE -eq 0 }
  if ($online) { vercel whoami *> $null; $online = $LASTEXITCODE -eq 0 }
  if ($online) {
    $a = Read-Host "`nGitHub and Vercel are logged in. Put the app online too (new GitHub repo, Vercel, free database)? [y/N]"
    if ($a -match '^[yY]') { RunScript .\deploy.ps1 @() }
  } else {
    Write-Host "`nTo also put it online later: install and log in to GitHub CLI (gh auth login) and"
    Write-Host "Vercel CLI (npm i -g vercel; vercel login), then run deploy.ps1 in $Dir."
  }

  RunScript .\start.ps1 @()
}
