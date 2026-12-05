#!/usr/bin/env bash
# Put Friday Inventory online from macOS or Linux, with nothing to fill in by hand:
#   - a new private GitHub repo with this code
#   - a free Neon Postgres database (through Vercel), with the tables and demo logins loaded
#   - two Vercel projects, backend and frontend, connected to the repo, with every env var set
# Needs the GitHub CLI and the Vercel CLI, both logged in: gh auth login, vercel login.
# Run it from the project folder after ./start.sh --no-run (install.sh does both).
set -euo pipefail
cd "$(dirname "$0")"

PY=backend/.venv/bin/python
[ -x "$PY" ] || { echo "Run ./start.sh --no-run first."; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "Log in to GitHub first: gh auth login"; exit 1; }
vercel whoami >/dev/null 2>&1 || { echo "Log in to Vercel first: vercel login"; exit 1; }

say() { printf '\n==> %s\n' "$*"; }
secret() { "$PY" -c 'import secrets; print(secrets.token_urlsafe(48))'; }
# Read a field from .vercel/project.json in a folder.
linked() { "$PY" -c 'import json,sys; print(json.load(open(sys.argv[1]+"/.vercel/project.json"))[sys.argv[2]])' "$1" "$2"; }

read -r -p "Name for the new GitHub repo and Vercel projects [friday-inventory]: " NAME
NAME="${NAME:-friday-inventory}"

say "GitHub: creating the private repo $NAME and pushing the code"
REMOTE=origin
if url=$(git remote get-url origin 2>/dev/null); then
  case "$url" in
    *friday-inventory-presentation*) git remote rename origin template ;;  # keep the template as a second remote
    *) REMOTE=github ;;
  esac
fi
gh repo create "$NAME" --private --source . --remote "$REMOTE" --push
REPO="https://github.com/$(gh repo view "$NAME" --json nameWithOwner -q .nameWithOwner)"

# Create a Vercel project for one folder, link the folder, set its framework and root, connect GitHub.
project() { # folder framework
  local dir="$1" fw="$2" name="$NAME-$1" org pid q
  say "Vercel: project $name"
  vercel project create "$name" >/dev/null 2>&1 || true
  vercel link --yes --project "$name" --cwd "$dir" >/dev/null
  org=$(linked "$dir" orgId); pid=$(linked "$dir" projectId)
  q=""; case "$org" in team_*) q="?teamId=$org" ;; esac
  printf '{"framework":"%s","rootDirectory":"%s"}' "$fw" "$dir" |
    vercel api "/v9/projects/$pid$q" -X PATCH --input - --silent
  vercel git connect "$REPO" --yes --cwd "$dir" >/dev/null 2>&1 ||
    echo "    Note: Vercel couldn't reach the repo, so pushes won't deploy by themselves. Give Vercel's GitHub app access to $NAME to fix that."
}
env_set() { vercel env add "$2" production --value "$3" --force --yes --cwd "$1" >/dev/null; }
# Deploy one project from the project folder (its root directory picks the app) and print its address.
deploy() { # folder
  local org pid q
  org=$(linked "$1" orgId); pid=$(linked "$1" projectId)
  q=""; case "$org" in team_*) q="?teamId=$org" ;; esac
  VERCEL_ORG_ID="$org" VERCEL_PROJECT_ID="$pid" vercel deploy --prod --yes >/dev/null
  vercel api "/v9/projects/$pid$q" | "$PY" -c 'import json,sys; print(min(json.load(sys.stdin)["targets"]["production"]["alias"], key=len))'
}

project backend django
project frontend nextjs

say "Database: a free Neon Postgres, connected to the backend project"
vercel integration accept-terms neon --yes >/dev/null 2>&1 || true
vercel integration add neon --name "$NAME-db" --no-env-pull --cwd backend
vercel env pull .env.neon --environment development --yes --cwd backend >/dev/null
DB=$(grep -s -E '^DATABASE_URL_UNPOOLED=' backend/.env.neon | cut -d= -f2- | tr -d '"' || true)
[ -n "$DB" ] || DB=$(grep -s -E '^DATABASE_URL=' backend/.env.neon | cut -d= -f2- | tr -d '"' || true)
rm -f backend/.env.neon
[ -n "$DB" ] || { echo "Couldn't read the new database's address. Check the Storage tab of $NAME-backend on vercel.com."; exit 1; }

say "Database: creating the tables and the demo logins"
(cd backend && export DATABASE_URL="$DB" &&
  .venv/bin/python manage.py migrate --noinput &&
  .venv/bin/python manage.py createcachetable &&
  .venv/bin/python manage.py seed_demo)

say "Vercel: setting the backend's environment variables"
JWT=$(secret)
env_set backend DJANGO_SECRET_KEY "$(secret)"
env_set backend JWT_SIGNING_KEY "$JWT"
env_set backend DJANGO_DEBUG false
env_set backend DJANGO_ALLOWED_HOSTS .vercel.app
env_set backend CRON_SECRET "$(secret)"

say "Vercel: deploying the backend (a minute or two)"
API=$(deploy backend)

say "Vercel: deploying the frontend"
env_set frontend API_URL "https://$API/api"
env_set frontend JWT_SIGNING_KEY "$JWT"
WEB=$(deploy frontend)

say "Vercel: telling the backend where the frontend lives, and deploying it again"
env_set backend FRONTEND_URL "https://$WEB"
env_set backend CORS_ALLOWED_ORIGINS "https://$WEB"
deploy backend >/dev/null

cat <<EOF

Online:
  Website   https://$WEB
  API       https://$API/api
  Code      $REPO
Log in as owner@friday.app / owner123 (all demo logins are in README.md).
From now on, every push to main on GitHub deploys both projects.
EOF
