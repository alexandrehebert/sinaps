extends RefCounted

# Routes start on tick one. A dot lets the snake continue forward.
const CAMPAIGNS := {"default": "Origins", "forest": "Forest", "circuit": "Circuit", "reef": "Reef", "glacier": "Glacier"}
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
			"..##..#.B.>..",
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
			"..S.~..#..E..",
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
			".......>.D...",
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
			".ooH...T.~.E.",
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
		"hint": "Enter in the arrow’s direction.",
		"require_food": true,
		"rows": [
			"......#......",
			".##...#..##..",
			"....f........",
			"..#..##..#...",
			"..#.^.#.f#.E.",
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
		"hint": "The bridge only holds once.",
		"rows": [
			"......#......",
			"...#..#..##..",
			"..k...#....E.",
			"...#..#.###..",
			".#.#A.#...#..",
			"...####.#.#..",
			"ooH...#.B.~k.",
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
		"fruit_start": 3,
		"rows": [
			".......#.....",
			".....S.#..##.",
			".##.#..#.....",
			"....#v.#.##..",
			"ooH....D.~...",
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
		"fruit_start": 4,
		"rows": [
			"........#....",
			"..###...#....",
			"......f>D....",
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
		"hint": "Shield fruit disables all spikes.",
		"require_food": true,
		"rows": [
			"....#...#....",
			".#..#.#.#..E.",
			"...A#B.!#.#..",
			"##..###.#.#..",
			"....#...#....",
			".##.#.#T###..",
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
		"fruit_start": 5,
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
			"..~###.#k.#..",
			".#...#.#..#v.",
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
		"hint": "Shield fruit disables all spikes.",
		"require_food": true,
		"rows": [
			"........#....",
			"....S.!.#....",
			".###.#..#.##.",
			".....#..#....",
			"ooH.f#..D..#.",
			".....#..##.#.",
			"..####..##T..",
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
			".#^#.#.F.#.C.",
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
			"......#...~#.",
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
			"..###.#..D>..",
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
		"fruit_start": 3,
		"rows": [
			"..........#..",
			".##...#...#..",
			".##.S.#.#.#E.",
			".##.f.#.#.#..",
			".###.v#...#..",
			"...#.P..~.D..",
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
			"......~...#..",
			"...bP...S.#..",
			".....##...#..",
			"....<.....D..",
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
			".####~##.##..",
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
			"###D###.B.>S.",
			"###T###......",
			"......#..#...",
			"ooH.A.#.k~...",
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
	{
		"title": "Lagoon",
		"biome": "reef",
		"hint": "Shield fruit disables all spikes.",
		"rows": [
			".....#.......",
			".!...#..B..f.",
			"...#.#.###...",
			"##.#T#...#...",
			"...#A###.#S##",
			"...#.....#...",
			"ooH###f.v##D#",
			".....#..k#...",
			".....#...#.E."
		],
		"require_food": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "U...LUR..D..L.D.R.D...L.U.L.UR..D.LD.RD.."
	},
	{
		"title": "Current",
		"biome": "reef",
		"hint": "Mind your tail as the spikes rise.",
		"rows": [
			".....#...#...",
			".k~.^#B..D.E.",
			".##..#...####",
			"....S##.#####",
			"##T###..#....",
			".....#.##..#.",
			"ooH..#...#..k",
			"..##.###.#...",
			".....A......."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "R.UL.U.R.U..L...DR..D.LD..R.D.R.DLUR......U.L.D.L....DR.UR.."
	},
	{
		"title": "Coral",
		"biome": "reef",
		"hint": "Leave the stone on the plate.",
		"fruit_start": 3,
		"rows": [
			".....#.....#.",
			".ooH.#.B.S.DE",
			".....#.....#.",
			"##.##########",
			"...b.P#......",
			".^.#..#.###..",
			"..~#..#...#..",
			".k.#A.#.f....",
			"...#........."
		],
		"require_food": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "DLD....LU..R..D.RD.R..ULDL..UR...."
	},
	{
		"title": "Atoll",
		"biome": "reef",
		"hint": "Find both keys.",
		"fruit_start": 4,
		"rows": [
			"...>.....#...",
			".k.#..f....k.",
			"...A.....B...",
			"########.####",
			"....#..#.~..S",
			".E..D..#..#..",
			"....#..#....C",
			"#####..######",
			"ooH..>F......"
		],
		"require_food": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.LEFT,
		"solution": "R...U.L...U..R..DL...U.R....D.R.D...R...U..L...."
	},
	{
		"title": "Undertow",
		"biome": "reef",
		"hint": "Grow to hold the plate across the gap.",
		"fruit_start": 5,
		"rows": [
			".......#.....",
			".f###..#.k.E.",
			"..#....###D##",
			"^.#.##.#.....",
			".~#..f.#..B..",
			"..##.#.######",
			"ooH..#...P.A.",
			".##..#...#...",
			".....#.S.#..."
		],
		"require_food": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "R.DLUL..U....RD....R..U.R.D...R.U.R..U..LUR.D"
	},
	{
		"title": "Tidepool",
		"biome": "reef",
		"hint": "Leave a stone on each plate.",
		"rows": [
			"......#.~....",
			".k.#..#.A.>S.",
			"...#..#..##..",
			"##.#..##.####",
			"...b.P#..###E",
			"...#..#.####D",
			"ooH#B.#.b.P..",
			"...#..#..#...",
			"......#..#..."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "U....LDRD.R.D.R..UL...D.RD.LD.R..DR.ULDRU.."
	},
	{
		"title": "Breaker",
		"biome": "reef",
		"hint": "Find the switch and bring the key back.",
		"rows": [
			".....#....~..",
			".E...#...S.#k",
			".....#.###...",
			"###D##..B....",
			".....#####.##",
			".###.#.......",
			"...#.#.T.>.C.",
			"ooH#A#.##..#.",
			".....#F....#."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.LEFT,
		"solution": "DR.UR...U..L..DRD....RU.R...U..L.U..LU..L."
	},
	{
		"title": "Maelstrom",
		"biome": "reef",
		"hint": "Use the switch and hold both plates.",
		"fruit_start": 2,
		"rows": [
			"....#....#...",
			".S..#B.k.#.E.",
			".##.#....##D#",
			"~.#A###v##...",
			"..#.#...#..F.",
			"..#.#.b.P.###",
			"ooH.#.#......",
			".b..#.#.##.C.",
			".P..#...#..f."
		],
		"require_food": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "RDLULDLU.....R..D.R.D..L.DR.DR..D.RU..."
	},
	{
		"title": "Snowfall",
		"biome": "glacier",
		"hint": "Shield fruit disables all spikes.",
		"rows": [
			"....#...#....",
			".f..A.S.#..E.",
			".##~#...###D#",
			"....#####...#",
			"###T#B..#.#.#",
			"....#..!..#..",
			"ooH.#.#####T.",
			"....#k..#..f.",
			"....#...#...."
		],
		"require_food": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "RDLU.RU....L.DR..D...RULU..R.DLULDR...U.R.D...RU.LU..."
	},
	{
		"title": "Fissure",
		"biome": "glacier",
		"hint": "Find both keys.",
		"fruit_start": 3,
		"rows": [
			"....#.....#..",
			".k..#..B..#.E",
			"..#.#.###.#D#",
			"..#.#...#..f.",
			"..#A#^#.#.###",
			"..#...#.##...",
			"ooH.~.#.#.S.k",
			".##...#C#..##",
			"......#.#..F."
		],
		"require_food": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "R..U..R.D...LU..R.DL.D.RU...L.U.R.U...L.DR.D..R.D.R.U.R"
	},
	{
		"title": "Iceberg",
		"biome": "glacier",
		"hint": "Leave a stone on each plate.",
		"fruit_start": 4,
		"rows": [
			".....#...#...",
			"..S..#.B.#.k.",
			"...~.#.~.#...",
			"..b.P#...#..A",
			"..#..#.f.##.#",
			"ooH..>...#...",
			".b#..###D#.##",
			".P#...##.#...",
			"..#..##.E#..."
		],
		"require_food": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "RU...L.D....LU..R..D.R...U.....LD.R.D......"
	},
	{
		"title": "Drift",
		"biome": "glacier",
		"hint": "Grow to hold the plate across the gap.",
		"fruit_start": 5,
		"rows": [
			"....#..#.....",
			".S..#..#..k.E",
			".##^#..###D##",
			"..#.#..#.....",
			"~.#.#.C#..F..",
			"ooH.#..######",
			".##.#..P.A...",
			".f.>B..#....f",
			"....#..#....."
		],
		"require_food": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "RU...L..D.....R......DL...UL.U....R."
	},
	{
		"title": "Aurora",
		"biome": "glacier",
		"hint": "Power the gate and collect the key.",
		"rows": [
			".....#..#....",
			".S<..#B.#C.k.",
			".###.#..#..#.",
			"....A##.##...",
			"##T###...#...",
			".....#.b.P.#.",
			"ooH..#.#~..#.",
			"###D##.#..F.!",
			".E...#.....#."
		],
		"require_food": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.LEFT,
		"solution": "R.UL.U.R..D..RD...R.UR.UL.DR.U..L.DL.UL.DR.ULU..LU.L...D.R.D..RD.L."
	},
	{
		"title": "Crevasse",
		"biome": "glacier",
		"hint": "Mind your tail as the spikes rise.",
		"rows": [
			"....#.#...~..",
			".E..D.#..S..k",
			"....#.#.####.",
			"#####F#..!.#.",
			"...A###.##.#.",
			".##.#B..#..#.",
			"ooH.#.#.#.b.P",
			"..#...#v#.#..",
			"..T..C#...#.."
		],
		"require_food": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.LEFT,
		"solution": "RU.R.D..R.U.R.D.RULULU..L..U..R....DL....D...L.D.L.D.R...U.L..."
	},
	{
		"title": "Summit",
		"biome": "glacier",
		"hint": "Use the switch and hold both plates.",
		"fruit_start": 2,
		"rows": [
			".....#.......",
			".S...#B....~k",
			"....##..b.P#.",
			"#T#.A#.##..#.",
			"....##.#C<...",
			"ooH#.#.###.##",
			".b#..#...#.#E",
			".P...#.f.F.#D",
			"..#..#....~.."
		],
		"require_food": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "UL.DRDLUR.ULU..R.D.R.DR.UR..D..L.....DR....U."
	},
	{
		"title": "Whiteout",
		"biome": "glacier",
		"hint": "Find the switch and bring the key back.",
		"rows": [
			".....#...#...",
			".E...#B..#!.S",
			"#D####.#.#.#.",
			"...#A#.#...#.",
			".#~#T###.###C",
			".#.#.#...#...",
			"ooH..#.b.P.#.",
			"..#..#.#...#k",
			".....#.#...#F"
		],
		"require_food": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "RDRU....R.D......R.U.R.D...L.DL.UL.DR.U..R.U..R.DL.D.L.U.L.D..L.U..LU."
	},
]


static func all(biome := "") -> Array:
	var levels := DATA.duplicate(true)
	if biome.is_empty():
		return levels
	return levels.filter(func(level): return level.get("biome", "default") == biome)
