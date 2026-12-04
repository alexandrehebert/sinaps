extends RefCounted
## Player palette and the last confirmed choice.

const NAMES := ["Coral", "Gold", "Cyan", "Ivory"]
const COLORS := [Color("d85e50"), Color("e09139"), Color("39aab8"), Color("f3dfb2")]
const SHOW_MOTIFS := false
const MOTIFS := ["Leaf", "Star", "Wave", "Flower"]
const MOTIF_ATLAS := preload("res://game/startup/bandana/motifs.svg")
const MOTIF_INKS := [Color("f5bc84"), Color("f8d384"), Color("9cdfd4"), Color("aa8056")]
const DEFAULT := 1
const CONFIG_PATH := "user://bandana.cfg"
const SELECTION := &"foxtrot_bandana"


static func saved_index() -> int:
	var config := ConfigFile.new()
	if config.load(CONFIG_PATH) == OK:
		var index: Variant = config.get_value("player", "bandana", DEFAULT)
		if index is int and index >= 0 and index < COLORS.size():
			return index
	return DEFAULT


static func confirm(tree: SceneTree, index: int) -> void:
	tree.set_meta(SELECTION, index)
	if saved_index() == index:
		return
	var config := ConfigFile.new()
	config.set_value("player", "bandana", index)
	if config.save(CONFIG_PATH) != OK:
		push_warning("The bandana preference could not be saved.")


static func current_index(tree: SceneTree) -> int:
	return tree.get_meta(SELECTION, DEFAULT)


static func apply_motif(material: ShaderMaterial, index: int) -> void:
	material.set_shader_parameter("motif_atlas", MOTIF_ATLAS)
	material.set_shader_parameter("motif_index", index if SHOW_MOTIFS else -1)
	material.set_shader_parameter("motif_ink", MOTIF_INKS[index])
