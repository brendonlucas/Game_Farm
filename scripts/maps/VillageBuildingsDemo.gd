extends "res://scripts/maps/VillageTerrainDemo.gd"
## Demonstração independente; sem alterar saves ou mapas existentes.
const LAYOUT := [
	"..................................................",
	"..................................................",
	"..................................................",
	"..................................................",
	"..................................................",
	"..................................................",
	"..................................................",
	"..................................................",
	"..................................................",
	"..................................................",
	"......ddd......ddd......ddd.......ddd......ddd....",
	"......ddd......ddd......ddd.......ddd......ddd....",
	"ssssssssssssssssssssssssssssssssssssssssssssssssss",
	"ssssssssssssssssssssssssssssssssssssssssssssssssss",
	"ssssssssssssssssssssssssssssssssssssssssssssssssss",
	"........dd.......sssssssssssssss.......dd.........",
	"........dd.......sssssssssssssss.......dd.........",
	"........dd.......sssssssssssssss.......dd.........",
	"........dd.......sssssssssssssss.......dd.........",
	"........dd.......sssssssssssssss.......dd.........",
	"........dd.......sssssssssssssss.......dd.........",
	"........dd.......sssssssssssssss.......dd.........",
	"........dd.............sss.............dd.........",
	"........dd.............sss.............dd.........",
	"........dd.............sss.............dd.........",
	"........ddd............bbb............ddd.........",
	"........ddd............bbb............ddd.........",
	"........ddd............bbb............ddd.........",
	"dddddddddddddddddddddddbbbdddddddddddddddddddddddd",
	"dddddddddddddddddddddddbbbdddddddddddddddddddddddd",
	"dddddddddddddddddddddddbbbdddddddddddddddddddddddd",
	".......................sss........................",
]

func _ready() -> void:
	var dirt_cells := {}
	var stone_cells := {}
	for y in range(LAYOUT.size()):
		for x in range(LAYOUT[y].length()):
			var cell := Vector2i(x, y)
			$Ground.set_cell(cell, 0, Vector2i(_variant(cell), 0))
			if LAYOUT[y][x] in ["d", "b"]: dirt_cells[cell] = true
			if LAYOUT[y][x] in ["s", "b"]: stone_cells[cell] = true
	_paint($Dirt, dirt_cells, 1)
	_paint($Stone, stone_cells, 2)
	get_viewport().size_changed.connect(_fit_camera)
	_fit_camera()

func _fit_camera() -> void:
	var view := get_viewport_rect().size
	var factor := minf(view.x / 1600.0, view.y / 1024.0)
	$Camera2D.zoom = Vector2.ONE * maxf(0.05, factor)
