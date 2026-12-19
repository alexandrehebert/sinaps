extends RefCounted

# Routes start on tick one. A dot lets the snake continue forward.
const CAMPAIGNS := {"default": "Origins", "forest": "Forest", "circuit": "Circuit", "reef": "Reef", "glacier": "Glacier", "volcano": "Volcano"}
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
		"title": "Appetite",
		"hint": "Eat all three fruits, then reach the exit.",
		"rows": [
			".............",
			".............",
			".ooH.f.f.....",
			".............",
			".........##..",
			"....###......",
			"...E...f.....",
			".............",
			"............."
		],
		"require_food": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.LEFT,
		"solution": "R...D...L..."
	},
	{
		"title": "Orchard",
		"hint": "Eat all three fruits, then reach the exit.",
		"rows": [
			".............",
			".............",
			"...f..f...#..",
			"..........#..",
			"....####.....",
			".............",
			".ooH....f..E.",
			"#............",
			"............."
		],
		"require_food": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "U...R....D...R.."
	},
	{
		"title": "Lock & Key",
		"hint": "Find the key to unlock the exit.",
		"rows": [
			".............",
			"......#......",
			"...k..#...E..",
			"......#......",
			"..#...#......",
			"..#..........",
			".ooH..#......",
			"......#..##..",
			"............."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "U...R.D..R....U.."
	},
	{
		"title": "Detour",
		"hint": "Find the key to unlock the exit.",
		"rows": [
			".......#.....",
			".............",
			"..k......#...",
			"....#...#....",
			"....#...#....",
			"....##..#....",
			".ooH......E..",
			".............",
			"............."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "R...U...L....UR.......D...."
	},
	{
		"title": "Cache",
		"hint": "Find the key to unlock the exit.",
		"rows": [
			".............",
			".....#...#...",
			".......k.#.E.",
			".....#...#...",
			".....#...#...",
			".....#...#...",
			".ooH.#.......",
			".............",
			"............."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "U...R...D....R...U...."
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
		"title": "Shortcut",
		"hint": "Enter a ring. Keep your heading.",
		"rows": [
			"......#......",
			"......#B....#",
			"...A..#......",
			"......#.##...",
			"......#.....#",
			"......#....E#",
			".ooH..#......",
			"......#......",
			"......#......"
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "U...R..D...R"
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
		"title": "Contact",
		"hint": "Hit the switch. The gate stays open.",
		"rows": [
			"........#....",
			"........#....",
			"........#....",
			"....#...D..E.",
			"....#...#....",
			"....#...###..",
			".ooH..S.#....",
			"........#....",
			"........#...."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "R..U..R...."
	},
	{
		"title": "Latch",
		"hint": "Power the gate and collect the key.",
		"rows": [
			".........#...",
			".........#...",
			"...S.....#.E.",
			".........#...",
			".....##..#...",
			".......k.D...",
			".ooH.....#.#.",
			".........#...",
			".........#..."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "U...R...D..R...U.."
	},
	{
		"title": "Departure",
		"hint": "Power the gate and collect the key.",
		"rows": [
			"......#....#.",
			"......#.B..#.",
			"....#A#....#E",
			"....#.#..#.#.",
			"......#....#.",
			"......#...kD.",
			"ooH..S#....#.",
			"......#....#.",
			"......#....#."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "R..U...R.D...R.U.."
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
		"title": "Hold On",
		"biome": "forest",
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
		"title": "Anchor",
		"biome": "forest",
		"hint": "Hold the plate with your tail.",
		"rows": [
			".............",
			"..........E..",
			"#######D#####",
			"....##...##..",
			".............",
			".......P.....",
			".ooH.........",
			".............",
			"............."
		],
		"vertical_gate": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "R...U....R.."
	},
	{
		"title": "Heavy Lifting",
		"biome": "forest",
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
		"title": "Roots",
		"biome": "forest",
		"hint": "Leave the stone on the plate.",
		"rows": [
			"........#....",
			"..###...#....",
			".......>D....",
			"...##.#.#.#..",
			"..#..-#.#.#..",
			"..#.#...#.#..",
			"ooH.b.P.#..E.",
			"o.###...#....",
			"o.......#...."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "R..U...R.....D...",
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
			".ooH.-.....E.",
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
		"title": "Footbridge",
		"biome": "forest",
		"hint": "The bridge only holds once.",
		"rows": [
			".......#.....",
			".......#.....",
			".......#.....",
			"...k...~.....",
			".....###.....",
			".......#.#...",
			".ooH...#...E.",
			".......#.....",
			".......#....."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "U..R......D..R"
	},
	{
		"title": "Hollow",
		"biome": "forest",
		"hint": "The bridge only holds once.",
		"rows": [
			"......#......",
			"...#..#..##..",
			"..k-..#....E.",
			"...#..#.###..",
			".#.#A.#...#..",
			"...####.#.#..",
			"ooH...#.B.~..",
			"o.###.#..##..",
			"o.....#......"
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
			"...-.S.#..##.",
			".##.#..#.....",
			"....#v.#.##..",
			"ooH....D.~...",
			"o.###..#.#.#.",
			"o...#..#.#...",
			"..#....#...E.",
			".......#....."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "RU..R.D..R....D..R",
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
		"title": "Treetops",
		"biome": "forest",
		"hint": "Shield fruit disables all spikes.",
		"require_food": true,
		"rows": [
			"....#...#....",
			".#..#.#.#..E.",
			"...A#B.!#.#..",
			"##..###.#.#..",
			"...-#...#....",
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
			"ooH..#B-bP#E.",
			"o.##.#....#..",
			"o....#....#.."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "U...R.R.U...R..D...",
	},
	{
		"title": "Pulse",
		"biome": "circuit",
		"hint": "Cross the switch to turn off the beam.",
		"rows": [
			".......Y#....",
			"....S...#....",
			".###.#..#.##.",
			".....#..#....",
			"ooH..#..D..E.",
			".....#..##.#.",
			"..####..##...",
			"........##...",
			"........#...."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "R.U..R.D..R....",
	},
	{
		"title": "Voltage",
		"biome": "circuit",
		"hint": "Cross the switch to turn off the beam.",
		"rows": [
			"........#Y...",
			"........#....",
			"....#.S.D....",
			"....#...#....",
			"....#...#....",
			".......#...E.",
			".ooH....#....",
			"........#....",
			"........#...."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "R..U...R....D.."
	},
	{
		"title": "Connection",
		"biome": "circuit",
		"hint": "Open the gate before time runs out.",
		"rows": [
			".......#.....",
			".......#.....",
			"..S.~t.#..E..",
			".......#.....",
			"...##..D.....",
			".......#.....",
			".ooH...#..#..",
			".......#.....",
			".......#....."
		],
		"timer_moves": 6,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "ULU..R..D.R....U."
	},
	{
		"title": "Deadline",
		"biome": "circuit",
		"hint": "Open the gate before time runs out.",
		"rows": [
			".........#...",
			".........#...",
			".........#...",
			".........D...",
			"...##.t..#...",
			".......###...",
			".ooH.....#.E.",
			".........#...",
			".........#..."
		],
		"timer_moves": 7,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "R..U..R....D.."
	},
	{
		"title": "Borrowed Time",
		"biome": "circuit",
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
		"title": "Relay",
		"biome": "circuit",
		"hint": "Find the key to unlock the exit.",
		"rows": [
			".....#...#...",
			"...TA#.E.#...",
			"X..#.#...####",
			".#^#.#.F.#.C.",
			".#.#.######T.",
			".#...#.#..#..",
			"ooH###.#B..k.",
			".....#.#.....",
			".....#......."
		],
		"pulse": true,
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
			"ooH.A.#XC.k#.",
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
			".###...#Y#.E.",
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
			".##.f.#Y#.#..",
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
			".....##Y..#..",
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
			".###..##.Y###",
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
			"###T###X.....",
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
		"pulse": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.LEFT,
		"solution": "R.....D..L...U..LU....L."
	},
	{
		"title": "Lagoon",
		"biome": "reef",
		"hint": "Currents carry you and stones at 1.5× speed along the arrows.",
		"rows": [
			".....#.......",
			".....#..###..",
			"...#.#.....E.",
			".....#...##..",
			"....rr.k.....",
			"..#.u#...##..",
			"ooH.u#.......",
			".....#..#....",
			".....#......."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "R......U.R..."
	},
	{
		"title": "Riptide",
		"biome": "reef",
		"hint": "Currents carry you and stones at 1.5× speed along the arrows.",
		"rows": [
			".......#.....",
			".......#.....",
			".......#..kE.",
			"....#..#.....",
			"....#..#.....",
			".......#.....",
			".ooH.rrrr....",
			".......#.....",
			".......#....."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "R......U...R"
	},
	{
		"title": "Current",
		"biome": "reef",
		"hint": "Hit the switch. The gate stays open.",
		"rows": [
			".....#...#...",
			".....#...#...",
			"....Srrrd#...",
			"...#.#..d#...",
			".....##.d#...",
			"...#.#...#...",
			"ooH..#...D.E.",
			".....#...#...",
			".....#...#..."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "U...R.....D...R.."
	},
	{
		"title": "Estuary",
		"biome": "reef",
		"hint": "Hit the switch. The gate stays open.",
		"rows": [
			"........#....",
			"........#....",
			"...rrr.SD....",
			"...u....#....",
			"...u.####....",
			"........#....",
			".ooH....#.rE.",
			"........#....",
			"........#...."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "U...R......D...R"
	},
	{
		"title": "Drifter",
		"biome": "reef",
		"hint": "Leave the stone on the plate.",
		"rows": [
			".........#...",
			".........#...",
			".......###...",
			".........D...",
			"..#......#...",
			".........#...",
			".ooHbrrP.#.E.",
			".........#...",
			".........#..."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "RU..R......D.."
	},
	{
		"title": "Coral",
		"biome": "reef",
		"hint": "Leave the stone on the plate.",
		"rows": [
			".....#.....#.",
			".ooH.#.B.S.DE",
			"..dl.#.....#.",
			"##d##########",
			"...brP#......",
			".^..d.#.###..",
			"..~.rd#...#..",
			"...#Ad#......",
			"...#........."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "D......LU..R.DR....LUR...."
	},
	{
		"title": "Whirlpool",
		"biome": "reef",
		"hint": "Find the key to unlock the exit.",
		"rows": [
			"......#......",
			"......#B....E",
			"ooH..A#d..u..",
			"......#d.#...",
			"......#......",
			"......#krr...",
			"......#......",
			"......#......",
			"......#......"
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "R..D...R..U...R."
	},
	{
		"title": "Undertow",
		"biome": "reef",
		"hint": "Grow to hold the plate across the gap.",
		"fruit_start": 5,
		"rows": [
			".......#.....",
			".f###..#...E.",
			"..#....###D##",
			"^.#.##.#.....",
			".~#...d#..B..",
			"..##.#d######",
			"ooH..#d.rP.A.",
			".##..#d.u#...",
			".....#rSu#..."
		],
		"growth_food": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "R.DLUL..U....RD....R..U.R............U..R"
	},
	{
		"title": "Atoll",
		"biome": "reef",
		"hint": "Find the key to unlock the exit.",
		"rows": [
			"...>.....#...",
			".k.#.........",
			"...A.....B...",
			"########.####",
			"....#..#.~..S",
			".E..Dll#d.#..",
			"....#.u#rrr.C",
			"#####.u######",
			"ooH..>F......"
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.LEFT,
		"solution": "R...U.L...U..R.DL..U.R....D.R.D.......U......."
	},
	{
		"title": "Tidepool",
		"biome": "reef",
		"hint": "Leave a stone on each plate.",
		"rows": [
			"......#d~lll.",
			"...#..#dA.>S.",
			"...#..#rd##..",
			"##.#..##d####",
			"...b.P#..###E",
			"...#..#.####D",
			"ooH#B.#.b.P..",
			"...#..#..#...",
			"......#..#..."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "U....LDRD.R.D.R..U.........LD.R..DR.ULDRU.."
	},
	{
		"title": "Breaker",
		"biome": "reef",
		"hint": "Find the switch and bring the key back.",
		"rows": [
			".....#....~..",
			".E...#...S.#k",
			".....#.###..u",
			"###D##..B..ru",
			"...ul#####.##",
			".###u#.......",
			"...#u#.T.>.C.",
			"ooH#A#.##..#.",
			".....#F....#."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.LEFT,
		"solution": "DR.UR......L..DRD....RU.R...U..L.U......L."
	},
	{
		"title": "Maelstrom",
		"biome": "reef",
		"hint": "Use the switch and hold both plates.",
		"rows": [
			"....#....#...",
			".S..#B...#.E.",
			".##.#....##D#",
			"~.#A###v##.u.",
			"..#.#...#..F.",
			"..#.#.b.P.###",
			"ooHd#.#rrrd..",
			".b.l#.#.##dC.",
			".P..#...#...."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "R..ULDLU.....R..D.R.D..L.DR.D.....RU..."
	},
	{
		"title": "Snowfall",
		"biome": "glacier",
		"hint": "You and stones slide straight. Queue a turn for the far side.",
		"rows": [
			"......#......",
			"....#.#......",
			"......#....E.",
			"....#.##.i.#.",
			"....#.#..i...",
			"......#..i.#.",
			"ooH.iiiiik...",
			"......#..##..",
			"......#......"
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "R......U...R."
	},
	{
		"title": "Frost",
		"biome": "glacier",
		"hint": "You and stones slide straight. Queue a turn for the far side.",
		"rows": [
			".......#.....",
			".......#.....",
			"....iii.k....",
			".......#..i..",
			"...i.###..i..",
			"...i...#.....",
			".ooH...#...E.",
			".......#.....",
			".......#....."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "U...R......D...R"
	},
	{
		"title": "Fissure",
		"biome": "glacier",
		"hint": "Hit the switch. The gate stays open.",
		"rows": [
			".....#...#...",
			".....#...#...",
			"..SiiA#..#...",
			"...#.#Bi.#...",
			".....#..i#...",
			"...#.#..i#...",
			"ooH..#...D.E.",
			".....#...#...",
			".....#...#..."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "U...R....D..R.."
	},
	{
		"title": "Skater",
		"biome": "glacier",
		"hint": "Leave the stone on the plate.",
		"rows": [
			".........#...",
			".........#...",
			".ooHbiiP.#E..",
			".........#...",
			"..#......#...",
			"......##.#...",
			".........D...",
			".........#...",
			".........#..."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "RD...R.....U..."
	},
	{
		"title": "Iceberg",
		"biome": "glacier",
		"hint": "Leave a stone on each plate.",
		"rows": [
			"..........#..",
			"........iiD..",
			".....i....#..",
			".#....i...#..",
			"......i...#..",
			"..#....biP#..",
			"ooH.biiP..#E.",
			"..........#..",
			"..........#.."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "R.U...R.D..RU...R...D...."
	},
	{
		"title": "Cold Snap",
		"biome": "glacier",
		"hint": "Power the gate and collect the key.",
		"rows": [
			".........#...",
			".........#...",
			"....ii.S.#...",
			"...i...i.#.E.",
			".....#.i.#...",
			".........#...",
			".ooH...k.D...",
			".........#...",
			".........#..."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "U...R...D...R...U.."
	},
	{
		"title": "Aurora",
		"biome": "glacier",
		"hint": "Power the gate and collect the key.",
		"rows": [
			".S.iiii..#...",
			"..##..#.i#...",
			".k~i..#.i#...",
			".#..i.#.i#...",
			"....i.#.i#...",
			"..#.i.#.i#...",
			"ooH.biiP.D.E.",
			"......#..#...",
			"......#..#..."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "R.U...L..U.R......D.....R.."
	},
	{
		"title": "Snowbridge",
		"biome": "glacier",
		"hint": "The bridge only holds once.",
		"rows": [
			".........#...",
			".........#...",
			".......k.~...",
			".........#...",
			".......i..#..",
			".......i.#...",
			".ooHii...#.E.",
			".........#...",
			".........#..."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "R...U...R...D..."
	},
	{
		"title": "Crevasse",
		"biome": "glacier",
		"hint": "Shield fruit disables all spikes.",
		"rows": [
			".....#.......",
			".....#..#.E..",
			"..!.~A#...##i",
			"...#.#Bii.##i",
			".....###.i#.i",
			"...#.#...T#.i",
			"ooH..#.i###.i",
			".....#.i...#i",
			".....#..iii.k"
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.LEFT,
		"solution": "U...R.....D.L.D..R....U......L."
	},
	{
		"title": "Drift",
		"biome": "glacier",
		"hint": "Grow to hold the plate across the gap.",
		"fruit_start": 5,
		"rows": [
			"....#..#.....",
			".S..#..#....E",
			".##^#..###D##",
			"..#i#..#..i..",
			"~.#i#.C#..F..",
			"ooH.#..######",
			".##.#..P.A...",
			".f.>B..#.iiif",
			"....#..#....."
		],
		"growth_food": true,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "RU...L..D.....R......DL...UL.U....R."
	},
	{
		"title": "Summit",
		"biome": "glacier",
		"hint": "Use the switch and hold both plates.",
		"rows": [
			".....#.......",
			".S...#B....~.",
			"....##..b.P#i",
			"#T#.A#.##..#i",
			"....##.#C<ii.",
			"ooH#.#.###.##",
			".b#..#...#.#E",
			".P...#...F.#D",
			"..#..#....~i."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "UL.DRDLUR.ULU..R.D.R.DR.UR..D..L.....DR....U."
	},
	{
		"title": "Whiteout",
		"biome": "glacier",
		"hint": "Find the switch and bring the key back.",
		"rows": [
			".....#.i.#...",
			".E...#B..#!.S",
			"#D####.#i#i#.",
			"...#A#.#...#.",
			".#~#T###.####",
			".#.#.#...#...",
			"ooH..#.b.P.#.",
			"..#..#.#.ik#.",
			".....#.#...##"
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "RDRU....R.D......R.UL.UL.DR.U..R.U..R.DL.D.L.U.L.D..L.U..LU."
	},
	{
		"title": "Embers",
		"biome": "volcano",
		"hint": "Push a stone into lava. That tile stays safe until you retry.",
		"rows": [
			".......L.....",
			".......L.....",
			".......L.....",
			".......L.#.E.",
			"...##..L.....",
			".......L.....",
			".ooH..bL.....",
			".......L.....",
			".......L....."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.UP,
		"solution": "R.......U.."
	},
	{
		"title": "Afterglow",
		"biome": "volcano",
		"hint": "Find the key to unlock the exit.",
		"rows": [
			".......L.....",
			".......L.....",
			"...k..bL.....",
			".......L.....",
			"....##.L.....",
			".......L.#...",
			".ooH...L...E.",
			".......L.....",
			".......L....."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "U...R......D...R"
	},
	{
		"title": "Rockfall",
		"biome": "volcano",
		"hint": "Cross behind the rolling boulder.",
		"rows": [
			"......O......",
			".............",
			"..........kE.",
			"....##.LL....",
			".........#...",
			".............",
			".ooH.........",
			".............",
			"............."
		],
		"rock_offset": 7,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "R......U...R"
	},
	{
		"title": "Cinder Run",
		"biome": "volcano",
		"hint": "Cross behind the rolling boulder.",
		"rows": [
			"##...O..#L.##",
			"#.......#L..#",
			"..##....#L#..",
			"..LL....bL...",
			"#.LL..#.#L#..",
			"##....#.#L#..",
			"ooH....k#L#E.",
			"........#L#..",
			"###....##L###"
		],
		"rock_offset": 7,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "R....U..R...D.."
	},
	{
		"title": "Quarter Turn",
		"biome": "volcano",
		"hint": "Turn the handle toward the target ring.",
		"rows": [
			"...LL...#....",
			"....L...#....",
			"..#.....D....",
			"......#.#.#..",
			"ooH@+...#.#..",
			"...h....#....",
			".#...LL.#..E.",
			".....LL.#....",
			"..##....#...."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "DR....U..R...D..."
	},
	{
		"title": "Flywheel",
		"biome": "volcano",
		"hint": "Turn the handle toward the target ring.",
		"rows": [
			"........#....",
			"........#....",
			"...+....D....",
			"...@h...#....",
			"......###....",
			"........#....",
			".ooH....#..E.",
			"........#....",
			"........#...."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "RU...R......D..."
	},
	{
		"title": "Blowhole",
		"biome": "volcano",
		"hint": "Clear the vent before it erupts.",
		"rows": [
			"..LL....#....",
			"..LL....#....",
			"....#.~.D....",
			"..#.#..##.#..",
			"..###...#.#..",
			"...###..#.#..",
			"ooH.Vb.P#..E.",
			"....LL..#....",
			"..##LL..#...."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "R...U...R....D..."
	},
	{
		"title": "Basalt",
		"biome": "volcano",
		"hint": "Cross the crumbling rock and turn the wheel.",
		"rows": [
			"..LL...L...#...",
			".......L..S#...",
			".##....L...#...",
			"....#..L...#...",
			"ooH@+..L...#...",
			"...h.~bL...#...",
			"..##...L...D..E",
			".......L...#...",
			"...LL..L...#..."
		],
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "DR......U...RD....R..."
	},
	{
		"title": "Firebreak",
		"vertical_gate": true,
		"biome": "volcano",
		"hint": "Push the stone onto the plate.",
		"rows": [
			"LL....O..~.OL.#",
			"#L#.k...#.v.L##",
			"#L#.~S..##V..##",
			"##.............",
			"LL..V..LL.t..#.",
			"L.#............",
			".....#.L#....#.",
			"ooH.bP.L##..##.",
			"###.#L.L.#..###",
			"L.###L...#..#.#",
			"L##.##..#ED.#.#"
		],
		"rock_offset": 2,
		"timer_moves": 9,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.LEFT,
		"solution": "R.ULU.....R.DLD...RU..RDRU..R..D..RDLD.....L"
	},
	{
		"title": "Magma Flow",
		"vertical_gate": true,
		"biome": "volcano",
		"hint": "Open the gate before time runs out.",
		"rows": [
			"^.V##OLL##O#DE#",
			".#......#..#.##",
			"..~.#.#.#..LLLL",
			"###.#.#.##..b##",
			"LL#.#....t.....",
			".##............",
			"ooH........S.#.",
			"##.h...bP#.##L.",
			"LL#@+...##.#.L.",
			".L#.#.L.....##V",
			"#.LLL.L......k~"
		],
		"rock_offset": 1,
		"timer_moves": 10,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.RIGHT,
		"solution": "DR....D..R......U.....LDLDL...ULDL...U...L..U.R.DR....D..R....U...R"
	},
	{
		"title": "Caldera",
		"vertical_gate": true,
		"biome": "volcano",
		"hint": "Turn both wheels to power the gate.",
		"rows": [
			".~bPO@+.#O#..#.",
			".#...hV...#.##.",
			"...........##LL",
			"ooH.......L..t.",
			"......h.S.L#..#",
			".....+@LL.L#...",
			"k##.....#.LL.#.",
			".....#..#.L....",
			".#.#.#....V..#.",
			"##~...#...##.#D",
			"##...>..#..#.#E"
		],
		"rock_offset": 0,
		"timer_moves": 10,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "R.....UL.......U.R.DR......D..L........D..R.D..R....U.R....U....RD.RD...."
	},
	{
		"title": "Inferno",
		"vertical_gate": true,
		"biome": "volcano",
		"hint": "Turn both wheels to power the gate.",
		"rows": [
			"##...O..#.O##.#",
			"..VL..##.#.LL##",
			"..#b...S...#.#.",
			"###.........L.#",
			"##.~#...~...L##",
			"ooH.#....V.v...",
			"+@..#.#......#.",
			".h..#.L..#.....",
			"....+.L......bL",
			"...h@.#k......D",
			"...bP.####.t##E"
		],
		"rock_offset": 1,
		"timer_moves": 9,
		"dir": Vector2i.RIGHT,
		"exit_dir": Vector2i.DOWN,
		"solution": "D.L.D..RU.RD.RU........LUR.D.R.....DL..D.....RU....R..DL.DR..UR.D.L...D..RU.R..D."
	},
]


static func all(biome := "") -> Array:
	var levels := DATA.duplicate(true)
	if biome.is_empty():
		return levels
	return levels.filter(func(level): return level.get("biome", "default") == biome)
