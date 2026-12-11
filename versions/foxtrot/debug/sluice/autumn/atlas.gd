extends RefCounted
const Catalog := preload("res://debug/sluice/autumn/catalog.gd")
const SHEET := preload("res://debug/sluice/autumn/atlas.png")
static var regions := {}

static func get_piece(id: String) -> AtlasTexture:
	if not regions.has(id):
		var item: Dictionary = Catalog.ASSETS[id]
		var piece := AtlasTexture.new()
		piece.atlas = SHEET
		piece.region = Rect2(item.xy[0],item.xy[1],item.size[0],item.size[1])
		piece.filter_clip = true
		regions[id] = piece
	return regions[id]
