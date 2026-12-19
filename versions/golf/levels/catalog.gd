extends RefCounted

# Routes start on tick one. A dot lets the snake continue forward.
const CAMPAIGNS := {"default": "Origins", "forest": "Forest", "circuit": "Circuit"}
const DATA = [
	{
		"title": "Awakening",
		"hint": "Eat all three fruits, then reach the exit.",
		"rows": [
			".............",
			".............",
			"..###......E.",
			".........f...",
			".............",
			"..ooH..f.f...",
			".............",
			"........###..",
			"............."
		],
		"require_food": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "R....U.R.U"
	},
	{
		"title": "Lock & Key",
		"hint": "Find the key to unlock the exit.",
		"rows": [
			".............",
			"......#......",
			"..k...#...E..",
			"......#......",
			"..#####......",
			"..........#..",
			".ooH......#..",
			".............",
			"............."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "UL.U..RU.R.......D."
	},
	{
		"title": "Elsewhere",
		"hint": "Enter a ring. Keep your heading.",
		"rows": [
			"......#......",
			"......#......",
			"..##..#.B....",
			"......#......",
			"......####...",
			"......#......",
			".ooH.A#....E.",
			"......#......",
			"......#......"
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "R....D..."
	},
	{
		"title": "Crossroads",
		"hint": "Take a wide loop before coming back.",
		"rows": [
			"......#......",
			"......#......",
			".....E#......",
			"o.##..#......",
			"o.....#.B.k..",
			"o.....#......",
			"oooH.A#......",
			"......#..##..",
			"......#......"
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "R...D.L.U....."
	},
	{
		"title": "Connection",
		"hint": "Hit the switch. The gate stays open.",
		"rows": [
			".......#.....",
			".......#.....",
			"..S....#..E..",
			".......#.....",
			"...##..D.....",
			".......#.....",
			".ooH...#..#..",
			".......#.....",
			".......#....."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "ULU..R..D.R....U."
	},
	{
		"title": "Hold On",
		"hint": "Hold the plate with your tail.",
		"rows": [
			"........#....",
			"..#.....#....",
			"..#.....#..E.",
			".....##.#....",
			"....P...D....",
			".....##.#....",
			"oooH....#....",
			"........#....",
			"........#...."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "U.R.......U."
	},
	{
		"title": "Heavy Lifting",
		"hint": "Leave the stone on the plate.",
		"rows": [
			".........#...",
			".........#...",
			".........D...",
			"..##.....#...",
			".ooHb.P#.#...",
			"..##...#.#...",
			".........#.E.",
			".........#...",
			".........#..."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "R.U.R.....D..."
	},
	{
		"title": "Borrowed Time",
		"hint": "Mind your tail as the spikes rise.",
		"rows": [
			".......#.....",
			".......#.....",
			"..##...#.....",
			".......#.....",
			".ooH...T...E.",
			".......#.....",
			"..##...#.....",
			".......#.....",
			".......#....."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "UR..DR...."
	},
	{
		"title": "Clearing",
		"biome": "forest",
		"hint": "Eat all three fruits, then reach the exit.",
		"require_food": true,
		"rows": [
			"......#......",
			".##...#..##..",
			"....f........",
			"..#..##..#...",
			"..#...#.f#.E.",
			".....##..#...",
			"ooH.f........",
			"..##..#...##.",
			"......#......"
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "R.U...R...D...R..U.",
	},
	{
		"title": "Patrol",
		"biome": "forest",
		"hint": "Let the patrol pass before crossing.",
		"rows": [
			".....#.#.....",
			".....#.#.....",
			".....#.#.....",
			".....#.#.....",
			".ooH.......E.",
			".....#.#.....",
			".....#.#.....",
			".....#.#.....",
			".....#.#....."
		],
		"patrol": [
			Vector2i(6, 1), Vector2i(6, 2), Vector2i(6, 3), Vector2i(6, 4),
			Vector2i(6, 5), Vector2i(6, 6), Vector2i(6, 7), Vector2i(6, 6),
			Vector2i(6, 5), Vector2i(6, 4), Vector2i(6, 3), Vector2i(6, 2)
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "URDR......"
	},
	{
		"title": "Hollow",
		"biome": "forest",
		"hint": "Find both keys.",
		"rows": [
			"......#......",
			"...#..#..##..",
			"..k...#....E.",
			"...#..#.###..",
			".#.#A.#...#..",
			"...####.#.#..",
			"ooH...#.B..k.",
			"..###.#..##..",
			"......#......"
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "U...R.D.R..U...",
	},
	{
		"title": "Canopy",
		"biome": "forest",
		"hint": "Hit the switch. The gate stays open.",
		"rows": [
			".......#.....",
			".....S.#..##.",
			".##.#..#.....",
			"....#..#.##..",
			"ooH....D.....",
			"..###..#.#.#.",
			"....#..#.#...",
			"..#....#..fE.",
			".......#....."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "RU..R.D..R....D..R",
	},
	{
		"title": "Roots",
		"biome": "forest",
		"hint": "Leave the stone on the plate.",
		"rows": [
			"........#....",
			"..###...#....",
			"......f.D....",
			"...##.#.#.#..",
			"..#...#.#.#..",
			"..#.#...#.#..",
			"ooH.b.P.#..E.",
			"..###...#....",
			"........#...."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "R..U...R.....D...",
	},
	{
		"title": "Treetops",
		"biome": "forest",
		"hint": "Eat all three fruits, then reach the exit.",
		"require_food": true,
		"rows": [
			"....#...#....",
			".#..#.#.#..E.",
			"...A#B.f#.#..",
			"##..###.#.#..",
			"....#...#....",
			".##.#.#.###..",
			"ooHf#..C#F.f.",
			"....#...#....",
			"....#...#...."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "RU...R.D...R.U....",
	},
	{
		"title": "Two Places",
		"growth_food": true,
		"biome": "forest",
		"hint": "Grow to hold the plate across the gap.",
		"rows": [
			"......#...#..",
			"......#...#..",
			"..f...#...#..",
			"......#...#..",
			"...P.A#B..D..",
			"......#...#..",
			"ooH.f.#...#E.",
			"......#...#..",
			"......#...#.."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "R.U...L.D.R......D."
	},
	{
		"title": "Heartwood",
		"biome": "forest",
		"hint": "Power the gate and collect the key.",
		"rows": [
			".....#....#..",
			"..##.#.##.#..",
			"..S.A#....D..",
			"...###.#k.#..",
			".#...#.#..#..",
			".#.#.#....#..",
			"ooH..#B.bP#E.",
			"..##.#....#..",
			".....#....#.."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "U...R.R.U...R..D...",
	},
	{
		"title": "Pulse",
		"biome": "circuit",
		"hint": "Collect three charges and power the gate.",
		"require_food": true,
		"rows": [
			"........#....",
			"....S.f.#....",
			".###.#..#.##.",
			".....#..#....",
			"ooH.f#..D..#.",
			".....#..##.#.",
			"..####..##...",
			"........##fE.",
			"........#...."
		],
		"patrol": [
			Vector2i(7, 3), Vector2i(7, 4), Vector2i(7, 5), Vector2i(7, 6),
			Vector2i(7, 7), Vector2i(7, 8), Vector2i(7, 7), Vector2i(7, 6),
			Vector2i(7, 5), Vector2i(7, 4), Vector2i(7, 3), Vector2i(7, 2),
			Vector2i(7, 1), Vector2i(7, 0), Vector2i(7, 1), Vector2i(7, 2)
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "R.U..R.D..R...D..R",
	},
	{
		"title": "Relay",
		"biome": "circuit",
		"hint": "Find both keys.",
		"rows": [
			".....#...#...",
			"..kTA#.E.#...",
			"...#.#...####",
			".#.#.#.F.#.C.",
			".#.#.######T.",
			".#...#.#..#..",
			"ooH###.#B..k.",
			".....#.#.....",
			".....#......."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "U....R.R..U..U.",
	},
	{
		"title": "Loopback",
		"biome": "circuit",
		"hint": "Find the switch and bring the key back.",
		"rows": [
			"..#...#.#....",
			"..#.###.#....",
			".ED.F.#.B.S#.",
			"..#...#....#.",
			"##########T#.",
			"......#....#.",
			"ooH.A.#.C.k#.",
			"...####.#....",
			"......#.#...."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.LEFT,
		"solution": "R.R.D...L.L..",
	},
	{
		"title": "Parallel",
		"biome": "circuit",
		"hint": "Leave a stone on each plate.",
		"rows": [
			".........#...",
			".###...###.E.",
			".......bP#...",
			"..###T#..#...",
			"..###.#..D...",
			"......#.####.",
			"ooH.b.P.##...",
			"..#####.##...",
			".........#..."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "R..U...R.D.R...U..",
	},
	{
		"title": "Capacitor",
		"biome": "circuit",
		"hint": "Grow to hold the plate across the gap.",
		"growth_food": true,
		"rows": [
			"..........#..",
			".##...#...#..",
			".##.S.#.#.#E.",
			".##.f.#.#.#..",
			".###..#...#..",
			"...#.P....D..",
			"ooH.f.#.#####",
			"......#...#..",
			"......#...#.."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "R.U...RD..R.....U..",
	},
	{
		"title": "Counterweight",
		"biome": "circuit",
		"hint": "Use the switch and hold both plates.",
		"rows": [
			"..........#..",
			"..........#..",
			"...bP...S.#..",
			".....##...#..",
			"..........D..",
			"...##.....#..",
			".ooH.b.P..#E.",
			"..........#..",
			"..........#.."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "R..U.L...U.RUR....D..R..D."
	},
	{
		"title": "Overdrive",
		"biome": "circuit",
		"hint": "Power the gate and collect the key.",
		"rows": [
			".......#..#..",
			".###..##..###",
			"...A.T##T.D..",
			".####S##k##..",
			".####.##.##..",
			".......#.##..",
			"ooH.b.P#B##E.",
			"..####.#.##..",
			".......#..#.."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "R..U...L.U...R..D...",
	},
	{
		"title": "Synapse",
		"biome": "circuit",
		"hint": "Find the switch and bring the key back.",
		"rows": [
			"......#......",
			".E....#......",
			"......#......",
			"###D###.B..S.",
			"###T###......",
			"......#..#...",
			"ooH.A.#.k....",
			"......#......",
			"......#......"
		],
		"patrol": [
			Vector2i(10, 0), Vector2i(10, 1), Vector2i(10, 2), Vector2i(10, 3),
			Vector2i(10, 4), Vector2i(10, 5), Vector2i(10, 6), Vector2i(10, 7),
			Vector2i(10, 8), Vector2i(10, 7), Vector2i(10, 6), Vector2i(10, 5),
			Vector2i(10, 4), Vector2i(10, 3), Vector2i(10, 2), Vector2i(10, 1)
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.LEFT,
		"solution": "R.....D..L...U..LU....L."
	},
]


static func all(biome := "") -> Array:
	var levels := DATA.duplicate(true)
	if biome.is_empty():
		return levels
	return levels.filter(func(level): return level.get("biome", "default") == biome)
