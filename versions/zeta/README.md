# SINAPS Zeta

Zeta is a separate Phaser and TypeScript browser prototype. Its review workshop renders the Twilight Forest terrain, assembles Charlie's fitted head and bandana, and offers straight and curved body studies, pause and reduced motion, and nine food assortments. Playable Snake and final animations are in the [Zeta plan](PLAN.md). [Foxtrot](../foxtrot/README.md) is the current SINAPS game.

## Run locally

Use Node.js 24 or later. The Zeta directory has its own [.nvmrc](.nvmrc).
From the repository root:

```sh
cd versions/zeta
npm ci
npm run dev
```

Open [the local workshop](http://127.0.0.1:5199/). Vite uses a strict port. If it is already occupied, run `npm run dev -- --port 5200` and open the address Vite prints. The workshop requires WebGL. Use Vite or another HTTP server to load it.

| Command | Purpose |
| --- | --- |
| `npm test` | Test asset contracts, registration, the review clock, and lifecycle cleanup. |
| `npm run typecheck` | Check TypeScript without emitting files. |
| `npm run build` | Verify the local asset snapshot, check types, and build into `dist/`. |
| `npm run preview` | Serve the build locally on port 4199 by default. |
| `npm run assets:verify` | Verify the self-contained asset snapshot. |
| `npm run assets:check` | Compare the snapshot with its sources in Epsilon. |
| `npm run assets:sync` | Update the snapshot explicitly from Epsilon. |

Development and production builds use the bundled snapshot under `public/assets/`. The Godot project and high-resolution sources remain in Epsilon.

## Documentation

- Architecture, asset provenance, and technical references. [Architecture](ARCHITECTURE.md)
- Next work, milestone order, and completed checks. [Plan](PLAN.md)
- Repository-specific working instructions. [Agent guide](AGENTS.md)
