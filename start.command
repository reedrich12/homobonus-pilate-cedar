#!/bin/bash
# ============================================================
# OpenClaw Workflow Builder - macOS Launcher
# Double-click this file to update and start the application.
# ============================================================
set -euo pipefail

# Navigate to the repository root (where this script lives)
cd "$(dirname "$0")"

BOLD='\033[1m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo ""
echo -e "${BOLD}========================================${NC}"
echo -e "${BOLD}  OpenClaw Workflow Builder - Launcher   ${NC}"
echo -e "${BOLD}========================================${NC}"
echo ""

# -----------------------------------------------------------
# Step 1: Check prerequisites
# -----------------------------------------------------------
check_command() {
    if ! command -v "$1" &>/dev/null; then
        echo -e "${RED}ERROR: '$1' is not installed.${NC}"
        echo ""
        echo "$2"
        echo ""
        echo "Press any key to exit..."
        read -n 1 -s
        exit 1
    fi
}

check_command "git" \
    "Install git: https://git-scm.com/download/mac
Or run: xcode-select --install"

check_command "node" \
    "Install Node.js (v18+): https://nodejs.org/
Or via Homebrew: brew install node"

check_command "npm" \
    "npm should come with Node.js. Reinstall Node from https://nodejs.org/"

# Check Node.js version (require >= 18)
NODE_MAJOR=$(node -e "console.log(process.version.split('.')[0].replace('v',''))")
if [ "$NODE_MAJOR" -lt 18 ]; then
    echo -e "${RED}ERROR: Node.js v18+ is required. You have $(node --version).${NC}"
    echo "Download the latest LTS from https://nodejs.org/"
    echo ""
    echo "Press any key to exit..."
    read -n 1 -s
    exit 1
fi

echo -e "${GREEN}[OK]${NC} git $(git --version | awk '{print $3}')"
echo -e "${GREEN}[OK]${NC} node $(node --version)"
echo -e "${GREEN}[OK]${NC} npm v$(npm --version)"
echo ""

# -----------------------------------------------------------
# Step 2: Pull latest updates from GitHub
# -----------------------------------------------------------
echo -e "${BOLD}Checking for updates...${NC}"

# Verify we are inside a git repository
if [ ! -d ".git" ]; then
    echo -e "${RED}ERROR: This directory is not a git repository.${NC}"
    echo "Please clone the repo first:"
    echo "  git clone https://github.com/reedrich12/homobonus-pilate-cedar.git"
    echo ""
    echo "Press any key to exit..."
    read -n 1 -s
    exit 1
fi

# Check if remote is configured
if ! git remote get-url origin &>/dev/null; then
    echo -e "${YELLOW}[!] No remote 'origin' configured. Skipping update check.${NC}"
else
    # Stash any local changes to prevent merge conflicts
    LOCAL_CHANGES=false
    if ! git diff --quiet HEAD 2>/dev/null || ! git diff --cached --quiet HEAD 2>/dev/null; then
        LOCAL_CHANGES=true
        echo -e "${YELLOW}[!] Local changes detected -- stashing before pull...${NC}"
        git stash push -m "auto-stash-before-launcher-pull-$(date +%Y%m%d-%H%M%S)"
    fi

    # Attempt to pull
    if git pull --ff-only origin main 2>&1; then
        echo -e "${GREEN}[OK]${NC} Repository is up to date."
    else
        echo -e "${YELLOW}[!] Fast-forward pull failed. Attempting rebase pull...${NC}"
        if git pull --rebase origin main 2>&1; then
            echo -e "${GREEN}[OK]${NC} Pulled with rebase."
        else
            echo -e "${RED}[!] Pull failed (possible merge conflict). Aborting rebase...${NC}"
            git rebase --abort 2>/dev/null || true
            echo -e "${YELLOW}    Continuing with current local version.${NC}"
            echo -e "${YELLOW}    Resolve conflicts manually with: git pull origin main${NC}"
        fi
    fi

    # Restore stashed changes
    if [ "$LOCAL_CHANGES" = true ]; then
        echo -e "${YELLOW}[!] Restoring your local changes from stash...${NC}"
        git stash pop || {
            echo -e "${YELLOW}    Could not auto-restore stash (conflict). Your changes are saved in git stash.${NC}"
            echo -e "${YELLOW}    Run 'git stash pop' manually after resolving.${NC}"
        }
    fi
fi

echo ""

# -----------------------------------------------------------
# Step 3: Install / update dependencies
# -----------------------------------------------------------
echo -e "${BOLD}Installing dependencies...${NC}"

NEEDS_INSTALL=false

if [ ! -d "node_modules" ]; then
    NEEDS_INSTALL=true
    echo "  node_modules not found -- full install required."
elif [ "package.json" -nt "node_modules/.package-lock.json" ] 2>/dev/null; then
    NEEDS_INSTALL=true
    echo "  package.json changed -- updating dependencies."
fi

if [ "$NEEDS_INSTALL" = true ]; then
    npm install || {
        echo -e "${RED}ERROR: npm install failed.${NC}"
        echo "Try running 'npm install' manually to see full error output."
        echo ""
        echo "Press any key to exit..."
        read -n 1 -s
        exit 1
    }
    echo -e "${GREEN}[OK]${NC} Dependencies installed."
else
    echo -e "${GREEN}[OK]${NC} Dependencies up to date (skipping install)."
fi

echo ""

# -----------------------------------------------------------
# Step 4: Start the development server
# -----------------------------------------------------------
echo -e "${BOLD}Starting development server...${NC}"
echo -e "The app will open at ${GREEN}http://localhost:5173${NC}"
echo -e "Press ${BOLD}Ctrl+C${NC} to stop the server."
echo ""

npm run dev
