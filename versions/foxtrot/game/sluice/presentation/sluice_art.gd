extends RefCounted
## Current artwork shared by the continuous game and the turn demos.

const BOARD_PATH := "res://game/sluice/art/board-repeat.png"
const BOARD := preload(BOARD_PATH)
const HEAD_ART := "res://game/sluice/art/heads/"
const BANDANA_ART := HEAD_ART + "bandana/"
const PERSONALITY_ART := "res://game/sluice/art/personalities/"
const BODY_BACK_PATH := "res://game/sluice/art/body/source-back-paint.png"
const BODY_CREAM_PATH := "res://game/sluice/art/body/source-cream-paint.png"
const BODY_BACK := preload(BODY_BACK_PATH)
const BODY_CREAM := preload(BODY_CREAM_PATH)
const BODY_SHADER := preload("res://game/sluice/presentation/materials/sluice_body_paint.gdshader")
const INK_SHADER := preload("res://game/sluice/presentation/materials/sluice_outline.gdshader")
const HEAD_LAYER_SHADER := preload("res://game/sluice/presentation/materials/sluice_head_palette.gdshader")

const SOCKETS := {
	"right": Vector2(90, 81), "down-right": Vector2(97, 86),
	"right-down-early": Vector2(92, 86), "right-down-late": Vector2(90, 90),
	"left-down-early": Vector2(67, 86), "left-down-late": Vector2(69, 90),
	"right-up-early": Vector2(90, 90), "right-up-late": Vector2(90, 90),
	"left-up-early": Vector2(90, 90), "left-up-late": Vector2(90, 90),
	"down": Vector2(54, 100), "down-left": Vector2(47, 86),
	"left": Vector2(54, 83), "up-left": Vector2(52, 58),
	"up": Vector2(44, 51), "up-right": Vector2(36, 59),
}

# Native pixels of the triangle point for each registered cloth cel.
const BANDANA_TIPS := {
	"right": Vector2(80, 113), "down-right": Vector2(97, 118),
	"right-down-early": Vector2(87, 117), "right-down-late": Vector2(90, 124),
	"left-down-early": Vector2(71, 118), "left-down-late": Vector2(69, 124),
	"right-up-early": Vector2(83, 125), "right-up-late": Vector2(90, 133),
	"left-up-early": Vector2(93, 125), "left-up-late": Vector2(90, 133),
	"down": Vector2(54, 135), "down-left": Vector2(47, 119),
	"left": Vector2(59, 115), "up-left": Vector2(53, 97),
	"up": Vector2(44, 97), "up-right": Vector2(33, 98),
}

# Native rectangles on the painted triangle, clear of its knot and hem.
const MOTIF_RECTS := {
	"right": Vector4(72, 83, 20, 16), "down-right": Vector4(90, 89, 20, 17),
	"right-down-early": Vector4(81, 87, 18, 16), "right-down-late": Vector4(79, 92, 20, 17),
	"left-down-early": Vector4(61, 86, 20, 16), "left-down-late": Vector4(58, 90, 20, 17),
	"right-up-early": Vector4(79, 96, 20, 16), "right-up-late": Vector4(80, 103, 20, 16),
	"left-up-early": Vector4(85, 95, 18, 14), "left-up-late": Vector4(81, 103, 20, 16),
	"down": Vector4(45, 106, 20, 17), "down-left": Vector4(37, 90, 20, 16),
	"left": Vector4(49, 85, 20, 16), "up-left": Vector4(43, 66, 20, 16),
	"up": Vector4(35, 66, 20, 16), "up-right": Vector4(25, 67, 20, 16),
}

const MOTIF_SLOPES := {
	"right": -0.17, "down-right": -0.15, "right-down-early": -0.12, "right-down-late": -0.10,
	"left": 0.17, "down-left": 0.15, "left-down-early": 0.12, "left-down-late": 0.10,
	"right-up-early": -0.09, "right-up-late": -0.09, "up-right": -0.07,
	"left-up-early": 0.09, "left-up-late": 0.09, "up-left": 0.07,
}

## Each region lies inside solid native skin with room for the whole neck cap.
## Profile caps tuck inside the cream jaw. The body supplies the throat.
const SKIN_SEATS := {
	"up": Rect2(32, 37, 23, 16), "up-right": Rect2(31, 39, 20, 12),
	"right": Rect2(89, 62, 6, 2), "down-right": Rect2(81, 53, 23, 9),
	"down": Rect2(42, 78, 26, 8), "down-left": Rect2(42, 56, 21, 11),
	"left": Rect2(47, 63, 7, 2), "up-left": Rect2(42, 39, 18, 12),
	"right-down-early": Rect2(88, 64, 6, 2), "right-down-late": Rect2(82, 70, 24, 8),
	"left-down-early": Rect2(66, 64, 6, 2), "left-down-late": Rect2(54, 70, 24, 8),
	"right-up-early": Rect2(86, 78, 9, 3), "right-up-late": Rect2(81, 83, 18, 7),
	"left-up-early": Rect2(84, 78, 9, 3), "left-up-late": Rect2(80, 83, 18, 7),
}


static func profile_path(profile: String, relative_path: String) -> String:
	return PERSONALITY_ART.path_join(profile).path_join(relative_path)


static func set_head_layers(head: Sprite2D, bandana: Sprite2D, dye: ShaderMaterial, facing: String,
		texture_loader: Callable = ResourceLoader.load, profile := "") -> void:
	var filename := facing + "-skin.png"
	var path := HEAD_ART + filename if profile.is_empty() else profile_path(profile, "heads/" + filename)
	head.texture = texture_loader.call(path) as Texture2D
	bandana.texture = texture_loader.call(BANDANA_ART + facing + "-cloth.png") as Texture2D
	dye.set_shader_parameter("bandana_shades", texture_loader.call(BANDANA_ART + facing + "-dye.png"))
	dye.set_shader_parameter("cloth_tip", BANDANA_TIPS[facing])
	dye.set_shader_parameter("motif_rect", MOTIF_RECTS[facing])
	dye.set_shader_parameter("motif_slope", MOTIF_SLOPES.get(facing, 0.0))


static func bandana_outline(outline: ShaderMaterial) -> ShaderMaterial:
	var material := outline.duplicate() as ShaderMaterial
	material.set_shader_parameter("mask_with_head", true)
	return material
