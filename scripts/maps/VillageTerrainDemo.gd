extends Node2D
## Cena isolada de demonstração; não altera a fazenda nem os saves.
const MASKS := [0, 1, 4, 5, 7, 16, 17, 20, 21, 23, 28, 29, 31, 64, 65, 68, 69, 71, 80, 81, 84, 85, 87, 92, 93, 95, 112, 113, 116, 117, 119, 124, 125, 127, 193, 197, 199, 209, 213, 215, 221, 223, 241, 245, 247, 253, 255]
const OFFSETS := [Vector2i(0,-1), Vector2i(1,-1), Vector2i(1,0), Vector2i(1,1), Vector2i(0,1), Vector2i(-1,1), Vector2i(-1,0), Vector2i(-1,-1)]
const MAP := [
	".......ddd......ssss..........",
	".......ddd......ssss..........",
	".dddd..ddd......ssss..........",
	".ddddddddd......ssss..........",
	".dddd..ddd......ssss..........",
	".......ddd..ssssssssssss......",
	".......ddd..ssssssssssss......",
	".......ddd..ssssssssssss......",
	"ddddddddddddsss......sssssssss",
	"ddddddddddddsss......sssssssss",
	"ddddddddddddsss......sssssssss",
	".......ddd..ssssssssssss......",
	".......ddd..ssssssssssss......",
	".......ddd..ssssssssssss......",
	".......ddd......ssss..........",
	".......dddddddddbbbbddddd.....",
	".......dddddddddbbbbddddd.....",
	".......dddddddddddddddddd.....",
	"......................ddd.....",
	"......................ddd....."
]

func _ready() -> void:
	var ground: TileMapLayer = $Ground
	var dirt: TileMapLayer = $Dirt
	var stone: TileMapLayer = $Stone
	var dirt_cells := {}
	var stone_cells := {}
	for y in range(MAP.size()):
		for x in range(MAP[y].length()):
			var cell := Vector2i(x,y)
			ground.set_cell(cell, 0, Vector2i(_variant(cell), 0))
			if MAP[y][x] in ["d", "b"]: dirt_cells[cell] = true
			if MAP[y][x] in ["s", "b"]: stone_cells[cell] = true
	_paint(dirt, dirt_cells, 1)
	_paint(stone, stone_cells, 2)

func _variant(c: Vector2i) -> int:
	return ((c.x * 92821) ^ (c.y * 68917) ^ (c.x * c.y * 53)) % 8

func _paint(layer: TileMapLayer, cells: Dictionary, source: int) -> void:
	for raw in cells:
		var cell: Vector2i = raw
		var mask := 0
		for i in range(8):
			if cells.has(cell + OFFSETS[i]): mask |= 1 << i
		for i in [1,3,5,7]:
			if (mask & (1 << (i - 1))) == 0 or (mask & (1 << ((i + 1) % 8))) == 0:
				mask &= ~(1 << i)
		var index := MASKS.find(mask)
		if mask == 255 and _variant(cell) < 3: index = 47 + _variant(cell)
		layer.set_cell(cell, source, Vector2i(index % 10, floori(float(index) / 10.0)))
