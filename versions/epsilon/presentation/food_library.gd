extends RefCounted
## Review-only loader. Gameplay does not consume this catalogue yet.

const TextureLoader := preload("res://presentation/assets/texture_loader.gd")
const AtlasManifest := preload("res://presentation/assets/food_atlas_manifest.gd")
const CATALOGUE_PATH := "res://data/design/food-catalogue.json"
const PALETTES := {
	"clearing": [Color("6a8054"), Color("71885b")],
	"twilight_forest": [Color("273544"), Color("2d3b4b")],
	"desert": [Color("c7a675"), Color("d1b181")],
	"ice": [Color("bbd8dc"), Color("c8e2e5")],
	"marsh": [Color("465547"), Color("4c5e4e")],
	"crystal_cave": [Color("44405b"), Color("4d4766")],
	"volcano": [Color("302c32"), Color("383239")],
	"sunken_ruins": [Color("3b6a71"), Color("44767c")],
	"tropical": [Color("688354"), Color("75915e")],
}

var biomes: Array = []
var issues := PackedStringArray()
var _cache: Dictionary = {}
var _biomes_by_id: Dictionary[String, Dictionary] = {}


static func read_texture(path: String) -> Texture2D:
	return TextureLoader.read_texture(path)


func _init(path := CATALOGUE_PATH) -> void:
	var parsed: Variant = AtlasManifest.read_json(path)
	if not parsed is Dictionary or parsed.get("schema_version") != 1:
		issues.append("Unreadable food catalogue or unknown version: " + path)
		return
	if not parsed.get("biomes") is Array or not parsed.get("effects") is Dictionary:
		issues.append("Incomplete food catalogue: " + path)
		return
	var seen_foods := {}
	for entry: Variant in parsed["biomes"]:
		var problem := _validate_biome(entry, parsed["effects"], seen_foods)
		if not problem.is_empty():
			issues.append(path + " · " + problem)
			continue
		var biome: Dictionary = entry
		_biomes_by_id[biome["id"]] = biome
		biomes.append(biome)


func _validate_biome(entry: Variant, effects: Dictionary, seen_foods: Dictionary) -> String:
	if not entry is Dictionary or not AtlasManifest.has_text(entry.get("id")):
		return "Missing biome ID."
	var id: String = entry["id"]
	if _biomes_by_id.has(id):
		return "Duplicate biome: " + id
	if not entry.get("foods") is Array or entry["foods"].is_empty():
		return "Empty or invalid food roster: " + id
	if not AtlasManifest.has_text(entry.get("original_atlas_manifest")):
		return "Missing original manifest: " + id
	var atlas_path := ""
	var ids := {}
	for food: Variant in entry["foods"]:
		if not food is Dictionary or not AtlasManifest.has_text(food.get("id")):
			return "Missing food ID: " + id
		var food_id: String = food["id"]
		if ids.has(food_id) or seen_foods.has(food_id):
			return "Duplicate food: " + food_id
		if not AtlasManifest.has_text(food.get("effect_id")) or not effects.has(food["effect_id"]):
			return "Unknown food effect: " + food_id
		var export_data: Variant = food.get("static_export")
		if not export_data is Dictionary or not AtlasManifest.has_text(export_data.get("manifest")) \
				or not AtlasManifest.has_text(export_data.get("frame")):
			return "Invalid food export: " + food_id
		if not atlas_path.is_empty() and atlas_path != export_data["manifest"]:
			return "Atlas mismatch within food roster: " + id
		atlas_path = export_data["manifest"]
		ids[food_id] = true
	seen_foods.merge(ids)
	return ""


func load_biome(index: int, original := false) -> Dictionary:
	if index < 0 or index >= biomes.size():
		return {}
	return load_biome_by_id(biomes[index]["id"], original)


func load_biome_by_id(id: String, original := false) -> Dictionary:
	if not _biomes_by_id.has(id):
		return {}
	var biome := _biomes_by_id[id]
	var foods: Array = biome["foods"]
	var path: String = "res://" + (biome["original_atlas_manifest"] if original else foods[0]["static_export"]["manifest"])
	var cache_key := "%s:%s" % [id, original]
	if _cache.has(cache_key):
		return _cache[cache_key].duplicate(true)
	var atlas := AtlasManifest.load_atlas(path, id, foods, original, issues)
	if not atlas.is_empty():
		_cache[cache_key] = atlas
	return atlas.duplicate(true)


func clear_cache() -> void:
	_cache.clear()


func palette(index: int) -> Array:
	if index < 0 or index >= biomes.size():
		return [Color("294451"), Color("2b4855")]
	return PALETTES.get(str(biomes[index]["id"]), [Color("294451"), Color("2b4855")])
