# AlphaPrism Workspace

Parent workspace repository for working across all `AlphaPrism-dev` repositories as independent sibling clones (no Git submodules), while sharing one Python `venv` and all installed dependencies.

## Quick Start (Preserve Your Existing Local `venv` & Research Checkout)

If you already have a local `prism-research` checkout (for example `C:\Users\Administrator\Desktop\a6400 project`) with `venv/`, `firmware/`, and `artifacts/`:

```powershell
git clone https://github.com/AlphaPrism-dev/workspace.git AlphaPrism
cd AlphaPrism
.\bootstrap.ps1 `
  -ReuseVenv "C:\Users\Administrator\Desktop\a6400 project\venv" `
  -LinkLocalResearch "C:\Users\Administrator\Desktop\a6400 project"
```

This will:
1. Clone all split repositories (`prism-loader`, `prism-mods`, `devices`, `prism-manager`, `look-lab`, `website`, `emulators`) as independent sibling repos matching GitHub.
2. Link `prism-research/` directly to your existing local folder (zero duplicated firmware/artifacts).
3. Link `venv/` to your existing Python virtual environment and write `alphaprism_workspace.pth` so Python imports work seamlessly across the split repos without reinstalling any dependencies.

## Fresh Clone (No Existing Checkout)

```powershell
git clone https://github.com/AlphaPrism-dev/workspace.git AlphaPrism
cd AlphaPrism
.\bootstrap.ps1
```
