extends RefCounted
## Player palette and the last confirmed choice.

const NAMES := ["Gold", "Coral", "Azure", "Ivory"]
const COLORS := [Color("e09139"), Color("d85e50"), Color("84c1fa"), Color("f3dfb2")]
# Back-paint base tones for the four playable snakes, in selector order.
const BODY_COLORS := [Color("525e3f"), Color("a35874"), Color("445b69"), Color("715b71")]
# An empty name uses Charlie's source artwork, including the default Gold.
const ART_PROFILES := ["", "coral", "cyan", "ivory"]
const SHOW_MOTIFS := false
const MOTIFS := ["Star", "Leaf", "Wave", "Flower"]
const MOTIF_ATLAS := preload("res://game/startup/bandana/motifs.svg")
const MOTIF_INKS := [Color("f8d384"), Color("f5bc84"), Color("9cdfd4"), Color("aa8056")]
const DEFAULT := 0
# Configuration IDs stay in their original order when the picker is reordered.
const SAVED_IDS := [1, 0, 2, 3]
const CONFIG_PATH := "user://bandana.cfg"
const SELECTION := &"foxtrot_bandana"


static func profile_id(index: int) -> String:
	return "gold" if ART_PROFILES[index].is_empty() else ART_PROFILES[index]


static func saved_index() -> int:
	var config := ConfigFile.new()
	if config.load(CONFIG_PATH) == OK:
		var id: Variant = config.get_value("player", "bandana", SAVED_IDS[DEFAULT])
		if id is int:
			var index := SAVED_IDS.find(id)
			if index >= 0:
				return index
	return DEFAULT


static func confirm(tree: SceneTree, index: int) -> void:
	tree.set_meta(SELECTION, index)
	if saved_index() == index:
		return
	var config := ConfigFile.new()
	config.set_value("player", "bandana", SAVED_IDS[index])
	if config.save(CONFIG_PATH) != OK:
		push_warning("The bandana preference could not be saved.")


static func current_index(tree: SceneTree) -> int:
	return tree.get_meta(SELECTION, DEFAULT)


static func apply_motif(material: ShaderMaterial, index: int) -> void:
	material.set_shader_parameter("motif_atlas", MOTIF_ATLAS)
	material.set_shader_parameter("motif_index", index if SHOW_MOTIFS else -1)
	material.set_shader_parameter("motif_ink", MOTIF_INKS[index])
