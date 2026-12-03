"""Check protected art/surface/path bytes against the original factory baseline."""
from pathlib import Path
import hashlib
import json

ROOT = Path(__file__).resolve().parents[5]
OUT = Path(__file__).resolve().parent
baseline = json.loads((ROOT / '.factory/work/charlie-food-outline-v3.json').read_text())
paths = [
    'versions/epsilon/presentation/charlie2d/head_led_tail_profile.gd',
    'versions/epsilon/presentation/charlie2d/head_led_palette.gdshader',
    'versions/epsilon/presentation/charlie2d/head_led_skin.gdshader',
    'versions/epsilon/presentation/charlie2d/head_led_path.gd',
]
paths += [p for p in baseline['files'] if p.startswith('versions/epsilon/art/exports/snake-rig-v7/') and p.endswith('.png')]
paths += [
    'versions/epsilon/art/source/round-26-snake-heads/turnaround-24-v1.png',
    'versions/epsilon/art/previews/round-01/a-twilight-v1.png',
]
rows = []
for name in paths:
    digest = hashlib.sha256((ROOT / name).read_bytes()).hexdigest()
    assert digest == baseline['files'][name], name
    rows.append({'path': name, 'sha256': digest})
concurrent = []
for name in ['versions/epsilon/presentation/charlie2d/map_shadow.gd', 'versions/epsilon/presentation/charlie2d/map_shadow.gdshader']:
    digest = hashlib.sha256((ROOT / name).read_bytes()).hexdigest()
    concurrent.append({'path': name, 'starting_sha256': baseline['files'][name], 'current_sha256': digest, 'updated_since_task_start': digest != baseline['files'][name]})
result = {
    'passed': True,
    'unchanged_files': rows,
    'concurrent_shadow_state': concurrent,
    'note': 'Initial broader preservation assertion detected a concurrent map_shadow.gd update. Shadow files are outside this task ownership. The final check protects art, surfaces, tail and path; native food-oracle probes hide the shadow.',
}
(OUT / 'protected-sources-v3.json').write_text(json.dumps(result, indent=2) + '\n')
print(f'PASS {len(rows)} protected artwork, surface, tail and path files unchanged')
