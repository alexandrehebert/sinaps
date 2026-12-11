extends RefCounted
## Gameplay configuration shared by the Forest scenes and their diagnostic shell.

const Flow := preload("res://game/sluice/sluice_scene_flow.gd")
const Session := preload("res://game/sluice/play/sluice_session.gd")
const THREEFOLD_ROWS := [
	"###############", "########E######", "###.........###", "##.P.........##",
	"#..........P..#", "#.............#", "#...5.........#", "#...........3.#",
	"T..S...P......#", "#....1..2..4..#", "###.........###",
]


static func configure(game: Node) -> void:
	# The preview shell supplies the same scene path as the campaign board.
	# Selector order must never decide a map's rules.
	match game.scene_file_path:
		Flow.PLAYER_SCENE:
			game.set_meta(&"intro_level", Session.IntroLevel.FORAGE)
		Flow.KEY_LEVEL:
			game.set_meta(&"intro_level", Session.IntroLevel.KEY)
		Flow.PORTAL_LEVEL:
			game.set_meta(&"intro_level", Session.IntroLevel.PORTAL)
		Flow.VORTEX_RIFF:
			game.set_meta(&"vortex_level", true)
		Flow.THREEFOLD_GATE:
			game.extra_board_padding = Vector2i(88, 128)
			game.map_rows = PackedStringArray(THREEFOLD_ROWS)
			game.fruit_growth = 3
			game.single_map_fruit = true
			return
		_:
			return
	game.extra_board_padding = Vector2i(72, 154)
