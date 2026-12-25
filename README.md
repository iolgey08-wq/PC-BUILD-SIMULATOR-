# PC Build Simulator

Android-first 3D PC building simulator foundation built with Godot 4.4.1.

## Implemented in the current prototype
- First-person 3D neon workshop with touch movement and camera look.
- Mobile on-screen movement, look, jump and interaction controls; desktop WASD/mouse support.
- Visible PSU cable routing, workshop furniture placement and purchasable room expansion.
- Procedurally generated workshop, workbench, chassis and component placeholders.
- Data-driven starter catalogue with 79 example products across CPUs, motherboards, GPUs, RAM, SSDs, PSUs, cases, coolers, fans, monitors, keyboard, mouse and furniture.
- Compatibility checks for CPU socket, memory generation, GPU clearance and PSU wattage, with automated smoke tests.
- Career hub, free build, client order flow, sandbox, shop, inventory and benchmark screens.
- Local JSON save data for money, XP, level, purchased inventory, settings and saved PC builds.
- GitHub Actions workflow for headless validation and Android debug APK export.

## Build and test
Open the project in Godot 4.4.1. The Android workflow runs:
1. Godot project import.
2. Headless game startup smoke test.
3. Compatibility test.
4. Android debug APK export.
5. APK artifact upload.

A successful workflow run is required before an APK can be called ready. The CI pipeline provisions the matching Godot templates, Java 17 and Android API 34. Check the Actions tab for the latest run and its artifact.

## Current development limits
This is an early playable foundation, not a finished game. The catalogue currently contains a small curated starter set, not 10,000 entries. The 3D parts are procedural placeholder meshes rather than detailed brand-accurate models. The current cable paths and furniture placement are first-pass gameplay systems; detailed cable-by-cable hand assembly, socket animations, accurate per-product 3D meshes, a much larger verified catalogue, advanced workshop decoration and broad Android device testing remain to be built.

## Run
Open project.godot in Godot and run the main scene.
