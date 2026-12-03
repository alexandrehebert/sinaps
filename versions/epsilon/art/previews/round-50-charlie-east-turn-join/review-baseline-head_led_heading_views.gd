extends RefCounted
## Runtime presentation calibration only; original artwork/manifest stay frozen.
## The extra occlusion drawing at127.5deg points back toward the frontal pose
## after the120deg drawing. Bypass it instead of rotating or blending the face.
const OMITTED_VIEW_IDS := ["view-255"]
const TIE_EPSILON := 0.0000001

static func select(views: Array[Dictionary],angle: float) -> Dictionary:
	var best: Dictionary = {}
	var error := INF
	for view: Dictionary in views:
		if str(view.get("id","")) in OMITTED_VIEW_IDS:
			continue
		var difference := absf(wrapf(angle-float(view["angle"]),-PI,PI))
		if best.is_empty() or difference<error-TIE_EPSILON:
			error=difference
			best=view
	return best

static func report() -> Dictionary:
	return {"omitted_view_ids":OMITTED_VIEW_IDS.duplicate(),"reason":"The inserted127.5degree occlusion painting points less left than120degrees, causing visible yaw reversal. Original drawings remain unmodified; nearest selection bridges120to135directly.","rotation":false,"face_crossfade":false}
