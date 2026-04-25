#!/usr/bin/env bash
# ─────────────────────────────────────────────
#  AdaptIQ – One-command start script
#  Installs deps (if needed) and launches both
#  the server (port 4000) and client (port 5173)
# ─────────────────────────────────────────────
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT_DIR"

# ── Colors ───────────────────────────────────
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

info()  { echo -e "${CYAN}[INFO]${NC}  $*"; }
ok()    { echo -e "${GREEN}[OK]${NC}    $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC}  $*"; }
err()   { echo -e "${RED}[ERR]${NC}   $*"; }


# ── Pre-flight checks ───────────────────────
command -v node >/dev/null 2>&1 || { err "Node.js is not installed. Please install it first."; exit 1; }
command -v npm  >/dev/null 2>&1 || { err "npm is not installed. Please install it first."; exit 1; }

info "Node $(node -v) • npm $(npm -v)"

# ── .env setup ───────────────────────────────
if [ ! -f server/.env ]; then
  if [ -f server/.env.example ]; then
    warn "server/.env not found – copying from .env.example"
    cp server/.env.example server/.env
    warn "Please edit server/.env with your actual credentials before using the app."
  else
    warn "No server/.env or .env.example found – the server may fail to start."
  fi
else
  ok "server/.env found"
fi

# ── Install dependencies ────────────────────
if [ ! -d node_modules ] || [ ! -d server/node_modules ] || [ ! -d client/node_modules ]; then
  info "Installing dependencies …"
  npm install
  ok "Dependencies installed"
else
  ok "Dependencies already installed"
fi

# ── Launch ──────────────────────────────────
echo ""
info "Starting AdaptIQ …"
info "  Server → http://localhost:4000"
info "  Client → http://localhost:5173"
echo ""

npm run dev
