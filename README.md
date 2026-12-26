# PC Build Simulator

Android-first 3D PC building simulator foundation built with Godot 4.4.1.

## Implemented in the current prototype
- First-person 3D neon workshop with touch movement and camera look; four graphics presets now scale 3D anti-aliasing, shadow distance/bias and camera visibility range.
- Mobile on-screen movement, look, jump and interaction controls with responsive joystick hit-testing and a correctly centered moving thumbstick; desktop WASD/mouse support. BIOS/POST diagnostics report missing CPU, motherboard, RAM, GPU, PSU and cooling, validate compatibility and show boot-drive and PSU-headroom warnings. BIOS also stores JEDEC/XMP/EXPO memory profiles, quiet/balanced/performance fan curves and NVMe/SATA boot priority per build; memory speed and fan curves feed into benchmark scores and thermal estimates, mixed DIMMs run at the slowest module speed, and POST warns when the selected boot-device class is missing. Case, GPU, CPU-cooler, AIO-radiator and PSU fans are animated and their rotation speed follows the BIOS fan profile.
- Visible PSU cable routing, free-positioned workshop furniture with saved layout, 90-degree in-hand rotation for furniture and peripherals, snapped placement that searches for free floor space and prevents furniture overlap, monitor/keyboard/mouse placement, configurable RGB lighting and purchasable room expansion.
- Replacing a PC case rebuilds only the chassis shell and preserves installed components. Individual component removal returns each installed part to the workbench; RAM, fans and drives can be removed one at a time. Installing CPU, GPU, RAM, storage, fans and other internal parts now uses a short eased insertion-and-alignment animation.
- Maintenance gameplay: simulate long-term wear, clean dust and replace thermal paste; dust and paste condition affect CPU/GPU temperature estimates and appear in the build report.
- Actionable cooling diagnostics identify a missing or undersized CPU cooler, insufficient case-fan airflow, high CPU/GPU temperatures and thermal throttling, with concrete upgrade or maintenance recommendations.
- Component condition: CPU, GPU and drives degrade with simulated use; diagnostics flag worn parts, benchmark performance reflects their condition, and paid repairs restore component health.
- The repair station lists CPU, GPU and storage health separately; each damaged component can be repaired individually for a cost based on its wear, without charging for healthy parts.
- Maintenance contracts now include customer-reported symptoms (noise, overheating, instability, graphics artifacts or slow storage) that match the actual fault; severe jobs communicate urgency in the briefing and workshop HUD.
- Career contracts now include customer-PC maintenance jobs: dust cleaning, thermal-paste replacement, CPU repair, GPU repair and storage recovery. Each contract loads a prebuilt damaged customer PC and pays only after its specific maintenance objective is met.
- Maintenance contracts now rotate between three compatible customer hardware platforms: Intel DDR4 with SATA storage, AMD AM4 with NVMe storage, and AMD AM5 with DDR5 memory. The selected platform is displayed in the contract briefing and compatibility-tested. Each service contract now isolates its requested fault: dust jobs affect dust, paste jobs affect thermal paste, and CPU/GPU/storage repair jobs wear only the named component.
- Procedurally generated workshop, workbench, chassis and component placeholders. GPU placeholders now include dual/triple-fan shrouds with individually animated five-blade rotors, and the three RGB case intake fans spin with detailed seven-blade rotors; GPU fan count adapts to card length and power draw; CPU visuals include contact pads, RAM has RGB heat spreaders, CPU coolers have fin stacks and heat pipes, and PSU fans have vent details. The PC chassis now has a detailed tempered-glass side, fasteners, three RGB intake fans, front ventilation grille, top vents, I/O accent and feet.
- Data-driven catalogue with 270 distinct, validated hardware and workshop products. Sandbox keeps the physical workbench lightweight by spawning starter and purchased items only; the full catalogue remains available for free purchase; the shop supports brand/model search, category filters, price/performance sorting, specification tooltips and a pre-purchase compatibility preview for RAM, drives, fans, CPU, GPU, motherboard, PSU, case and cooler; all 27 storage drives now include capacity, sequential read/write speeds and physical form factor, with combined capacity and best-drive speed surfaced in benchmark and workshop diagnostics. Products span CPUs, motherboards, GPUs, RAM, SSDs, PSUs, cases, coolers, fans, monitors, keyboard, mouse and furniture.
- Compatibility checks safely reject malformed component records from damaged or legacy saves without crashing. They cover CPU socket, EPS power connector requirements and memory controller, RAM generation, total installed memory capacity, supported memory frequency with downclock warnings, GPU clearance, motherboard/case form factor, motherboard-specific M.2 and SATA slot limits, supporting up to 12 combined storage devices on the largest catalogue boards, air-cooler height and AIO radiator clearance, PSU wattage, CPU EPS 8-pin socket/cable requirements, and GPU PCIe power connectors (native 12VHPWR or multi-8-pin adapter). GPU connector requirements and PSU cable availability are checked independently from wattage headroom. RAM, motherboard, CPU and PSU catalogue entries carry explicit memory and CPU EPS power metadata; GPU and PSU entries carry explicit PCIe power connector metadata.
- Career now offers eight distinct PC-build contracts, from compact home systems and esports PCs to 1440p/4K gaming and 3D-rendering workstations. Rendering contracts use the CPU-focused render benchmark; selected orders also enforce CPU/GPU temperature, total-power and target frame-rate limits before delivery. Each contract selects the matching benchmark workload (gaming, rendering, balanced or stress), and selected contracts also enforce CPU/GPU temperature and total-power limits before delivery.
- Benchmark includes balanced, gaming, rendering and CPU+GPU stress profiles. Case-fan airflow is modelled from aggregate catalogue CFM; stronger combined airflow reduces estimated CPU/GPU temperatures, while low total airflow triggers actionable diagnostics. Each profile changes component load, estimated power draw and thermal output; the UI exposes all four modes. Tests compare profile-specific performance, power and temperatures.
- Career hub, free build, client order flow, sandbox, shop, inventory and benchmark screens. Accepted build contracts are retained while a clean customer build is initialized; active workshop builds and orders are saved and can be resumed after leaving the workshop.
- Local JSON save data for money, XP, level, purchased inventory, settings and saved PC builds. Camera sensitivity, optional FPS counter and RGB hue are configurable.
- GitHub Actions workflow currently runs headless project and compatibility validation; APK export is intentionally deferred until the game is feature-complete.

## Build and test
Open the project in Godot 4.4.1. During development, GitHub Actions runs:
1. Godot project import.
2. Headless game startup smoke test.
3. Compatibility, cooling, workload-specific career-contract, damaged-save resilience, graphics-preset and gameplay smoke tests.

The current CI container runs Godot 4.4.1 for project import, startup and gameplay smoke tests only. Android export will be re-enabled as a separate final step after gameplay, content and validation are complete; that final pipeline will provision Java 17, Android API 34 and export templates.

## Current development limits
This is an early playable foundation, not a finished game. The catalogue currently contains 270 distinct curated hardware and workshop products, not 10,000 entries. The 3D parts are still procedural models rather than individually authored, brand-accurate assets. Cable paths, peripheral placement and furniture placement are first-pass gameplay systems; detailed cable-by-cable hand assembly, socket animations, per-product 3D models, further catalogue expansion, advanced workshop decoration and broad Android device testing remain to be built.

## Run
Open project.godot in Godot and run the main scene.

- Career progression now tracks persistent workshop reputation: completed standard builds add five stars, while maintenance contracts award 3/5/8 stars according to difficulty; reputation is displayed in career statistics.

- Customer satisfaction and reviews: every completed contract receives a one-to-five-star review based on compatibility, performance, temperatures and warnings. Strong work earns up to a 10% payout bonus and extra experience; average rating, latest review and five-star jobs persist in the career profile.

- Career profile stores customer review history and quality-based contract payouts; ratings reward clean, compatible and high-performing builds.

Customer review scoring: build contracts compare achieved benchmark performance with the requested minimum, then adjust the rating for temperatures, compatibility warnings and budget efficiency. Maintenance contracts are reviewed using post-service thermals, throttling and remaining component faults. Four-star and five-star work grants +5% and +10% payout respectively; reviews are kept in the save file.

- Career progression now gates premium catalogue items behind player levels, with explicit lock indicators in the shop and purchase-side validation. Flagship CPUs/GPUs, premium boards, storage, cooling, peripherals and workshop furniture unlock progressively through level six.
- Career level-ups now award increasing cash milestone bonuses; the career screen displays XP progress, unlocked catalogue count, next unlock level and total milestone earnings. Existing saves receive safe defaults for the new career statistic.

- Power and electricity simulation: PSU models include efficiency values; compatibility checks calculate PSU load and remaining wattage headroom, warning when the unit operates above 85% of rated capacity. Benchmarks estimate wall power after PSU conversion losses and monthly electricity cost using a configurable-in-design baseline of four hours daily at €0.35/kWh; live diagnostics display system draw, wall draw, PSU load and estimated energy cost.

Power diagnostics use the selected PSU's catalogue efficiency to estimate wall draw. The benchmark keeps component power separate from wall consumption, exposes PSU load/headroom and estimates a monthly energy bill from the stated play-time and electricity-price assumptions.

- Career achievements: six persistent milestones track first/ten orders, career level three, 50 reputation stars, five-star customer reviews and ten maintenance contracts. Each achievement pays a one-time cash reward, appears in a dedicated career screen with live progress, and is announced when a contract is completed. Existing saves migrate with an empty achievement list.

- CPU/GPU overclocking and stress testing: a dedicated tuning screen offers bounded frequency offsets, live performance/temperature/power estimates, reset-to-stock controls and a stress-test report. Moderate overclocking increases performance and power draw; aggressive settings or excessive load temperatures trigger instability warnings and a benchmark penalty. Tuning is stored with the current PC build.

Overclock settings are part of the current build data and are retained when that PC is added to the saved-build collection. The stress-test screen also reports the current estimated stability without silently altering component health.

Career delivery targets now include minimum 1440p/4K frame rates alongside thermal and power limits; the order cannot be submitted until every advertised target is met.
