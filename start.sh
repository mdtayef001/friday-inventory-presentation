#!/usr/bin/env bash
# Friday Inventory: install and run on Linux or macOS.
#   ./start.sh            install, then run and open http://localhost:3000
#   ./start.sh --no-run   install only
# PYTHON=/path/to/python3.12 picks the Python used for backend/.venv (install.sh sets it).
# Safe to run again: it only installs what is missing and keeps your .env files and data.
set -euo pipefail
cd "$(dirname "$0")"

need() { command -v "$1" >/dev/null 2>&1 || { echo "Missing $1. $2"; exit 1; }; }
PYTHON="${PYTHON:-python3}"
[ -d backend/.venv ] || need "$PYTHON" "Install Python 3.12+ from https://www.python.org/downloads/"
need node "Install Node.js 20+ from https://nodejs.org/"
need npm "It comes with Node.js: https://nodejs.org/"
[ -d backend/.venv ] || "$PYTHON" -c 'import sys; sys.exit(sys.version_info < (3, 12))' || { echo "Python 3.12 or newer is needed."; exit 1; }
node -e 'process.exit(process.versions.node.split(".")[0] < 20 ? 1 : 0)' || { echo "Node.js 20 or newer is needed."; exit 1; }

echo "==> Backend: Python packages"
[ -d backend/.venv ] || "$PYTHON" -m venv backend/.venv
PY=backend/.venv/bin/python
"$PY" -m pip install -q --upgrade pip
"$PY" -m pip install -q -r backend/requirements.txt

# Both apps must share one JWT key; reuse the backend's if it already has one.
KEY=$(grep -s '^JWT_SIGNING_KEY=.' backend/.env | cut -d= -f2- || true)
[ -n "$KEY" ] || KEY=$("$PY" -c 'import secrets; print(secrets.token_urlsafe(48))')
if [ ! -f backend/.env ]; then
  echo "==> Creating backend/.env (SQLite, debug on)"
  sed -e "s|^DJANGO_SECRET_KEY=.*|DJANGO_SECRET_KEY=$("$PY" -c 'import secrets; print(secrets.token_urlsafe(50))')|" \
      -e "s|^JWT_SIGNING_KEY=.*|JWT_SIGNING_KEY=$KEY|" backend/.env.example > backend/.env
fi
if [ ! -f frontend/.env.local ]; then
  echo "==> Creating frontend/.env.local"
  sed -e "s|^JWT_SIGNING_KEY=.*|JWT_SIGNING_KEY=$KEY|" frontend/.env.example > frontend/.env.local
fi

echo "==> Backend: database and demo data"
(cd backend && .venv/bin/python manage.py migrate --noinput && .venv/bin/python manage.py seed_demo)

echo "==> Frontend: npm packages"
(cd frontend && npm install --no-audit --no-fund)

[ "${1:-}" = --no-run ] && { echo "==> Installed. Start it with ./start.sh"; exit 0; }

echo "==> Starting the API on http://localhost:8000"
(cd backend && exec .venv/bin/python manage.py runserver 8000) &
API_PID=$!
trap 'kill $API_PID 2>/dev/null' EXIT INT TERM

# Open the browser once the site answers.
(
  for _ in $(seq 1 120); do
    curl -s -o /dev/null http://localhost:3000 && break
    sleep 1
  done
  if [ "$(uname)" = Darwin ]; then open http://localhost:3000; else xdg-open http://localhost:3000 >/dev/null 2>&1 || true; fi
) &

echo "==> Starting the website on http://localhost:3000 (Ctrl+C stops both)"
echo "    Log in as owner@friday.app / owner123 (more demo logins are in README.md)"
cd frontend && npm run dev
