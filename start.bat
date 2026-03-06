@echo off
setlocal EnableDelayedExpansion

:: ============================================================
:: OpenClaw Workflow Builder - Windows Launcher
:: Double-click this file to update and start the application.
:: ============================================================

:: Navigate to the directory where this script lives
cd /d "%~dp0"

echo.
echo ========================================
echo   OpenClaw Workflow Builder - Launcher
echo ========================================
echo.

:: -----------------------------------------------------------
:: Step 1: Check prerequisites
:: -----------------------------------------------------------
where git >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo [ERROR] git is not installed or not in PATH.
    echo.
    echo Download git from: https://git-scm.com/download/win
    echo Make sure to select "Add to PATH" during installation.
    echo.
    pause
    exit /b 1
)

where node >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Node.js is not installed or not in PATH.
    echo.
    echo Download Node.js v18+ from: https://nodejs.org/
    echo.
    pause
    exit /b 1
)

where npm >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo [ERROR] npm is not found. Reinstall Node.js from https://nodejs.org/
    echo.
    pause
    exit /b 1
)

:: Check Node.js version
for /f "tokens=1 delims=." %%v in ('node -e "console.log(process.version.split('.')[0].replace('v',''))"') do set NODE_MAJOR=%%v
if !NODE_MAJOR! LSS 18 (
    echo [ERROR] Node.js v18+ is required. You have:
    node --version
    echo Download the latest LTS from https://nodejs.org/
    echo.
    pause
    exit /b 1
)

echo [OK] git found
echo [OK] node found
echo [OK] npm found
echo.

:: -----------------------------------------------------------
:: Step 2: Check this is a git repo
:: -----------------------------------------------------------
if not exist ".git" (
    echo [ERROR] This directory is not a git repository.
    echo Please clone the repo first:
    echo   git clone https://github.com/reedrich12/homobonus-pilate-cedar.git
    echo.
    pause
    exit /b 1
)

:: -----------------------------------------------------------
:: Step 3: Pull latest updates from GitHub
:: -----------------------------------------------------------
echo Checking for updates...

:: Check for local changes
git diff --quiet HEAD 2>nul
if %ERRORLEVEL% neq 0 (
    echo [!] Local changes detected -- stashing before pull...
    git stash push -m "auto-stash-before-launcher-pull"
    set LOCAL_STASHED=1
) else (
    set LOCAL_STASHED=0
)

:: Attempt fast-forward pull
git pull --ff-only origin main 2>nul
if %ERRORLEVEL% neq 0 (
    echo [!] Fast-forward failed. Trying pull with rebase...
    git pull --rebase origin main 2>nul
    if %ERRORLEVEL% neq 0 (
        echo [!] Pull failed. Aborting rebase...
        git rebase --abort 2>nul
        echo [!] Continuing with current local version.
        echo [!] Resolve conflicts manually: git pull origin main
    ) else (
        echo [OK] Pulled with rebase.
    )
) else (
    echo [OK] Repository is up to date.
)

:: Restore stash
if !LOCAL_STASHED!==1 (
    echo [!] Restoring your local changes from stash...
    git stash pop 2>nul
    if %ERRORLEVEL% neq 0 (
        echo [!] Could not auto-restore stash. Run 'git stash pop' manually.
    )
)

echo.

:: -----------------------------------------------------------
:: Step 4: Install / update dependencies
:: -----------------------------------------------------------
echo Installing dependencies...

if not exist "node_modules" (
    echo   node_modules not found -- full install required.
    call npm install
    if %ERRORLEVEL% neq 0 (
        echo [ERROR] npm install failed.
        echo Try running 'npm install' manually.
        pause
        exit /b 1
    )
    echo [OK] Dependencies installed.
) else (
    call npm install
    echo [OK] Dependencies checked.
)

echo.

:: -----------------------------------------------------------
:: Step 5: Start the development server
:: -----------------------------------------------------------
echo Starting development server...
echo The app will open at http://localhost:5173
echo Press Ctrl+C to stop the server.
echo.

call npm run dev

:: Keep window open if dev server exits unexpectedly
echo.
echo Server stopped.
pause
