extends RefCounted

const PATH = "user://golf.cfg"
var values := {"sound":true, "motion":true, "haptics":false, "relaxed":false,
	"pace_confirmed":false, "pace_suggestions":[], "controls":"joystick", "legacy_access":"default", "colorblind":false, "tutorial":true, "seen_tips":[], "complete":[], "last":0,
	"active_campaign":"", "positions":{}, "classic":false, "campaign_follow":false, "classic_follow":false, "best_length":0, "language":""}

func _init(mobile := OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios"),
		cfg: ConfigFile = null) -> void:
	values.classic_follow = mobile
	if mobile or DisplayServer.is_touchscreen_available():
		values.controls = "swipe"
	if cfg == null:
		cfg = ConfigFile.new()
		cfg.load(PATH)
	for key in values:
		var saved = cfg.get_value("player", key, values[key])
		if typeof(saved) == typeof(values[key]):
			values[key] = saved

	# Keep the previous full-board view for players using reduced motion.
	if not cfg.has_section_key("player","campaign_follow"):
		values.campaign_follow = (mobile or DisplayServer.is_touchscreen_available()) and values.motion

	# Older profiles may already have a pace or an ongoing campaign.
	if not cfg.has_section_key("player","pace_confirmed"):
		values.pace_confirmed = cfg.has_section_key("player","relaxed") or not values.complete.is_empty() or not values.active_campaign.is_empty()

	if not cfg.has_section_key("player","controls") and cfg.get_value("player","arrows",false) == true:
		values.controls = "arrows"
	if values.controls not in CONTROLS:
		values.controls = "joystick"
	# Only infer access for pre-expansion saves. New players need all twelve.
	if not cfg.has_section_key("player","legacy_access"):
		for id in PREVIOUS:
			values.legacy_access = id
			if not PREVIOUS[id].all(func(title): return title in values.complete):
				break

		# A finished eight-map biome used to lead straight into the next one.
		var active: String = values.active_campaign
		if values.legacy_access != "default" and (active.is_empty() or (active in PREVIOUS and PREVIOUS[active].all(func(title): return title in values.complete))):
			values.active_campaign = values.legacy_access

	# Earlier profiles stored a single puzzle index for the original campaign.
	if not values.positions.has("default"):
		values.positions["default"] = values.last

const CONTROLS := ["swipe", "joystick", "arrows"]
const PREVIOUS := {
	"default": ["Awakening", "Lock & Key", "Elsewhere", "Crossroads", "Connection", "Hold On", "Heavy Lifting", "Borrowed Time"],
	"forest": ["Clearing", "Patrol", "Hollow", "Canopy", "Roots", "Treetops", "Two Places", "Heartwood"],
	"circuit": ["Pulse", "Relay", "Loopback", "Parallel", "Capacitor", "Counterweight", "Overdrive", "Synapse"],
	"reef": ["Lagoon", "Current", "Coral", "Atoll", "Undertow", "Tidepool", "Breaker", "Maelstrom"],
	"glacier": ["Snowfall", "Fissure", "Iceberg", "Drift", "Aurora", "Crevasse", "Summit", "Whiteout"],
	"volcano": ["Cinder Run", "Quarter Turn", "Blowhole", "Basalt", "Firebreak", "Magma Flow", "Caldera", "Inferno"],
}

# Profiles from the 12/6/6 catalog used offsets. Keep the old order only
# for reading those saves. New positions use the same stable titles as clears.
const OLD_ORDER := {
	"default": ["Awakening", "Lock & Key", "Elsewhere", "Crossroads", "Connection", "Hold On",
		"Heavy Lifting", "Borrowed Time", "Patrol", "Two Places", "Counterweight", "Synapse"],
	"forest": ["Clearing", "Hollow", "Canopy", "Roots", "Treetops", "Heartwood"],
	"circuit": ["Pulse", "Relay", "Capacitor", "Parallel", "Loopback", "Overdrive"],
}

func level_index(id: String, levels: Array) -> int:
	var saved = values.positions.get(id)
	if saved is int:
		var old: Array = OLD_ORDER.get(id, [])
		saved = old[saved] if saved >= 0 and saved < old.size() else null
	# If the old puzzle moved to another biome, stay in the chosen biome.
	var first_open := -1
	for i in levels.size():
		if levels[i].title == saved:
			return i
		if first_open < 0 and levels[i].title not in values.complete:
			first_open = i
	return maxi(first_open, 0)

func save() -> void:
	var cfg := ConfigFile.new()
	for key in values:
		cfg.set_value("player", key, values[key])
	if cfg.save(PATH) != OK:
		push_warning("Local progress unavailable. Play can continue.")
