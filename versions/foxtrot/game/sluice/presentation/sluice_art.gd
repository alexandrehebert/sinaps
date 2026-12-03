extends RefCounted
## Current artwork shared by the continuous game and the turn demos.

const BOARD := preload("res://game/sluice/art/board.png")
const HEAD_ART := "res://game/sluice/art/heads/"
const BODY_BACK := preload("res://game/sluice/art/body/source-back-paint.png")
const BODY_CREAM := preload("res://game/sluice/art/body/source-cream-paint.png")
const BODY_SHADER := preload("res://game/sluice/presentation/materials/sluice_body_paint.gdshader")
const INK_SHADER := preload("res://game/sluice/presentation/materials/sluice_outline.gdshader")
const BANDANA_SHADER := preload("res://game/sluice/presentation/materials/sluice_head_palette.gdshader")

## Each region lies inside solid native skin with room for the whole neck cap.
## Profile caps tuck inside the cream jaw. The body supplies the throat.
const SKIN_SEATS := {
	"up": Rect2(32, 37, 23, 16), "up-right": Rect2(31, 39, 20, 12),
	"right": Rect2(89, 62, 6, 2), "down-right": Rect2(81, 53, 23, 9),
	"down": Rect2(42, 78, 26, 13), "down-left": Rect2(42, 56, 21, 11),
	"left": Rect2(47, 63, 7, 2), "up-left": Rect2(42, 39, 18, 12),
}


static func set_head_layers(head: Sprite2D, bandana: Sprite2D, dye: ShaderMaterial, facing: String) -> void:
	head.texture = load(HEAD_ART + facing + "-skin.png") as Texture2D
	bandana.texture = load(HEAD_ART + facing + "-cloth.png") as Texture2D
	dye.set_shader_parameter("bandana_shades", load(HEAD_ART + facing + "-dye.png"))
