# OpenClaw Workflow Builder

A visual drag-and-drop interface for designing AI agent workflows, built with React Flow v12, Zustand, Tailwind CSS, and Vite.

## Quick Start

### Option A: Browser Only (No Install Required)

Click the button below to open the project in GitHub Codespaces. Nothing to install — runs entirely in your browser.

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/reedrich12/homobonus-pilate-cedar)

The dev server starts automatically and opens in your browser. Every time you open the Codespace, it pulls the latest code.

### Option B: Local Setup (Clone and Run)

**Prerequisites:** [Git](https://git-scm.com/downloads) and [Node.js v18+](https://nodejs.org/)

1. Clone the repository:
   ```bash
   git clone https://github.com/reedrich12/homobonus-pilate-cedar.git
   ```

2. Start the app:
   - **macOS**: Double-click `start.command` in Finder
   - **Windows**: Double-click `start.bat` in Explorer

The launcher will pull the latest updates, install dependencies, and start the dev server at `http://localhost:5173`.

### Subsequent Runs

- **Codespaces**: Just reopen your Codespace — it auto-updates.
- **Local**: Double-click `start.command` / `start.bat` again. It auto-pulls before starting.

### Manual Start (Alternative)

```bash
cd homobonus-pilate-cedar
git pull origin main
npm install
npm run dev
```

## Troubleshooting

### macOS: "start.command can't be opened because it is from an unidentified developer"
Right-click the file > Open > Open. You only need to do this once.

### macOS: Permission denied
Run: `chmod +x start.command`

### Windows: "Windows protected your PC" (SmartScreen)
Click "More info" > "Run anyway". You only need to do this once.

### Pull failed with merge conflicts
The launcher will continue with your current local version. To resolve:
```bash
git status
# Edit the conflicted files
git add .
git commit -m "Resolve merge conflicts"
```

## Tech Stack

- [React](https://react.dev/) 19
- [React Flow](https://reactflow.dev/) v12
- [Zustand](https://zustand-demo.pmnd.rs/) for state management
- [Tailwind CSS](https://tailwindcss.com/) v4
- [Vite](https://vitejs.dev/) for development and bundling
- [TypeScript](https://www.typescriptlang.org/)
