extends SceneTree
## Order the last two intermediate views by nose offset and preserve the rail alignment.

const ART := preload("res://archive/art/runtime/sluice-b-east-07-10-v1.png")
const LANDMARKS = preload("res://archive/art/runtime/sluice-b-east-07-10-v1.landmarks.tres")
const OUTPUT := "res://archive/art/runtime/sluice-b-east-exit-order-v1"
const CEL := Vector2i(144, 152)
const DESTINATION := [9, 10]
const SOURCE := [10, 9]
const SHIFT_X := [4, -3]

func _initialize() -> void:
	var original := ART.get_image()
	original.convert(Image.FORMAT_RGBA8)
	var atlas := original.duplicate() as Image
	var landmarks := LANDMARKS.duplicate(true)
	for index in range(DESTINATION.size()):
		var from: int = SOURCE[index]
		var to: int = DESTINATION[index]
		var shift := Vector2i(SHIFT_X[index], 0)
		var pose := Image.create_empty(CEL.x, CEL.y, false, Image.FORMAT_RGBA8)
		var first_x := maxi(0, -shift.x)
		var source_box := Rect2i(from * CEL.x + first_x, 0, CEL.x - absi(shift.x), CEL.y)
		pose.blit_rect(original, source_box, Vector2i(maxi(0, shift.x), 0))
		atlas.blit_rect(pose, Rect2i(Vector2i.ZERO, CEL), Vector2i(to * CEL.x, 0))
		var points: PackedVector2Array = LANDMARKS.poses[from].duplicate()
		for point in range(points.size()):
			points[point] += Vector2(shift)
		landmarks.poses[to] = points
	var image_result := atlas.save_png(OUTPUT + ".png")
	var landmark_result := ResourceSaver.save(landmarks, OUTPUT + ".landmarks.tres")
	quit(0 if image_result == OK and landmark_result == OK else 1)
