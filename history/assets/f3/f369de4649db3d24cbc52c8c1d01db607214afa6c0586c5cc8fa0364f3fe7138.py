#!/usr/bin/env python3
"""Generate an exact vector grid guide; no generated-image editing."""
from pathlib import Path
import json
import math
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parents[2]
DEST = ROOT / 'previews' / 'round-07-corrections'
T = 32
BODY, NECK = 14, 12
HEAD_LENGTH, HEAD_WIDTH = 26, 20
WAVE = 2
PANEL_W, PANEL_H = 344, 346
GRID_X, GRID_Y = 52, 58
PANELS = [
    ('clearing-north', 'CLEARING — NORTH', [(2, 5), (2, 4), (3, 4), (4, 4), (4, 3), (4, 2)], (4, 1), '#254b57'),
    ('desert-east', 'DESERT — EAST', [(2, 2), (3, 2), (3, 3), (3, 4), (4, 4), (5, 4), (6, 4)], (7, 4), '#826a43'),
    ('ice-south', 'ICE — SOUTH', [(2, 2), (3, 2), (4, 2), (4, 3), (4, 4), (4, 5), (4, 6)], (4, 7), '#476779'),
    ('tropical-west', 'TROPICAL — WEST', [(6, 2), (6, 3), (6, 4), (5, 4), (4, 4), (3, 4), (2, 4)], (1, 4), '#315f58'),
]


def center(cell):
    return ((cell[0] + 0.5) * T, (cell[1] + 0.5) * T)


def fmt(points):
    return ' '.join(f'{x:g},{y:g}' for x, y in points)


def build():
    svg = [f'<svg xmlns="http://www.w3.org/2000/svg" width="720" height="814" viewBox="0 0 720 814">',
           '<title>Charlie grid calibration — four exact grids</title>',
           '<desc>Vector guide with 32 px cells, a 14 px body and a 26 by 20 px head. Wave amplitude is zero.</desc>',
           '<rect width="720" height="814" fill="#0e1d29"/>',
           '<g font-family="sans-serif" fill="#f4eed9">',
           '<text x="16" y="25" font-size="18">SINAPS — exact grid calibration</text>',
           '<text x="16" y="46" font-size="12">T = 32 px · body 14 · head 26 × 20 · wave amplitude 0 px</text>']
    metadata = {
        'schemaVersion': 1,
        'role': 'technical-vector-guide-not-production-art',
        'sourcePrompt': '../../source/round-07-corrections/prompt-pose-scale-v1.txt',
        'grid': {'columns': 8, 'rows': 8, 'cellWidth': T, 'cellHeight': T, 'worldWidth': T * 8, 'worldHeight': T * 8},
        'dimensions': {'bodyWidth': BODY, 'neckWidth': NECK, 'headLength': HEAD_LENGTH, 'headWidth': HEAD_WIDTH,
                     'bandanaWidth': 22, 'tailBaseWidth': BODY, 'tailTipWidth': 2,
                     'appliedWaveAmplitude': 0, 'referenceWaveAmplitude': WAVE, 'waveEnvelopeWidth': BODY + 2 * WAVE},
        'panels': []
    }
    directions = {(1, 0): 'E', (-1, 0): 'W', (0, 1): 'S', (0, -1): 'N'}
    for index, (ident, title, cells, food, bg) in enumerate(PANELS):
        assert len(set(cells)) == len(cells)
        assert all(0 <= x < 8 and 0 <= y < 8 for x, y in cells + [food])
        assert food not in cells
        assert all(abs(a[0] - b[0]) + abs(a[1] - b[1]) == 1 for a, b in zip(cells, cells[1:]))
        points = [center(c) for c in cells]
        dx, dy = cells[-1][0] - cells[-2][0], cells[-1][1] - cells[-2][1]
        direction = directions[(dx, dy)]
        angle = math.degrees(math.atan2(dy, dx))
        assert points[-1] == center(cells[-1])
        assert HEAD_LENGTH / 2 + WAVE <= T / 2
        assert HEAD_WIDTH / 2 + WAVE <= T / 2
        assert BODY / 2 + WAVE < T / 2
        px = 16 + (index % 2) * PANEL_W
        py = 64 + (index // 2) * PANEL_H
        svg += [f'<g transform="translate({px},{py})">',
                '<rect x="0" y="0" width="336" height="338" rx="8" fill="#172b39" stroke="#a6b7bc"/>',
                f'<text x="168" y="23" text-anchor="middle" font-size="14">{escape(title)}</text>',
                f'<g transform="translate({GRID_X},{GRID_Y})">',
                f'<rect width="256" height="256" fill="{bg}"/>']
        for x, y in cells:
            svg.append(f'<rect x="{x*T}" y="{y*T}" width="{T}" height="{T}" fill="#77c490" fill-opacity="0.18"/>')
        for n in range(9):
            svg += [f'<path d="M {n*T} 0 V 256" stroke="#142831" stroke-width="1"/>',
                    f'<path d="M 0 {n*T} H 256" stroke="#142831" stroke-width="1"/>']
        for n in range(8):
            svg += [f'<text x="{(n+.5)*T}" y="-10" text-anchor="middle" font-size="12">{chr(65+n)}</text>',
                    f'<text x="-15" y="{(n+.5)*T+4}" text-anchor="middle" font-size="12">{n+1}</text>']
            for row in range(8):
                svg.append(f'<circle cx="{(n+.5)*T}" cy="{(row+.5)*T}" r="1" fill="#bcd0d7" fill-opacity="0.55"/>')
        # Reference wave envelope is visible, but the guide itself remains on exact centers.
        svg.append(f'<polyline points="{fmt(points)}" fill="none" stroke="#a8d5ff" stroke-width="{BODY + 2*WAVE}" stroke-linejoin="round" stroke-linecap="round" stroke-opacity="0.48"/>')
        svg.append(f'<polyline points="{fmt(points[1:])}" fill="none" stroke="#11976b" stroke-width="{BODY}" stroke-linejoin="round" stroke-linecap="round"/>')
        tx, ty = points[0]
        nx, ny = points[1]
        td_x, td_y = (nx-tx)/T, (ny-ty)/T
        perp_x, perp_y = -td_y, td_x
        tail = [(tx+perp_x, ty+perp_y), (tx-perp_x, ty-perp_y),
                (nx-perp_x*BODY/2, ny-perp_y*BODY/2), (nx+perp_x*BODY/2, ny+perp_y*BODY/2)]
        svg.append(f'<polygon points="{fmt(tail)}" fill="#11976b"/>')
        hx, hy = points[-1]
        svg.append(f'<g transform="translate({hx:g},{hy:g}) rotate({angle:g})">')
        svg.append(f'<rect x="-16" y="{-NECK/2}" width="16" height="{NECK}" fill="#11976b"/>')
        head = [(-13, -10), (6, -10), (13, -5), (13, 5), (6, 10), (-13, 10)]
        assert max(x for x, _ in head)-min(x for x, _ in head) == HEAD_LENGTH
        assert max(y for _, y in head)-min(y for _, y in head) == HEAD_WIDTH
        svg.append(f'<polygon points="{fmt(head)}" fill="#35ba82" stroke="#07553d" stroke-width="0.7"/>')
        svg += ['<rect x="-12" y="-11" width="4" height="22" fill="#f27a68"/>',
                '<circle cx="4" cy="-5" r="2" fill="#ffdc86"/><circle cx="4" cy="5" r="2" fill="#ffdc86"/>',
                '<circle cx="4" cy="-5" r="0.7" fill="#142831"/><circle cx="4" cy="5" r="0.7" fill="#142831"/>',
                '</g>']
        for x, y in points:
            svg.append(f'<path d="M {x-2:g} {y:g} h 4 M {x:g} {y-2:g} v 4" fill="none" stroke="#fff0a3" stroke-width="0.8"/>')
        svg.append(f'<circle cx="{hx:g}" cy="{hy:g}" r="3" fill="none" stroke="#fff0a3" stroke-width="1"/>')
        fx, fy = center(food)
        svg.append(f'<circle cx="{fx:g}" cy="{fy:g}" r="6" fill="#f8cf74" stroke="#694a15"/>')
        svg += ['</g>', '</g>']
        metadata['panels'].append({'id': ident, 'title': title, 'direction': direction,
            'svgGridOrigin': [px + GRID_X, py + GRID_Y], 'tailToHeadCells': cells,
            'centerlinePoints': points, 'headCell': cells[-1], 'headAnchor': points[-1],
            'headRotationDegrees': angle, 'foodCell': food, 'foodAnchor': center(food),
            'headFrameLocalBounds': [-13, -10, 13, 10], 'headBodyOverlap': True})
    svg += ['<text x="16" y="774" font-size="12">Tinted cells show occupancy, yellow crosses show path centers, and the circle marks the head anchor</text>',
            '<text x="16" y="794" font-size="12">Pale blue marks the ±2 px envelope. The guide silhouettes show zero wave amplitude.</text>',
            '</g>', '</svg>']
    metadata['validation'] = {'allCellsInBounds': True, 'allPathsCardinalAndContinuous': True,
        'noRepeatedCells': True, 'headAnchorsAtCellCenters': True, 'foodOnFreeCellCenters': True,
        'sameScaleAllPanels': True, 'squareCells': True, 'headBounds26x20': True,
        'bodyWidth14': True, 'waveAmplitudeZero': True, 'referenceEnvelopeAmplitude2': True}
    DEST.mkdir(parents=True, exist_ok=True)
    (DEST / 'grid-calibration.svg').write_text('\n'.join(svg) + '\n')
    (DEST / 'grid-calibration.json').write_text(json.dumps(metadata, ensure_ascii=False, indent=2) + '\n')
    print(f'Validated {len(PANELS)} panels, {sum(len(p[2]) for p in PANELS)} cardinal path cells, exact {T}x{T} grid cells.')
    print(DEST / 'grid-calibration.svg')


if __name__ == '__main__':
    build()
