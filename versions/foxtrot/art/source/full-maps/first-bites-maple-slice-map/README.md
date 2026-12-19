# First Bites · playable maple clearing

[Play the isolated map](http://127.0.0.1:62530/) · [Native gameplay frame](review/first-bites.png) · [Comparison with the approved painting](review/comparison.png) · [Portrait fit](review/portrait.png)

Use the arrow keys, WASD or the touch control. Collect the three fruits to open the gate in the giant maple, then enter the threshold. The isolated project runs Foxtrot’s First Bites game scene with the current Charlie, bandana, shadows, forage, input and HUD. The game session drives both door panels.

The north threshold instances the editable parts from the [maple-and-gate slice](../forest-maple-slice-01/README.md). The banks, lower canopy and extended viewport use the same red and copper fans, shaded sprays, fern and stone. The new sloping trunk and empty offering slab were generated from the First Bites painting as a visual reference. Their [original images and prompts](sources/) are preserved. Small fern instances plant the altars. The base soil repeats and the diagonal light and lower clay motifs draw independently.

The 1460 × 888 native frame uses a 13 × 9 board at 62 px pitch. The 480 × 800 portrait capture is fitted. The recorded run started at (2,8), ate berries at (3,2), crabapple at (6,6) and pear at (9,2), opened the gate and reached (6,−1) with a score of three. The closed/open comparison exercises both the renderer and session state. An earlier export omitted the panel shader; the finished scene declares that shader as an explicit external resource. [Winning route](review/route.json) · [Rendered open gate](review/open.png) · [Verification results](review/checks.json)

The side banks and portrait continuation are new arrangements. Their foliage rhythm and the smoother reflections across the clay differ from the painting. Sustained frame time remains unverified. This is an art-source candidate with a separate temporary game export.

## Rebuild

Run from the repository root. The stage copies the current game into a fresh temporary directory and adds the candidate there. The normal URL runs real-time play. The capture URL uses the inspection hook for deterministic movement through all three pickup states.

```sh
R="$PWD/versions/foxtrot/art/source/full-maps/first-bites-maple-slice-map"
PY="$PWD/versions/foxtrot/.venv/bin/python"
W=$(mktemp -d /private/tmp/fb-slice-map.XXXXXX)
"$PY" "$R/build.py"
"$PY" "$R/stage.py" "$W/project"
export GODOT_BIN="$PWD/versions/epsilon/.tools/Godot.app/Contents/MacOS/Godot"
"$W/project/tools/Launch-foxtrot.command" --headless --editor --import --quit
mkdir "$W/web"
"$W/project/tools/Launch-foxtrot.command" --headless --export-release 'Foxtrot Web' "$W/web/index.html"
"$PY" -u "$R/../first-bites-copper-maple-phase2-proof/review/revision-02/serve.py" "$W/web" > "$W/origin" &
while [ ! -s "$W/origin" ]; do sleep 0.1; done
export PLAYWRIGHT_MODULE=/Users/axoune/Projects/axoon/bookloop/node_modules/.pnpm/playwright@1.64.0/node_modules/playwright
node "$R/capture.cjs" "$(head -1 "$W/origin")" "$R/review"
"$PY" "$R/verify.py"
```
