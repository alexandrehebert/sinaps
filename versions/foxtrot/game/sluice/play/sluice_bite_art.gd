extends RefCounted
## Open and closed bite cels keyed to the head renderer's live facing.

const ART := "res://game/sluice/art/heads/bite/"
const OPEN := 0
const CLOSED := 1
const FRAMES := {
	"right": [preload(ART + "right-open.png"), preload(ART + "right-close.png")],
	"down-right": [preload(ART + "down-right-open.png"), preload(ART + "down-right-close.png")],
	"down": [preload(ART + "down-open.png"), preload(ART + "down-close.png")],
	"down-left": [preload(ART + "down-left-open.png"), preload(ART + "down-left-close.png")],
	"left": [preload(ART + "left-open.png"), preload(ART + "left-close.png")],
	"up-left": [preload(ART + "up-left-open.png"), preload(ART + "up-left-close.png")],
	"up": [preload(ART + "up-open.png"), preload(ART + "up-close.png")],
	"up-right": [preload(ART + "up-right-open.png"), preload(ART + "up-right-close.png")],
	"right-down-early": [preload(ART + "right-down-early-open.png"), preload(ART + "right-down-early-close.png")],
	"right-down-late": [preload(ART + "right-down-late-open.png"), preload(ART + "right-down-late-close.png")],
	"left-down-early": [preload(ART + "left-down-early-open.png"), preload(ART + "left-down-early-close.png")],
	"left-down-late": [preload(ART + "left-down-late-open.png"), preload(ART + "left-down-late-close.png")],
	"right-up-early": [preload(ART + "right-up-early-open.png"), preload(ART + "right-up-early-close.png")],
	"right-up-late": [preload(ART + "right-up-late-open.png"), preload(ART + "right-up-late-close.png")],
	"left-up-early": [preload(ART + "left-up-early-open.png"), preload(ART + "left-up-early-close.png")],
	"left-up-late": [preload(ART + "left-up-late-open.png"), preload(ART + "left-up-late-close.png")],
}
