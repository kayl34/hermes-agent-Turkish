# Hermes Agent Turkish Language Pack

**Version 1.0.6 — for Hermes Agent v1.0.6 · Free · Open source (MIT)**
Translation and development: **İlkay Engin — Kayl Turkish**
Türkçe: [README.tr.md](README.tr.md)

A free, independent community Turkish translation of the Hermes Agent Desktop app
(Hermes Agent by [Nous Research](https://github.com/NousResearch/hermes-agent)). It is not affiliated with or endorsed by
Nous Research. Hermes Agent and its name belong to its authors; see *License*.

## What you get
- Turkish selectable in **Settings → Appearance → Language**, working in the new Desktop interface and kept across restarts.
- 7,759 translated strings, including the new interface wording (Sohbetler, Ajanlar, Kitaplık, Rutinler, Makineler).
- Seven small Desktop patches so strings the app hard-codes (composer prompts, startup notices, MCP health notice, …) are translatable too.

## Supported versions and systems
| | Support |
|---|---|
| Hermes Agent | **v1.0.6 only** (the pack version always equals the Hermes version). The installer refuses other versions. |
| Windows 10/11 x64 | Kur.bat / Kaldir.bat, detection, version check, install and uninstall — tested on a Hermes v1.0.6 install. Language pack + patches + Desktop source build — tested. On a ready-made (non-source) Desktop the pack relies on Hermes' own `locales` loader (checked in the v1.0.6 source); it was **not run on a separate stock install** |
| Linux | Language pack on a Hermes v1.0.6 backend — tested (`install.sh` itself only tried in a temp folder). Desktop build: not tested |
| macOS | Language pack only — not tested |

## Install (Windows) — double-click
1. Download and unzip the package to a folder (do not run it from inside the ZIP).
2. Double-click **`Kur.bat`**. It finds Hermes and its version itself and does nothing if the version is not v1.0.6.
3. Answer **E** (yes) to "make Turkish the language now?" — or choose it later in Settings → Appearance → Language.
4. Fully close and reopen Hermes (including its backend).

No Python, Node.js or other tools, and no terminal commands. The installer only writes one file into the `locales` folder of your Hermes home.
This works with a **ready-made Hermes Desktop install**: Hermes reads language packs from `locales` itself, no source build needed. Messages are in Turkish.

**If you use a remote Hermes (VPS etc.):** the pack goes onto the machine where Hermes runs (use `install.sh` on Linux), not onto the Desktop PC.

**Uninstall:** `Kaldir.bat` — removes the pack, restores the language setting and reverses patches (if any).

### Advanced (source installs)
The extra Desktop patches (composer suggestions, language of startup notices, …) only apply if you installed Hermes from its git checkout and rebuild it yourself:
`powershell -ExecutionPolicy Bypass -File .\install.ps1 -Patches -Build` (needs git, node, pnpm). Without patches a few strings may stay English.

## Your data
The installer only writes `locales/tr.desktop.yaml` (+ a small marker file) in your Hermes home and, optionally, patches Desktop source files.
It never reads or changes your chats, memory, `config.yaml`, API keys, tokens or skills. Nothing is sent anywhere.

## Known limits
- Hermes updates need a new pack version; the installer will say if the version does not match.
- A few strings stay English: three conditional keys, the first-run onboarding copy and some Hermes Cloud screens.
- Turkish suffixes after the agent name (“Hermes'e …”) assume the default name.

## For translators
`source/` holds the translation sources and `source/tools/build_pack.py` that rebuilds `pack/tr.desktop.yaml`. Pull requests are welcome.

## License and credits
- This package: MIT, © 2026 İlkay Engin — Kayl Turkish (see `LICENSE`).
- Hermes Agent: MIT, © 2025 Nous Research. The original license, including its notice about third-party credentials for forks,
  is in `HERMES-AGENT-LICENSE.txt` and must be kept with every copy. All credit for Hermes Agent goes to its original developers.
- Translation and development credit: **İlkay Engin — Kayl Turkish**
## Disclaimer and testing limitations

This is a free, independent community project distributed under the MIT License.

The software is provided "AS IS", without warranties of any kind. To the extent permitted by applicable law, the developer accepts no liability for damages, data loss, compatibility issues or service interruptions arising from its use.

Users should back up their data before installation.

Installation and uninstallation were tested on Windows 10 using a clean Hermes Agent v1.0.6 source build. Windows 11, Microsoft Store/MSIX and official prebuilt installers have not been independently tested.

With the user's consent, the Windows installer may modify the language setting in `config.yaml`.

No guarantee of future compatibility, updates or technical support is provided.
