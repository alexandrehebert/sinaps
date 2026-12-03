extends SceneTree
## Seat the nearly frontal east-to-south drawings over the south grid lane.

const BASE_POSES: Texture2D = preload("res://archive/art/runtime/sluice-b-east-twelve-poses-v1.png")
const BASE_LANDMARKS = preload("res://archive/art/runtime/sluice-b-east-twelve-poses-v2.landmarks.tres")
const CEL := Vector2i(144, 152)
const FACE_SHIFT := [0, 0, -1, -2, -4, -6, -7, -6, -7, -6, -3, 0]
const OUTPUT := "res://archive/art/runtime/sluice-b-east-grid-registered-v1"

func _initialize() -> void:
	var original := BASE_POSES.get_image()
	var atlas := Image.create_empty(original.get_width(), original.get_height(), false, Image.FORMAT_RGBA8)
	var landmarks := BASE_LANDMARKS.duplicate()
	for key in range(FACE_SHIFT.size()):
		var left := key * CEL.x
		var registered: PackedVector2Array = landmarks.poses[key]
		for i in range(registered.size()):
			registered[i].x += _shift(key, registered[i].y)
		landmarks.poses[key] = registered
		for y in range(CEL.y):
			var dx := _shift(key, float(y))
			for x in range(maxi(0, dx), mini(CEL.x, CEL.x + dx)):
				atlas.set_pixel(left + x, y, original.get_pixel(left + x - dx, y))
	var image_result := atlas.save_png(OUTPUT + ".png")
	var landmark_result := ResourceSaver.save(landmarks, OUTPUT + ".landmarks.tres")
	quit(0 if image_result == OK and landmark_result == OK else 1)

func _shift(key: int, y: float) -> int:
	# Keep the lower wrap on the socket while repositioning the face.
	return roundi(FACE_SHIFT[key] * (1.0 - smoothstep(64.0, 83.0, y)))
