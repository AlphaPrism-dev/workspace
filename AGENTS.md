# AlphaPrism Multi-Repo Workspace Instructions

Standards pin: `AlphaPrism-dev/.github/standards v1`

## Precedence
1. Each sibling repository's own `AGENTS.md` wins inside that repository.
2. This root `AGENTS.md` defines cross-repo layout and workspace rules only.

## Repository Map
- `prism-research/` — Reverse engineering, evidence records, firmware maps, research tools (`@ivica00`)
- `prism-loader/` — SD ELF Loader, platform payloads, hook tables, Mod Loader v2 SDK (`@doughn0`)
- `prism-mods/` — Listed camera mods, manifests, and release index
- `devices/` — Content-addressed Sony firmware identity database
- `prism-manager/` — Mod Manager desktop client, installer, and shared core (`@alexscemo`)
- `look-lab/` — BIONZ Look Lab desktop/Android apps and LUT converter (`@FokC352`)
- `website/` — User guides, per-body support pages, and mod catalogue (`@Knallli`)
- `emulators/` — QEMU and software emulators for Sony BIONZ X / XR

## Cross-Repo Rules
- English-only repository content across all repos.
- Decompiled firmware output and raw evidence records stay exclusively in `prism-research/`.
- Cross-repo changes land as linked PRs merged in dependency order: `devices` -> `prism-loader` -> `prism-mods` -> `prism-manager`/`look-lab`/`website`.
- Never use Git submodules; each sibling folder is an independent clone tracked via `repos.lock`.
