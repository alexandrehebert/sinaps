# Technical Stack

Epsilon is the current version of SINAPS, developed in Godot for 2D. The local review uses Godot 4.6.3, typed GDScript and the Compatibility renderer. Its source art, atlas data and native review scenes are available in the repository. [Current status and commands](README.md) · [Verified production evidence](PRODUCTION.md)

An isolated [3D Charlie v1 review](art/previews/round-38-charlie-3d/README.md) now evaluates a continuous procedural character in a fixed orthographic camera, retaining the 2D grid/event fixture. It uses native Godot ArrayMesh surfaces, a custom spatial scale shader, a head-local jaw hinge, geometric eyes and a section-fitted bandana. The workshop has a 744 × 640 board viewport and a separate 256 × 256 anatomy view sharing the same 3D world. It requires no Blender installation, generated bitmap artwork or external runtime plugin. Its GDScript model is a prototype rather than a delivered production DCC asset. Native macOS checks pass; production renderer adoption and packaged Web/mobile checks remain open. [ADR 0003](../../docs/decisions/0003-charlie-3d-prototype.md)

## Project boundaries

| Path | Role |
| --- | --- |
| `project.godot`, `presentation/` | Existing review project, atlas loader, sprite and movement studies, and arena views. |
| `art/source/`, `art/exports/`, `art/previews/` | Sources and exact prompts, engine-sized assets, and review evidence. |
| `data/design/` | Biome and food design data, with manifests selected by the review loader. |
| `tools/`, `tests/` | Local launcher, Swift exporters and builders, and automated review checks. |
| Proposed simulation, input and UI modules | Fixed-step rules, shared cardinal intent adapter and the production screens. Their implementation belongs to the gameplay and export milestones. |

Develop the simulation independently of frame rate and source image dimensions. It accepts turn intents, resolves movement and collisions together, and emits accepted events. Presentation interpolates the same path and keeps tick state separate from visual animation. Use validated level data and a seeded spawn sequence for repeatable checks. The UI receives explicit screen, pause and result state.

Map data defines dimensions or walkable mask, starts, walls, edge policy, goals and mechanism IDs. Biome data supplies the presentation and food roster. Load the chosen biome's assets before play and release them once they are no longer needed. Keep historical levels available as source material for a future converter. [Rules and level data](GAME-DESIGN.md) · [Biome boundaries](FOOD-AND-BIOMES.md)

Keep terrain, sprites and effects in a common nearest-neighbor arena layer. Use a separate interface layer so fonts and portraits can render at screen resolution. Scale the world consistently around one tile size and use safe margins on the viewport. The [coordination contract](COORDINATION.md) defines pivots, directional art and world-space projection.

Use one input adapter for touch, keyboard and controller. Use versioned local data for settings, bandanas and records, with a fallback if browser storage is unavailable. Solo play pauses on focus loss and resumes explicitly.

## Art tooling

Use the project's raster source workflow for painted textures and portraits. Aseprite is the proposed tool for pixel editing and frame animation. Keep the actual editable files and prompted source images where they are available. Godot consumes RGBA PNGs and atlas metadata, including exact rectangles, pivots, attachments, sequences and durations. Use a separate mask for the bandana. The Swift tools cut, register and verify existing artwork and keep exports versioned. [Source and export recipes](art/source/README.md)

The Web wrapper crops the existing review scene to its unchanged 744 × 764 art panel in a SubViewport and scales that texture with nearest filtering. Controls use viewport pixels and the French catalogue. Both the native project main scene and arena launcher open the same grid-centered wrapper as the browser. Arena freezes the initial motion renderer; Motion study advances it, so neither mode selects illustration-derived positions. The export preset explicitly retains dynamically loaded PNGs, JSON, scripts, scenes and translations. Godot's alpha-border repair is disabled for exported art so faint edge pixels retain the source colors; the exporter normalizes existing generated PNG import recipes before export.

## Export targets

The representative single-threaded Web proof now exports with Godot 4.6.3 and matching templates, and runs in desktop Chromium. The cache-free source rebuild, browser evidence and installation steps are recorded in the [Web proof guide](art/previews/round-19-web-proof/README.md). Real-phone playtests, a clean-checkout build and release platform checks remain rollout milestones.

| Target | Planned approach |
| --- | --- |
| Desktop and mobile browser | Single-threaded Godot Web export in Compatibility. The proof pins the exact editor and release-template hashes; use HTTPS for hosted device review. |
| Installation from browser | Evaluate PWA icons, cache versioning, offline behavior and update flow after the Web build works. |
| Native Android and iOS | Separate export, signing and real-device testing if chosen. |
| Switch 2 | Separate feasibility and licensing review before a release commitment. Confirm platform approval, SDK or development hardware and compatible porting support when making that decision. |
| Local duel | Same simulation on a shared screen, two controllers, simultaneous collision resolution. |
| Online play | Later option. Reuse the simulation for an authoritative server and consider browser-compatible transport. |

Check Safari on an iPhone, Chrome on Android and a desktop browser before expanding production. Test startup, loading footprint, audio activation, safe areas, scaling, focus loss and storage fallback. Evaluate touch and controller input on the target hardware. The tentative target is 60 fps, with effects and export size adjusted based on measurements. See the [rollout plan](PLAN.md).

## References

- Legacy Alpha provides silhouette and expression studies. Beta and Charlie provide examples of wrapping, portal experiments and earlier levels. Charlie's thirteen levels remain candidates for reuse, with rule and mobile control review.
- The Pocket prototype supplied initial joystick behavior, arena proportions, length and pacing. Its held-turn and focus-loss cases became gameplay acceptance checks. Delta provides asset coverage examples and source studies. [Delta asset notes](../delta/assets/README.md)
- The historical contrast between the illustrated portraits and in-game environment informed the 2D art approach. [Octopath Traveler](https://www.jp.square-enix.com/octopathtraveler/about/) · [Octopath Traveler II](https://www.jp.square-enix.com/octopathtraveler2/about/) · [Hikari portrait](https://www.jp.square-enix.com/octopathtraveler2/traveler/hikari.html)
- Use the platform documentation to verify export setup when that work begins. [Godot Web export](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html) · [Godot console support](https://godotengine.org/consoles/) · [W4 console support](https://www.w4games.com/w4consoles)
