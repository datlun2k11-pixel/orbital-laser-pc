Orbital Laser for Windows (x86-64)
==================================

This folder ships the Orbital Laser fork build of Horizon (built with `--features mods` and statically linked CRT)
together with the pre-installed Orbital Laser mod. Windows SmartScreen may warn that the executables are unsigned.

Strikes wreck the land for good. By default `play.bat` sets `HORIZON_HOME` to `game\` beside it, so saves, options,
logs and mods stay inside this folder and `%APPDATA%\horizon` is left alone.

What is in this folder
  horizon\                       the Orbital Laser build of Horizon (horizon-client.exe, horizon-ctl.exe, horizon-prepare.exe)
  game\horizon-mods\orbital\     the built Orbital Laser mod (horizon-mod.toml, mod.wasm, assets, data)
  game\horizon-mods.txt          enables the mod (`mod.orbital:true`)
  prepare.bat                    builds Horizon's resources once from your own Minecraft 26.3
  play.bat                       starts Horizon with the Orbital Laser mod on a creative world
  orbital-setup.py               optional Python launcher/setup helper (auto-handles republished 26.3.json)
  install.py                     optional Python helper to install/enable the mod into another game folder

You need
  - Windows 10 or 11 (64-bit) with a Vulkan or DirectX 12 GPU (Vulkan is recommended)
  - Minecraft Java Edition 26.3, played once from the official launcher
  - Java 25 (a JDK, e.g. Eclipse Temurin 25 from https://adoptium.net; detected automatically from JAVA_HOME, PATH, or standard install folders)
  - The 26.3 server.jar: find its link under `downloads.server.url` in
    `%APPDATA%\.minecraft\versions\26.3\26.3.json`

Setup (once)
  1. Unzip the entire archive to a normal folder (for example `C:\Games\orbital-laser\`).
  2. Double-click `prepare.bat` and paste or drag-and-drop your `server.jar` (quotes are stripped automatically).
     - If your Minecraft launcher stores `.minecraft` elsewhere, set `HORIZON_MINECRAFT_DIR` or run:
       `prepare.bat "path\to\server.jar" "path\to\.minecraft"`
     - Wait a couple of minutes for resources and sounds to be prepared.

Play
  Double-click `play.bat` (or run `play.bat MyWorld` from Command Prompt).
  In the game:
    - Type `/orbital give` to get the Orbital Laser Designator.
    - Hold it and press `R` to open the laser wheel, pick a laser, then aim and hold right-click to fire.
    - Type `/orbital terrain off` (or click the center of the wheel) to disable terrain destruction.

  Always start through `play.bat` (or `python orbital-setup.py`). Regular Horizon cannot load this mod because it uses
  the fork's `input`, `ui`, `render`, `world`, and `atlas` mod interfaces.

If something goes wrong
  - Mod not showing up or `/orbital give` unknown:
    Check `Options > Mods` in the game, and check that `game\horizon-mods\orbital\mod.wasm` exists and
    `game\horizon-mods.txt` contains `mod.orbital:true`.
  - Game log: `game\logs\latest.log` (or `%HORIZON_HOME%\logs\latest.log` if you set `HORIZON_HOME`).
  - Craters appear but visual effects are missing:
    Windows defaults to `Auto` (tries Vulkan first, then DirectX 12). Set
    `Options > Graphics > Advanced > Graphics API` to `Vulkan` (or run `set HORIZON_GRAPHICS_API=vulkan` before
    `play.bat`) and make sure your GPU driver is up to date.
  - "a 26.3 version file Horizon does not know yet":
    Mojang occasionally republishes `26.3.json` without changing the jars. If you have Python 3 installed, run
    `python orbital-setup.py` to add its SHA-1 to `horizon\research-lock.json` after verifying the pinned jar hashes.
