# Put Friday Inventory online from Windows, with nothing to fill in by hand:
#   - a new private GitHub repo with this code
#   - a free Neon Postgres database (through Vercel), with the tables and demo logins loaded
#   - two Vercel projects, backend and frontend, connected to the repo, with every env var set
# Needs the GitHub CLI and the Vercel CLI, both logged in: gh auth login, vercel login.
# Run it from the project folder after start.ps1 -NoRun (install.ps1 does both).
# Continue, not Stop: Windows PowerShell 5.1 turns a program's stderr into an error under Stop. Exit codes are checked instead.
$ErrorActionPreference = "Continue"
Set-Location $PSScriptRoot

function Say($t) { Write-Host "`n==> $t" }
function Check($what) { if ($LASTEXITCODE -ne 0) { Write-Host "Failed: $what"; exit 1 } }

$Py = "backend\.venv\Scripts\python.exe"
if (-not (Test-Path $Py)) { Write-Host "Run start.ps1 -NoRun first."; exit 1 }
$Py = (Resolve-Path $Py).Path
gh auth status *> $null; if ($LASTEXITCODE -ne 0) { Write-Host "Log in to GitHub first: gh auth login"; exit 1 }
vercel whoami *> $null; if ($LASTEXITCODE -ne 0) { Write-Host "Log in to Vercel first: vercel login"; exit 1 }

function Secret { & $Py -c "import secrets; print(secrets.token_urlsafe(48))" }
function Linked($dir) { Get-Content "$dir\.vercel\project.json" -Raw | ConvertFrom-Json }
function TeamQuery($org) { if ($org -like "team_*") { "?teamId=$org" } else { "" } }

$Name = Read-Host "Name for the new GitHub repo and Vercel projects [friday-inventory]"
if (-not $Name) { $Name = "friday-inventory" }

Say "GitHub: creating the private repo $Name and pushing the code"
$Remote = "origin"
$url = git remote get-url origin 2>$null
if ($LASTEXITCODE -eq 0) {
  if ($url -like "*friday-inventory-presentation*") { git remote rename origin template }  # keep the template as a second remote
  else { $Remote = "github" }
}
gh repo create $Name --private --source . --remote $Remote --push; Check "gh repo create"
$Repo = "https://github.com/" + (gh repo view $Name --json nameWithOwner -q .nameWithOwner)

# Create a Vercel project for one folder, link the folder, set its framework and root, connect GitHub.
function Project($dir, $fw) {
  $proj = "$Name-$dir"
  Say "Vercel: project $proj"
  vercel project create $proj *> $null
  vercel link --yes --project $proj --cwd $dir *> $null; Check "vercel link $proj"
  $l = Linked $dir
  "{`"framework`":`"$fw`",`"rootDirectory`":`"$dir`"}" | vercel api "/v9/projects/$($l.projectId)$(TeamQuery $l.orgId)" -X PATCH --input - --silent
  vercel git connect $Repo --yes --cwd $dir *> $null
  if ($LASTEXITCODE -ne 0) { Write-Host "    Note: Vercel couldn't reach the repo, so pushes won't deploy by themselves. Give Vercel's GitHub app access to $Name to fix that." }
}
function EnvSet($dir, $key, $value) { vercel env add $key production --value $value --force --yes --cwd $dir *> $null; Check "vercel env add $key" }
# Deploy one project from the project folder (its root directory picks the app) and return its address.
function Deploy($dir) {
  $l = Linked $dir
  $env:VERCEL_ORG_ID = $l.orgId; $env:VERCEL_PROJECT_ID = $l.projectId
  vercel deploy --prod --yes | Out-Null; Check "vercel deploy $dir"
  Remove-Item Env:VERCEL_ORG_ID, Env:VERCEL_PROJECT_ID
  $p = vercel api "/v9/projects/$($l.projectId)$(TeamQuery $l.orgId)" | Out-String | ConvertFrom-Json
  $p.targets.production.alias | Sort-Object Length | Select-Object -First 1
}

Project backend django
Project frontend nextjs

Say "Database: a free Neon Postgres, connected to the backend project"
vercel integration accept-terms neon --yes *> $null
vercel integration add neon --name "$Name-db" --no-env-pull --cwd backend; Check "vercel integration add neon"
vercel env pull .env.neon --environment development --yes --cwd backend *> $null
$vars = @{}
if (Test-Path backend\.env.neon) {
  Get-Content backend\.env.neon | ForEach-Object { if ($_ -match '^([A-Z_]+)="?(.*?)"?$') { $vars[$Matches[1]] = $Matches[2] } }
  Remove-Item backend\.env.neon
}
$Db = if ($vars["DATABASE_URL_UNPOOLED"]) { $vars["DATABASE_URL_UNPOOLED"] } else { $vars["DATABASE_URL"] }
if (-not $Db) { Write-Host "Couldn't read the new database's address. Check the Storage tab of $Name-backend on vercel.com."; exit 1 }

Say "Database: creating the tables and the demo logins"
$env:DATABASE_URL = $Db
Push-Location backend
& $Py manage.py migrate --noinput; Check "migrate"
& $Py manage.py createcachetable; Check "createcachetable"
& $Py manage.py seed_demo; Check "seed_demo"
Pop-Location
Remove-Item Env:DATABASE_URL

Say "Vercel: setting the backend's environment variables"
$Jwt = Secret
EnvSet backend DJANGO_SECRET_KEY (Secret)
EnvSet backend JWT_SIGNING_KEY $Jwt
EnvSet backend DJANGO_DEBUG false
EnvSet backend DJANGO_ALLOWED_HOSTS .vercel.app
EnvSet backend CRON_SECRET (Secret)

Say "Vercel: deploying the backend (a minute or two)"
$Api = Deploy backend

Say "Vercel: deploying the frontend"
EnvSet frontend API_URL "https://$Api/api"
EnvSet frontend JWT_SIGNING_KEY $Jwt
$Web = Deploy frontend

Say "Vercel: telling the backend where the frontend lives, and deploying it again"
EnvSet backend FRONTEND_URL "https://$Web"
EnvSet backend CORS_ALLOWED_ORIGINS "https://$Web"
Deploy backend | Out-Null

Write-Host @"

Online:
  Website   https://$Web
  API       https://$Api/api
  Code      $Repo
Log in as owner@friday.app / owner123 (all demo logins are in README.md).
From now on, every push to main on GitHub deploys both projects.
"@
