# Working in SINAPS Zeta

- **Epsilon is the current version of SINAPS.** These instructions apply when work on Zeta is explicitly requested. For general project status and next steps, use [Epsilon's plan](../epsilon/PLAN.md).
- Start with [README.md](README.md), [ARCHITECTURE.md](ARCHITECTURE.md), and [PLAN.md](PLAN.md). Keep the Phaser and TypeScript implementation in `versions/zeta/` and preserve other versions and work in progress.
- Verify Phaser calls against the installed version in `package-lock.json` and the package types. Use Scenes for screen lifecycle and loading, and small TypeScript views for character components. Validate incoming JSON and dispose of global and DOM listeners on shutdown and destroy.
- Keep grid rules, input intentions, and gameplay events in engine-independent TypeScript. `ReviewClock` controls the cosmetic study. A fixed-step gameplay clock is still planned.
- Keep Charlie's warm cream underside, amber eyes, and natural scales. Bandana colors apply to the fabric. Use an assembled master for fitted head, neck, and bandana art, and share registration points and deformation where the layers join.
- The snapshot uses its original atlas coordinates. Preserve the single-cell food effect of one point and one cell. Use the approved v10 appearance and Epsilon design docs as references when evaluating new art. Record source art, prompts, and versioned exports.
- Verify the bundled snapshot with `npm run assets:verify`. Use `npm run assets:check` for explicit source comparison and `npm run assets:sync` for an intentional update. Review digests and status changes before adopting a new snapshot.
- After code or contract changes, run `npm test` and `npm run build`. Review rendering and input changes in a browser and report the device and checks actually used. Keep artwork approval, animated delivery, and browser verification distinct.
- Delegate independent lots with distinct file scopes. Keep common manifests and indexes with the coordinator. Commit, push, and deploy on request.
