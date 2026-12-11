extends Node2D
## The sunrise crown lights from the center out as the shutter opens.

const GOLD_DISK := Color("#ffd47a")
const GOLD_RAYS := Color("#ffc45d")
const WARNING_RED := Color("#ff322a")
const APPROACH_AMBER := Color("#f4a84d")
const APPROACH_FADE_SECONDS := 0.55

var _open_strength := 1.0
var _approach_strength := 0.0
var _release_from := 0.0
var _release_time := 0.0

@onready var _crown: Sprite2D = $Crown
@onready var _rays: Sprite2D = $Rays
@onready var _lamps: Sprite2D = $Lamps
@onready var _passage: Sprite2D = $Passage
@onready var _lock_warning: Sprite2D = $LockWarning
@onready var _default_lock_warning: Texture2D = _lock_warning.texture


func use_biome_crest(crest: Texture2D, lock_warning: Texture2D, open_strength: float) -> void:
	_open_strength = open_strength
	_crown.texture = crest
	_lock_warning.texture = lock_warning if lock_warning != null else _default_lock_warning
	_rays.hide()


func reset_approach() -> void:
	_approach_strength = 0.0
	_release_from = 0.0
	_release_time = 0.0


func sample(lift: float, entry: float, approach: float, key_ready: bool, time: float, delta: float) -> void:
	# Fade from the last visible intensity over the full release, even if the
	# player turned away when the light was only partially on.
	if approach > 0.0:
		_approach_strength = approach
		_release_from = approach
		_release_time = 0.0
	else:
		_release_time = minf(_release_time + delta, APPROACH_FADE_SECONDS)
		_approach_strength = _release_from * (1.0 - smoothstep(0.0, APPROACH_FADE_SECONDS, _release_time))
	var pulse := 0.90 + 0.10 * sin(TAU * (lift * 0.75 + entry * 1.15))
	var warning_pulse := 0.80 + 0.20 * sin(TAU * time * 2.0)
	var warning := _approach_strength if not key_ready and is_zero_approx(lift) else 0.0
	if warning > 0.0:
		_crown.self_modulate = Color(WARNING_RED, warning * warning_pulse)
		_rays.self_modulate = Color(WARNING_RED, warning * warning_pulse * 0.86)
	else:
		var ready := float(key_ready) * (1.0 - smoothstep(0.0, 0.42, lift))
		var gold := smoothstep(0.06, 0.42, lift)
		_crown.self_modulate = Color(APPROACH_AMBER.lerp(GOLD_DISK, gold),
			maxf(0.44 * ready, gold * pulse) * _open_strength)
		_rays.self_modulate = Color(APPROACH_AMBER.lerp(GOLD_RAYS, gold),
			maxf(0.24 * ready, smoothstep(0.38, 0.76, lift) * (0.62 + 0.38 * pulse)) * _open_strength)
	_lamps.self_modulate.a = smoothstep(0.30, 0.72, lift) * pulse * _open_strength
	_passage.self_modulate.a = smoothstep(0.78, 1.0, lift) * (0.76 + 0.24 * pulse) * _open_strength
	_lock_warning.self_modulate.a = smoothstep(0.05, 0.72, warning) * warning_pulse
