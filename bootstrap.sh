#!/usr/bin/env bash
set -euo pipefail

WORKSPACE_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOCK_FILE="${WORKSPACE_ROOT}/repos.lock"
REUSE_VENV="${REUSE_VENV:-}"
LINK_LOCAL_RESEARCH="${LINK_LOCAL_RESEARCH:-}"

python3 - "$WORKSPACE_ROOT" "$LOCK_FILE" "$REUSE_VENV" "$LINK_LOCAL_RESEARCH" <<'PY'
import json, os, subprocess, sys
from pathlib import Path

root = Path(sys.argv[1])
lock = json.loads(Path(sys.argv[2]).read_text(encoding="utf-8"))
reuse_venv = sys.argv[3]
link_research = sys.argv[4]

for repo in lock["repos"]:
    target = root / repo["name"]
    if repo["name"] == "prism-research" and link_research:
        if not target.exists():
            os.symlink(link_research, target)
        continue
    if not target.exists():
        subprocess.check_call(["git", "clone", "--branch", repo["branch"], repo["url"], str(target)])
    else:
        subprocess.check_call(["git", "-C", str(target), "fetch", "origin", repo["branch"]])

venv_dir = root / "venv"
if reuse_venv and not venv_dir.exists():
    os.symlink(reuse_venv, venv_dir)

if venv_dir.exists():
    site_pkgs = list(venv_dir.glob("lib/python*/site-packages"))
    if site_pkgs:
        pth = site_pkgs[0] / "alphaprism_workspace.pth"
        paths = [str(root / r["name"]) for r in lock["repos"] if r.get("python_path") and (root / r["name"]).exists()]
        pth.write_text("\n".join(paths) + "\n", encoding="utf-8")
        print(f"Wired shared Python paths in {pth}")
PY

# Research tools set themselves up (venv, host config, every tool's ensure_ready(); see
# prism-research/docs/REPRODUCE_A6700.md). Set ALPHAPRISM_SKIP_RESEARCH_BOOTSTRAP=1 to skip.
if [ -n "${ALPHAPRISM_SKIP_RESEARCH_BOOTSTRAP:-}" ]; then
    echo "prism-research bootstrap skipped (ALPHAPRISM_SKIP_RESEARCH_BOOTSTRAP set)"
elif [ -f "${WORKSPACE_ROOT}/prism-research/scripts/bootstrap.sh" ]; then
    bash "${WORKSPACE_ROOT}/prism-research/scripts/bootstrap.sh"
else
    echo "warning: prism-research/scripts/bootstrap.sh not found; research tools not set up" >&2
fi
