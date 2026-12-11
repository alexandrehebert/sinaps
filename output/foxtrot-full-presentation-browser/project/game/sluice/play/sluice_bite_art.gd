extends RefCounted
## Opening, bite, and chew cels keyed to the head renderer's live facing.

const ART := "res://game/sluice/art/heads/bite/"
const SnakeArt := preload("res://game/sluice/presentation/sluice_art.gd")
const OPEN := 0
const CLOSED := 1
const OPENING := 2
const CHEW := 3
const CHEW_RELAXED := 4
const SUFFIXES := ["open", "close", "opening", "chew", "chew-relaxed"]
const FRAMES := {
	"right": [
		preload(ART + "right-open.png"), preload(ART + "right-close.png"),
		preload(ART + "right-opening.png"), preload(ART + "right-chew.png"),
		preload(ART + "right-chew-relaxed.png"),
	],
	"down-right": [
		preload(ART + "down-right-open.png"), preload(ART + "down-right-close.png"),
		preload(ART + "down-right-opening.png"), preload(ART + "down-right-chew.png"),
		preload(ART + "down-right-chew-relaxed.png"),
	],
	"down": [
		preload(ART + "down-open.png"), preload(ART + "down-close.png"),
		preload(ART + "down-opening.png"), preload(ART + "down-chew.png"),
		preload(ART + "down-chew-relaxed.png"),
	],
	"down-left": [
		preload(ART + "down-left-open.png"), preload(ART + "down-left-close.png"),
		preload(ART + "down-left-opening.png"), preload(ART + "down-left-chew.png"),
		preload(ART + "down-left-chew-relaxed.png"),
	],
	"left": [
		preload(ART + "left-open.png"), preload(ART + "left-close.png"),
		preload(ART + "left-opening.png"), preload(ART + "left-chew.png"),
		preload(ART + "left-chew-relaxed.png"),
	],
	"up-left": [
		preload(ART + "up-left-open.png"), preload(ART + "up-left-close.png"),
		preload(ART + "up-left-opening.png"), preload(ART + "up-left-chew.png"),
		preload(ART + "up-left-chew-relaxed.png"),
	],
	"up": [
		preload(ART + "up-open.png"), preload(ART + "up-close.png"),
		preload(ART + "up-opening.png"), preload(ART + "up-chew.png"),
		preload(ART + "up-chew-relaxed.png"),
	],
	"up-right": [
		preload(ART + "up-right-open.png"), preload(ART + "up-right-close.png"),
		preload(ART + "up-right-opening.png"), preload(ART + "up-right-chew.png"),
		preload(ART + "up-right-chew-relaxed.png"),
	],
	"right-down-early": [
		preload(ART + "right-down-early-open.png"), preload(ART + "right-down-early-close.png"),
		preload(ART + "right-down-early-opening.png"), preload(ART + "right-down-early-chew.png"),
		preload(ART + "right-down-early-chew-relaxed.png"),
	],
	"right-down-late": [
		preload(ART + "right-down-late-open.png"), preload(ART + "right-down-late-close.png"),
		preload(ART + "right-down-late-opening.png"), preload(ART + "right-down-late-chew.png"),
		preload(ART + "right-down-late-chew-relaxed.png"),
	],
	"left-down-early": [
		preload(ART + "left-down-early-open.png"), preload(ART + "left-down-early-close.png"),
		preload(ART + "left-down-early-opening.png"), preload(ART + "left-down-early-chew.png"),
		preload(ART + "left-down-early-chew-relaxed.png"),
	],
	"left-down-late": [
		preload(ART + "left-down-late-open.png"), preload(ART + "left-down-late-close.png"),
		preload(ART + "left-down-late-opening.png"), preload(ART + "left-down-late-chew.png"),
		preload(ART + "left-down-late-chew-relaxed.png"),
	],
	"right-up-early": [
		preload(ART + "right-up-early-open.png"), preload(ART + "right-up-early-close.png"),
		preload(ART + "right-up-early-opening.png"), preload(ART + "right-up-early-chew.png"),
		preload(ART + "right-up-early-chew-relaxed.png"),
	],
	"right-up-late": [
		preload(ART + "right-up-late-open.png"), preload(ART + "right-up-late-close.png"),
		preload(ART + "right-up-late-opening.png"), preload(ART + "right-up-late-chew.png"),
		preload(ART + "right-up-late-chew-relaxed.png"),
	],
	"left-up-early": [
		preload(ART + "left-up-early-open.png"), preload(ART + "left-up-early-close.png"),
		preload(ART + "left-up-early-opening.png"), preload(ART + "left-up-early-chew.png"),
		preload(ART + "left-up-early-chew-relaxed.png"),
	],
	"left-up-late": [
		preload(ART + "left-up-late-open.png"), preload(ART + "left-up-late-close.png"),
		preload(ART + "left-up-late-opening.png"), preload(ART + "left-up-late-chew.png"),
		preload(ART + "left-up-late-chew-relaxed.png"),
	],
}


static func path_for(facing: String, cel: int, profile: String) -> String:
	var filename := "%s-%s.png" % [facing, SUFFIXES[cel]]
	return ART + filename if profile.is_empty() else SnakeArt.profile_path(profile, "bite/" + filename)
