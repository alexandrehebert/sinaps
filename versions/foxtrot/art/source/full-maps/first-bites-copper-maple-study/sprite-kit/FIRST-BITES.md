# Copper Maple First Bites debug map

Closing the First Bites game window makes its supervisor launch the current painting-based build. Start that same loop with `versions/foxtrot/tools/Launch-first-bites-debug.command` from the repository root. The launcher uses the Foxtrot Python environment and caches assembled projects under `.godot/copper-maple/`.

The earlier preview fitted independently painted props into the previous forest’s sprite canvases. That changed the proportions and left old scene details visible. Closing that preview also exposed a second problem. The active supervisor was still launching the main repository scene. The debug scene entry point now resolves the assembled project before every launch.

The [original populated painting](../concept.png) defines the scenery, fruit, side-facing head and bandana. The kit stores transparent crops and each crop’s rectangle in the painting. All scenery uses the same scale of 806 / 888 and the same translation. The closed gate reconstructs in place and its two panels slide apart. Each altar stays when its fruit is eaten. The snake body, bites, turns and expressions animate at runtime. Unseen angles use the earlier Copper Maple turn studies. Samples from the painting fill areas hidden by actors and the original HUD. The assembled view retains live controls, score and minimap.

[Download the extracted sprites and placement manifest](source-registered-kit.zip) · [Landscape](first-bites-landscape.png) · [Moving snake](first-bites-turn.png) · [Portrait](first-bites-portrait.png)

To verify the assembled project, run its launcher headlessly after import with `--script res://tests/check_painting.gd` and `--script res://tests/check_first_bites_routes.gd`. The first check compares every scenery sprite’s global position and scale against its source rectangle and exercises the door. The route check collects all three pickups and reaches the exit across three seeds. Confirm the real supervisor’s child points to the assembled project after closing the window.

## Earlier design studies and pose exports

The following records describe the earlier development passes.

## Rebuild Charlie’s pose bank

Export the registered images from the generated project with the same Foxtrot launcher. The exporter runs the game’s blink and glance paint routines in CPU image space so native pixel values can be inspected before GPU upload.

```sh
tools/Launch-foxtrot.command --headless --script res://tests/export_expression_bank.gd -- /private/tmp/copper-maple-eyes
```

Back at the repository root, run the following command to generate the two pose galleries and the ZIP. Its registration.json indexes each frame by profile, pose, cell size and row-major frame name. The eye and bandana pages share the native head canvas for that pose. The four profile identifiers are gold, coral, cyan (Azure in the selector) and ivory.

```sh
versions/foxtrot/.venv/bin/python "$kit/pose_bank.py" /private/tmp/copper-maple-eyes /private/tmp/first-bites-copper
```

The first exhaustive export exposed a gaze bug on the far eye of the cyan down-right pose. Rows without amber iris pixels returned an inverted span. The glance painter interpreted it as a pupil and sampled outside the cel. It now skips empty iris rows before both pupil detection and repainting. Verify every profile and gaze offset and inspect the export log for bounds errors.

The first gate fit also exposed a canopy collar entering the opening. The generator registers the collar above the full 124 × 132 passage. Generated texture resources live under a separate copper directory so pine scenes can continue to use their own registered wood and ground contacts.


## Visual regression and verification

The first preview filled the existing head silhouettes with a reduced palette. Its original pose geometry and granular body diamonds remained visible, and the painted fruit edge was outlined again by the forage CanvasGroup. Reusing the previous forest placements also placed the same timber at two heights above the gate.

The revised generator takes its 16 registered head poses from the Copper Maple turn painting, positions the irises on those faces, and builds all four personalities and their bite stages from the same drawings. It authors a continuous 49 px body repeat, derives the dye masks from the Copper Maple cloth, and uses the new leaf paintings for the perimeter. The fruit keeps its painted ink; a single silhouette pass supplies the body edge. Head paint retains its own native boundary. Programmatic shadows remain independent.

Review the [actual turn in play](first-bites-turn.png), [starting frame](first-bites-landscape.png), [portrait frame](first-bites-portrait.png) and [registered expression sheet](eye-and-bandana-gallery.png). Run the seeded route, component registration and complete gaze export. Examine a moving frame after the startup overlay has disappeared to catch idle-only replacements and excess edge ink.
