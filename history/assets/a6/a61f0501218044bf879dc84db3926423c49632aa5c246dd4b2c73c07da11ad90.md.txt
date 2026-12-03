# Zeta Architecture

The project uses Phaser 4.2.1, TypeScript 7.0.2, Vite 8.4.0, and Node.js 24 or later. Direct versions are pinned in `package.json`. npm resolves the full dependency tree from `package-lock.json`. TypeScript checks strict types, optional properties, and indexed access. External JSON arrives as `unknown` and is validated before use.

## Code and lifecycle

| Location | Responsibility |
| --- | --- |
| `src/main.ts` | Phaser configuration, browser fallback messaging, and Vite disposal. |
| `src/assets/contracts.ts` | Validate manifests, atlas rectangles, and registration data. |
| `src/domain/` | Engine-independent registration math and cosmetic review clock. |
| `src/game/loading.ts` and `src/game/scenes/` | Resolve deployment-relative URLs, load the manifest and textures in two scenes, and report failures in the workshop. |
| `src/game/views/` | Render the fitted head and the isolated Rope study. |
| `src/ui/review-ui.ts` and `src/game/lifecycle.ts` | HTML controls, focus and reduced-motion behavior, and idempotent cleanup on scene shutdown or destroy. |
| `tools/prepare-assets.mjs` | Explicit snapshot import, integrity checks, and optional source comparison. |

`BootScene` loads and validates the manifest, then passes recognized data to `ReviewScene`. The review loads its textures and registration data before creating game objects. It registers named food frames in Phaser's shared Texture Manager from the validated atlas rectangles. The workshop currently loads all nine assortments. A game level can later load the shared resources and assets for its selected biome.

The workshop uses a 720 × 740 logical canvas, a 48 px reference grid, pixel-art texture filtering, and `Scale.FIT` inside an HTML panel. The HTML controls retain their own display resolution. Focus or visibility loss suspends the cosmetic clock. Resuming requires an explicit action and discards hidden elapsed time. A lost WebGL context displays a reload message. The static build uses relative paths, so it can be hosted under a subdirectory.

## Charlie study

`FittedHead` places the head, neck, and fabric layers on their shared 95 × 46 source canvas. The assembled sprite uses the `body_socket` registration point. The knot stays with the neck, and the loose ends sway from their own fixed root. This study uses a rigid east-facing pose and the coral bandana. A deforming neck will need a shared texture-to-world transform for skin and fabric. Compare the socket, overlap, and tail registration with Epsilon's coordination reference before choosing a production renderer. [Coordination reference](../epsilon/COORDINATION.md)

`RopeStudy` updates an existing Phaser Rope by moving its points. Its last point stays at the neck socket. The start ends at an exposed body cut, and the stretch across the texture changes with length. The renderer decision still needs evidence for scale frequency, turn geometry, variable length and width, and tail joins. The supplied art is fixed and the current wave is cosmetic.

## Asset snapshot

The bundled snapshot contains 37 source files, including 25 textures, 72 still food sprites across nine assortments, and 335,455 bytes of copied input before the generated manifest. It copies PNGs byte for byte from Epsilon. The manifest records original paths, dimensions, sizes, SHA-256 digests, review status, and Phaser texture keys. [Snapshot manifest](public/assets/reuse-manifest.json)

| Source in Epsilon | Role in Zeta |
| --- | --- |
| `art/exports/coordinated-charlie-v1/` | Fitted east-facing head, neck, bandana, body texture, and a tail for a later study. |
| `art/exports/reference-terrain-v1/` | Twilight Forest review terrain. The same terrain stays visible while the food assortment changes. |
| `data/design/food-catalogue.json` and atlas references | The copied catalogue and nine still food atlases. The currently imported 48 px atlas frames retain their existing anchors and 28 px art envelope. |

The pinned snapshot predates the approved Godot v10 appearance. Consult v10 when evaluating a new renderer or asset update. A sync is intentional and includes review of assets, metadata, status changes, and digest differences. The import checks dimensions, manifests, and hashes. Original alpha and silhouette measurements remain in Epsilon's review evidence. [Approved comparison](../epsilon/art/previews/round-17-arena/reference-pose/comparison-v10.png)

## Simulation boundary

The planned fixed-step grid model will own occupancy, cardinal turns, the turn queue, seeded randomness, score, growth, and consumption events. Keyboard, controller, and dynamic joystick adapters will submit the same direction intentions. The renderer will interpolate the model's movement and coordinate feeding and digestion against events. Portal crossings will record path discontinuities and share clipping across the body, tail, bandana, and shadow. Historical Godot rail and mesh demos are visual references for these behaviors. [Game design](../epsilon/GAME-DESIGN.md)

## Technical references

Use the installed Phaser package and its types to verify APIs for the pinned version. The online concept guides may use examples from earlier versions. [Phaser scenes](https://docs.phaser.io/phaser/concepts/scenes) · [Loader](https://docs.phaser.io/phaser/concepts/loader) · [Textures](https://docs.phaser.io/phaser/concepts/textures) · [Rope](https://docs.phaser.io/phaser/concepts/gameobjects/rope)

The local tests use Node's type stripping and the typecheck uses TypeScript. Vite produces the static build. [Node TypeScript support](https://nodejs.org/api/typescript.html) · [TypeScript strict mode](https://www.typescriptlang.org/tsconfig/strict.html) · [Vite production build](https://vite.dev/guide/build.html)
