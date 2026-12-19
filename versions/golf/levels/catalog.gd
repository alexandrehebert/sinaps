extends RefCounted

# Routes start on tick one. A dot lets the snake continue forward.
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
		"title": "Patrol",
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
		"title": "Two Places",
		"fruit_start": 3,
		"growth_food": true,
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
		"title": "Counterweight",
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
		"title": "Synapse",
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


static func all() -> Array:
	return DATA.duplicate(true)
