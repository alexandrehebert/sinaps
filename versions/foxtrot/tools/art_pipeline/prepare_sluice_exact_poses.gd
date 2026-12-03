extends SceneTree
## Transfer the six approved pose mattes straight from the screenshot to a native atlas.
## Each outline is traced in screenshot coordinates around the complete painted
## silhouette and its contact shadow. The shadow includes the flagstones it covers.

const SOURCE := "res://art/source/sluice-b-grid-reference-v1.png"
const OUTPUT := "res://archive/art/runtime/sluice-b-exact-poses-v1.png"
const SOURCE_SIZE := Vector2i(1536, 1024)
const PANEL_SIZE := Vector2i(495, 495)
const SOURCE_PANEL_ORIGINS := [
	Vector2i(8, 8), Vector2i(520, 8), Vector2i(1032, 8),
	Vector2i(8, 520), Vector2i(520, 520), Vector2i(1032, 520),
]
const MATTES := [
	[
		Vector2(94, 102), Vector2(105, 103), Vector2(112, 144), Vector2(112, 202),
		Vector2(117, 214), Vector2(130, 218), Vector2(263, 218), Vector2(267, 201),
		Vector2(265, 180), Vector2(285, 178), Vector2(294, 176), Vector2(318, 158),
		Vector2(350, 158), Vector2(380, 183), Vector2(380, 202), Vector2(365, 214),
		Vector2(337, 214), Vector2(334, 238), Vector2(353, 240), Vector2(367, 248),
		Vector2(367, 258), Vector2(352, 267), Vector2(118, 265), Vector2(98, 256),
		Vector2(83, 240), Vector2(79, 210), Vector2(85, 139), Vector2(88, 116),
	],
	[
		Vector2(605, 168), Vector2(617, 168), Vector2(622, 183), Vector2(620, 203),
		Vector2(627, 214), Vector2(643, 218), Vector2(805, 218), Vector2(807, 201),
		Vector2(808, 180), Vector2(831, 180), Vector2(839, 183), Vector2(861, 165),
		Vector2(895, 165), Vector2(925, 191), Vector2(925, 211), Vector2(910, 225),
		Vector2(880, 226), Vector2(876, 239), Vector2(896, 239), Vector2(910, 249),
		Vector2(908, 260), Vector2(898, 267), Vector2(642, 266), Vector2(615, 257),
		Vector2(600, 243), Vector2(591, 224), Vector2(593, 201), Vector2(599, 183),
	],
	[
		Vector2(1117, 168), Vector2(1128, 168), Vector2(1133, 183), Vector2(1132, 203),
		Vector2(1139, 214), Vector2(1152, 218), Vector2(1319, 218), Vector2(1320, 201),
		Vector2(1320, 181), Vector2(1344, 179), Vector2(1352, 185), Vector2(1371, 174),
		Vector2(1402, 174), Vector2(1420, 194), Vector2(1431, 221), Vector2(1427, 237),
		Vector2(1414, 247), Vector2(1418, 253), Vector2(1421, 271), Vector2(1404, 279),
		Vector2(1358, 270), Vector2(1151, 267), Vector2(1126, 259), Vector2(1110, 247),
		Vector2(1103, 225), Vector2(1104, 201), Vector2(1111, 181),
	],
	[
		Vector2(144, 703), Vector2(153, 703), Vector2(157, 726), Vector2(169, 730),
		Vector2(308, 728), Vector2(339, 729), Vector2(357, 740), Vector2(372, 756),
		Vector2(377, 775), Vector2(376, 796), Vector2(388, 811), Vector2(388, 833),
		Vector2(383, 846), Vector2(384, 861), Vector2(374, 879), Vector2(359, 884),
		Vector2(341, 883), Vector2(330, 875), Vector2(324, 862), Vector2(319, 852),
		Vector2(319, 822), Vector2(304, 814), Vector2(304, 779), Vector2(318, 774),
		Vector2(335, 774), Vector2(324, 769), Vector2(184, 768), Vector2(164, 763),
		Vector2(145, 751), Vector2(136, 735), Vector2(136, 718),
	],
	[
		Vector2(718, 704), Vector2(726, 704), Vector2(733, 723), Vector2(744, 730),
		Vector2(830, 729), Vector2(855, 730), Vector2(872, 743), Vector2(883, 759),
		Vector2(885, 806), Vector2(885, 854), Vector2(895, 863), Vector2(899, 893),
		Vector2(893, 912), Vector2(897, 933), Vector2(885, 948), Vector2(863, 950),
		Vector2(846, 940), Vector2(838, 932), Vector2(830, 921), Vector2(830, 885),
		Vector2(816, 877), Vector2(816, 852), Vector2(827, 841), Vector2(845, 838),
		Vector2(847, 788), Vector2(846, 778), Vector2(835, 768), Vector2(759, 768),
		Vector2(734, 764), Vector2(721, 755), Vector2(713, 740), Vector2(711, 724),
	],
	[
		Vector2(1250, 712), Vector2(1260, 714), Vector2(1267, 726), Vector2(1284, 730),
		Vector2(1348, 729), Vector2(1368, 733), Vector2(1384, 746), Vector2(1396, 767),
		Vector2(1397, 914), Vector2(1410, 931), Vector2(1412, 956), Vector2(1408, 972),
		Vector2(1411, 993), Vector2(1397, 1008), Vector2(1380, 1011), Vector2(1359, 1003),
		Vector2(1352, 994), Vector2(1342, 985), Vector2(1340, 948), Vector2(1328, 944),
		Vector2(1328, 913), Vector2(1339, 904), Vector2(1358, 907), Vector2(1360, 898),
		Vector2(1360, 788), Vector2(1356, 775), Vector2(1348, 769), Vector2(1287, 769),
		Vector2(1268, 761), Vector2(1256, 751), Vector2(1248, 737), Vector2(1247, 722),
	],
]


func _initialize() -> void:
	var source := Image.load_from_file(SOURCE)
	if source == null or source.get_size() != SOURCE_SIZE:
		_fail("Expected the 1536×1024 approved pose screenshot.")
		return
	source.convert(Image.FORMAT_RGBA8)
	var atlas := Image.create_empty(PANEL_SIZE.x * 3, PANEL_SIZE.y * 2, false, Image.FORMAT_RGBA8)
	var counts := PackedInt32Array()
	for index in range(MATTES.size()):
		var origin: Vector2i = SOURCE_PANEL_ORIGINS[index]
		var region := Rect2i(origin, PANEL_SIZE)
		var destination := Vector2i(index % 3, floori(index / 3.0)) * PANEL_SIZE
		var matte := PackedVector2Array(MATTES[index])
		var copied := 0
		for row in range(PANEL_SIZE.y):
			for column in range(PANEL_SIZE.x):
				var local := Vector2i(column, row)
				var from := region.position + local
				if Geometry2D.is_point_in_polygon(Vector2(from) + Vector2(0.5, 0.5), matte):
					var paint := source.get_pixelv(from)
					if paint.a != 1.0:
						_fail("Expected opaque screenshot paint at %s." % [from])
						return
					atlas.set_pixelv(destination + local, paint)
					copied += 1
		counts.append(copied)
	if atlas.save_png(OUTPUT) != OK:
		_fail("Could not save the sprite atlas.")
		return
	var written := Image.load_from_file(OUTPUT)
	if written == null or written.get_data() != atlas.get_data():
		_fail("The PNG export failed to preserve the atlas bytes.")
		return
	print("PASS: six 495 × 495 source-aligned mattes, retained pixels per pose %s." % [Array(counts)])
	quit()


func _fail(reason: String) -> void:
	printerr(reason)
	quit(1)
