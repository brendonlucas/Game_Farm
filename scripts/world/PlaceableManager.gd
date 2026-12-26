extends Node2D
## V1.2 — Objetos posicionáveis. Usa as células do Ground, nunca pixels absolutos.
## Registre novos objetos aqui; o estado por instância será utilizado pelas estações.
const SAVE_KEY := "placed_object_maps"
const MAX_OBJECTS := 10000
const REACH := 112.0
const STATION_SHADOW = preload("res://assets/world/placeables/stations/ground_shadow.png")
const DecorVisual = preload("res://scripts/world/DecorVisual.gd")
const SleepBed = preload("res://scripts/world/SleepBed.gd")
const StationVisual = preload("res://scripts/world/StationVisual.gd")
const Storage = preload("res://scripts/storage/StorageCore.gd")
const ChestVisual = preload("res://scripts/storage/ChestVisual.gd")
const StorageInventory = preload("res://scripts/inventory/InventoryManager.gd")
var storage_inventory: StorageInventory = StorageInventory.new()
const Professions = preload("res://scripts/crafting/ProfessionProgress.gd")
const Furnace = preload("res://scripts/crafting/FurnaceProduction.gd")
const Processor = preload("res://scripts/processing/ProcessorCore.gd")
const ProcessorInsertFX = preload("res://scripts/processing/ProcessorInsertFX.gd")
const RecipeCore = preload("res://scripts/crafting/CraftingManager.gd")
var furnace_core: RecipeCore = RecipeCore.new()
var _furnace_tick_ms: int = -1
const DEFINITIONS := {
	"fornalha_1": {"cells": Vector2i(1, 1), "visual": Vector2(16, 24), "body": Vector2(14, 8), "solid": true, "texture": "res://assets/world/placeables/stations/fornalha_1.png", "station": "furnace", "tier": 1},
	"fornalha_2": {"cells": Vector2i(2, 1), "visual": Vector2(32, 32), "body": Vector2(28, 10), "solid": true, "texture": "res://assets/world/placeables/stations/fornalha_2.png", "station": "furnace", "tier": 2},
	"ferreiro_1": {"cells": Vector2i(2, 1), "visual": Vector2(24, 24), "body": Vector2(20, 9), "solid": true, "texture": "res://assets/world/placeables/stations/ferreiro_1.png", "station": "smith", "tier": 1},
	"ferreiro_2": {"cells": Vector2i(2, 2), "visual": Vector2(32, 32), "body": Vector2(28, 12), "solid": true, "texture": "res://assets/world/placeables/stations/ferreiro_2.png", "station": "smith", "tier": 2},
	"carpintaria": {"cells": Vector2i(2, 1), "visual": Vector2(32, 32), "body": Vector2(28, 10), "solid": true, "texture": "res://assets/world/placeables/stations/carpintaria.png", "station": "carpentry", "tier": 1},
	"estacao_culinaria": {"cells": Vector2i(2, 1), "visual": Vector2(32, 32), "body": Vector2(28, 10), "solid": true, "texture": "res://assets/world/placeables/stations/estacao_culinaria.png", "station": "cooking", "tier": 1},
	"bancada_construcoes": {"cells": Vector2i(2, 1), "visual": Vector2(32, 32), "body": Vector2(28, 10), "solid": true, "texture": "res://assets/world/placeables/stations/bancada_construcoes.png", "station": "building_management", "tier": 1},
	"bancada_trabalho": {"cells": Vector2i(2, 1), "visual": Vector2(32, 32), "body": Vector2(28, 10), "solid": true, "texture": "res://assets/world/placeables/stations/bancada_trabalho.png", "station": "workbench", "tier": 1},
	"composteira": {"cells": Vector2i(1, 1), "visual": Vector2(16, 16), "body": Vector2(14, 8), "solid": true, "texture": "res://assets/world/placeables/stations/composteira.png"},
	"maquina_maionese": {"cells": Vector2i(1, 1), "visual": Vector2(16, 16), "body": Vector2(10, 8), "body_offset": -2.0, "solid": true, "texture": "res://assets/world/placeables/stations/maquina_maionese.png"},
	"maquina_queijo": {"cells": Vector2i(1, 1), "visual": Vector2(16, 16), "body": Vector2(13, 8), "solid": true, "texture": "res://assets/world/placeables/stations/maquina_queijo.png"},
	"maquina_geleia": {"cells": Vector2i(1, 1), "visual": Vector2(16, 16), "body": Vector2(14, 8), "solid": true, "texture": "res://assets/world/placeables/stations/maquina_geleia.png"},
	"gerador_sementes": {"cells": Vector2i(1, 1), "visual": Vector2(16, 16), "body": Vector2(12, 8), "solid": true, "texture": "res://assets/world/placeables/stations/gerador_sementes.png"},
	"tocha": {"cells": Vector2i(1, 1), "visual": Vector2(16, 24), "body": Vector2(5, 4), "solid": true, "texture": "res://assets/world/placeables/decor/tocha.png"},
	"luminaria": {"cells": Vector2i(1, 1), "visual": Vector2(16, 32), "body": Vector2(5, 5), "body_offset": -3.0, "solid": true, "texture": "res://assets/world/placeables/decor/luminaria.png"},
	"caminho_pedra": {"cells": Vector2i(1, 1), "visual": Vector2(16, 16), "solid": false, "floor": true, "texture": "res://assets/items/crafting/caminho_pedra.png"},
	"bau_madeira": {"cells": Vector2i(1, 1), "visual": Vector2(16, 16), "solid": true, "texture": "res://assets/world/placeables/carpentry/bau_madeira.png"},
	"bau_reforcado": {"cells": Vector2i(1, 1), "visual": Vector2(16, 16), "solid": true, "texture": "res://assets/world/placeables/carpentry/bau_reforcado.png"},
	"cerca_madeira": {"cells": Vector2i(1, 1), "visual": Vector2(16, 24), "solid": true, "texture": "res://assets/world/placeables/carpentry/cerca_madeira.png"},
	"cerca_reforcada": {"cells": Vector2i(1, 1), "visual": Vector2(16, 24), "solid": true, "texture": "res://assets/world/placeables/carpentry/cerca_reforcada.png"},
	"portao_madeira": {"cells": Vector2i(1, 1), "visual": Vector2(16, 24), "solid": true, "texture": "res://assets/world/placeables/carpentry/portao_madeira.png"},
	"piso_madeira": {"cells": Vector2i(1, 1), "visual": Vector2(16, 16), "solid": false, "floor": true, "texture": "res://assets/world/placeables/carpentry/piso_madeira.png"},
	"mesa_madeira": {"cells": Vector2i(2, 1), "visual": Vector2(48, 32), "solid": true, "texture": "res://assets/world/placeables/carpentry/mesa_madeira.png"},
	"cadeira_madeira": {"cells": Vector2i(1, 1), "visual": Vector2(32, 32), "solid": true, "texture": "res://assets/world/placeables/carpentry/cadeira_madeira.png"},
	"banco_madeira": {"cells": Vector2i(2, 1), "visual": Vector2(48, 32), "solid": true, "texture": "res://assets/world/placeables/carpentry/banco_madeira.png"},
	"cama_solteiro": {"cells": Vector2i(1, 2), "visual": Vector2(16, 32), "body": Vector2(14, 28), "solid": true, "texture": "res://assets/world/placeables/carpentry/cama_solteiro.png"},
	"cama_casal": {"cells": Vector2i(2, 2), "visual": Vector2(32, 32), "body": Vector2(28, 28), "solid": true, "texture": "res://assets/world/placeables/carpentry/cama_casal.png"},
	"barril": {"cells": Vector2i(1, 1), "visual": Vector2(32, 32), "solid": true, "texture": "res://assets/world/placeables/carpentry/barril.png"},
	"placa_madeira": {"cells": Vector2i(1, 1), "visual": Vector2(32, 32), "solid": true, "texture": "res://assets/world/placeables/carpentry/placa_madeira.png"},
	"vaso_madeira": {"cells": Vector2i(1, 1), "visual": Vector2(32, 32), "solid": true, "texture": "res://assets/world/placeables/carpentry/vaso_madeira.png"},
	"estante": {"cells": Vector2i(2, 1), "visual": Vector2(48, 48), "solid": true, "texture": "res://assets/world/placeables/carpentry/estante.png"},
	"armario": {"cells": Vector2i(2, 1), "visual": Vector2(48, 48), "solid": true, "texture": "res://assets/world/placeables/carpentry/armario.png"},
	"caixa_vendas": {"cells": Vector2i(2, 1), "visual": Vector2(48, 32), "solid": true, "texture": "res://assets/world/placeables/carpentry/caixa_vendas.png", "station": "shipping", "tier": 1}
}
var ground: Node2D
var farm: Node2D
var player: CharacterBody2D
var controller: Node2D
var world_id: String = ""
var map_id: String = ""
var load_error: String = ""
var next_id: int = 1
var records: Dictionary = {}
var occupied: Dictionary = {}
var object_nodes: Dictionary = {}
var station_visuals: Dictionary = {}
var station_visual_clock := 0.0
var decor_lights: Dictionary = {}
var gate_animations: Dictionary = {}
var chest_outline_cache: Dictionary = {}
var chest_open_id := ""
var chest_animations: Dictionary = {}
var chest_hover_id := ""
var chest_hover_outline: Sprite2D
var chest_hover_label: Label
var chest_hover_key := ""

const BUILDINGS = preload("res://scripts/buildings/BuildingManager.gd")
const BUILDING_DB = preload("res://scripts/buildings/BuildingDatabase.gd")
const BUILDING_PLACEMENT = preload("res://scripts/buildings/BuildingPlacement.gd")
var building_placement: Node2D
var ghost: Node2D
var ghost_texture: Texture2D
var ghost_rect := Rect2()
var ghost_image_rect := Rect2()
var ghost_valid: bool = false
var lamp_preview_flipped := false
var ghost_flip_h := false

func setup(map_ground: Node2D, owner_farm: Node2D, owner_player: CharacterBody2D, owner_controller: Node2D) -> void:
	ground = map_ground
	farm = owner_farm
	player = owner_player
	controller = owner_controller
	world_id = str(Saves.current.get("id", ""))
	map_id = ground.get_parent().scene_file_path
	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_to_group("placed_object_manager")
	ghost = Node2D.new()
	ghost.z_index = 5
	ghost.z_as_relative = false
	ghost.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(ghost)
	ghost.draw.connect(_draw_ghost)
	ghost.hide()
	if not furnace_core.load_database():
		push_warning("Banco de receitas da fornalha indisponível.")
	storage_inventory._load_database()
	_restore()
	if map_id == BUILDING_DB.FARM_SCENE:
		building_placement = BUILDING_PLACEMENT.new()
		add_child(building_placement)
		building_placement.call("setup", self)
	_furnace_tick_ms = Time.get_ticks_msec()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		# Preserva a fração de segundo anterior à pausa, sem contar o período pausado.
		var now := Time.get_ticks_msec()
		if _furnace_tick_ms >= 0 and now > _furnace_tick_ms:
			advance_furnaces(float(now - _furnace_tick_ms) / 1000.0)
			advance_processors(float(now - _furnace_tick_ms) / 1000.0)
		_furnace_tick_ms = now
		if is_instance_valid(ghost): ghost.hide()
		_clear_chest_hover()
	elif what == NOTIFICATION_UNPAUSED:
		_furnace_tick_ms = Time.get_ticks_msec()

func _process(_delta: float) -> void:
	_tick_furnaces()
	_tick_chest_animations(_delta)
	_tick_station_visuals(_delta)
	_tick_decor_lights(_delta)
	_tick_gate_animations(_delta)

# Relógio monotônico, independente da velocidade do calendário e de Engine.time_scale.
func _tick_furnaces(force: bool = false) -> void:
	var now := Time.get_ticks_msec()
	if _furnace_tick_ms < 0 or get_tree().paused:
		_furnace_tick_ms = now
		return
	var elapsed := now - _furnace_tick_ms
	if elapsed <= 0 or (not force and elapsed < 100): return
	_furnace_tick_ms = now
	advance_furnaces(float(elapsed) / 1000.0)
	advance_processors(float(elapsed) / 1000.0)

func supports(item_id: String) -> bool:
	return DEFINITIONS.has(item_id)

func _cell_at(point: Vector2) -> Vector2i:
	return ground.call("local_to_map", ground.to_local(point))

func _tile_size() -> Vector2:
	var tiles: TileSet = ground.get("tile_set") as TileSet
	return Vector2(tiles.tile_size) if tiles != null else Vector2(16, 16)

func _cells(item_id: String, anchor: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	var dims: Vector2i = DEFINITIONS[item_id]["cells"]
	for y in range(dims.y):
		for x in range(dims.x):
			result.append(anchor + Vector2i(x, y))
	return result

func _bounds(item_id: String, anchor: Vector2i) -> Rect2:
	var dims: Vector2i = DEFINITIONS[item_id]["cells"]
	var tile := _tile_size()
	var center: Vector2 = ground.call("map_to_local", anchor)
	var start := ground.to_global(center - tile * 0.5)
	var end := ground.to_global(center - tile * 0.5 + tile * Vector2(dims))
	return Rect2(start, end - start).abs()

func _visual_size(item_id: String, rect: Rect2) -> Vector2:
	var dims: Vector2i = DEFINITIONS[item_id]["cells"]
	var visual: Vector2 = DEFINITIONS[item_id]["visual"]
	return visual * rect.size / (Vector2(dims) * _tile_size())

# A reserva da célula continua independente da colisão física.
# O baú ocupa um tile visualmente, mas só a base bloqueia os pés do jogador.
static func _body_rect(item_id: String, rect: Rect2) -> Rect2:
	if item_id in ["bau_madeira", "bau_reforcado"]:
		var chest_size := rect.size * Vector2(0.875, 0.5)
		var bottom_inset := rect.size.y / 16.0
		return Rect2(Vector2(rect.get_center().x - chest_size.x * 0.5, rect.end.y - bottom_inset - chest_size.y), chest_size)
	# Estações e máquinas: a altura visual não é a profundidade da colisão.
	# Mantém a reserva de tiles original e posiciona o corpo junto aos pés.
	var definition: Dictionary = DEFINITIONS.get(item_id, {})
	if definition.has("body"):
		var cells: Vector2i = definition["cells"]
		var unit_scale := rect.size / (Vector2(cells) * 16.0)
		var local_body: Vector2 = definition["body"]
		var station_body := (local_body * unit_scale).min(rect.size).max(Vector2.ONE)
		var inset := unit_scale.y
		var offset_x := float(definition.get("body_offset", 0.0)) * unit_scale.x
		return Rect2(Vector2(rect.get_center().x - station_body.x * 0.5 + offset_x, rect.end.y - inset - station_body.y), station_body)
	var body_size := (rect.size - Vector2(2, 2)).max(Vector2.ONE)
	return Rect2(rect.get_center() - body_size * 0.5, body_size)

# Sombra de contato independente da arte e do corpo físico.
# As 12 estações/máquinas e os dois baús compartilham a sombra.
static func _station_shadow_rect(item_id: String, rect: Rect2) -> Rect2:
	var definition: Dictionary = DEFINITIONS.get(item_id, {})
	if not definition.has("body") and item_id not in ["bau_madeira", "bau_reforcado"]: return Rect2()
	var body := _body_rect(item_id, rect)
	var cells: Vector2i = definition["cells"]
	var unit_scale := rect.size / (Vector2(cells) * 16.0)
	var shadow_size := Vector2(body.size.x + 4.0 * unit_scale.x, maxf(body.size.y * 0.9, 7.0 * unit_scale.y))
	var center := Vector2(body.get_center().x, rect.end.y - 1.5 * unit_scale.y)
	return Rect2(center - shadow_size * 0.5, shadow_size)

func _add_station_shadow(node: Node2D, item_id: String, rect: Rect2) -> void:
	var area := _station_shadow_rect(item_id, rect)
	if not area.has_area(): return
	var shadow := Sprite2D.new()
	shadow.name = "GroundShadow"
	shadow.texture = STATION_SHADOW
	# Ground -3, pisos -2, sombra -1, objetos e jogador 0.
	shadow.z_index = -1
	shadow.z_as_relative = false
	shadow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	shadow.scale = area.size / STATION_SHADOW.get_size()
	shadow.position = area.get_center() - Vector2(rect.get_center().x, rect.end.y)
	node.add_child(shadow)

# Mantém o poste sobre a colisão existente nos dois lados.
static func _lamp_visual_shift(rect: Rect2, visual: Vector2, flipped: bool) -> float:
	var body_x := _body_rect("luminaria", rect).get_center().x - rect.get_center().x
	# O centro do pé da arte está em x=7, em um canvas de 32 px.
	return body_x + ( -9.0 if flipped else 9.0) * visual.x / 32.0

func rotate_lamp_preview(ui: Node) -> bool:
	if not is_instance_valid(ui) or str(ui.call("get_selected_item").get("id", "")) != "luminaria": return false
	lamp_preview_flipped = not lamp_preview_flipped
	return true

func _foot() -> Vector2:
	return player.to_global(Vector2(0, 28))

func _in_reach(rect: Rect2) -> bool:
	return _foot().distance_to(rect.get_center()) <= REACH

func _storage_error() -> String:
	if not load_error.is_empty(): return load_error
	if world_id != str(Saves.current.get("id", "")): return "O mundo ativo mudou."
	if not world_id.is_empty() and not map_id.begins_with("res://"): return "Mapa sem identificação persistente."
	return ""

func _inventory_error(ui: Node) -> String:
	var inv: Object = ui.get("manager") as Object
	if inv == null or bool(inv.get("save_blocked")): return "Inventário indisponível."
	if str(inv.get("world_id")) != world_id: return "Inventário de outro mundo."
	var slots: Array = ui.get("inventory")
	if slots.size() != 40 or not bool(inv.call("_validate_save", slots)): return "Inventário inválido."
	return ""

func _layer_has_tile(layer: Node2D, world_point: Vector2) -> bool:
	if layer is TileMap:
		if layer.tile_set == null: return false
		var cell: Vector2i = layer.local_to_map(layer.to_local(world_point))
		for index in range(layer.get_layers_count()):
			if layer.get_cell_source_id(index, cell) != -1: return true
	elif layer is TileMapLayer:
		if layer.tile_set == null: return false
		var cell: Vector2i = layer.local_to_map(layer.to_local(world_point))
		return layer.get_cell_source_id(cell) != -1
	return false

func occupies_cell(cell: Vector2i, ignore_building: String = "") -> bool:
	return occupied.has(cell) or (map_id == BUILDING_DB.FARM_SCENE and BUILDINGS.reserved_at(cell, ignore_building))

func _rejection(item_id: String, anchor: Vector2i, ui: Node) -> String:
	var error := _storage_error()
	if not error.is_empty(): return error
	error = _inventory_error(ui)
	if not error.is_empty(): return error
	if records.size() >= MAX_OBJECTS or next_id >= 2147483647: return "Limite de objetos atingido."
	var rect := _bounds(item_id, anchor)
	if not _in_reach(rect): return "Muito longe!"
	var soil: Dictionary = farm.get("soil")
	for cell in _cells(item_id, anchor):
		var center: Vector2 = ground.call("map_to_local", cell)
		var point := ground.to_global(center)
		if not _layer_has_tile(ground, point) or bool(farm.call("is_water_source", cell)):
			return "Posicione em terra livre."
		if soil.has(cell) or bool(farm.call("has_sapling", cell)):
			return "Terreno cultivado ou com muda."
		if occupies_cell(cell) or bool(farm.call("_occupied", cell)):
			return "Terreno ocupado."
		for name in ["NonFarmable", "Objects", "Builds", "Above"]:
			var layer := ground.get_parent().get_node_or_null(name) as Node2D
			if is_instance_valid(layer) and _layer_has_tile(layer, point): return "Terreno ocupado."
	if rect.has_point(_foot()): return "O jogador ocupa este espaço."
	# Verifica também as bordas das colisões, não apenas o centro da célula.
	var shape := RectangleShape2D.new()
	shape.size = (rect.size - Vector2(2, 2)).max(Vector2.ONE)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, rect.get_center())
	query.collide_with_bodies = true
	query.collide_with_areas = false
	query.collision_mask = 0xffffffff
	if not get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty():
		return "Espaço bloqueado por colisão."
	return ""

func _slot_matches(ui: Node, item_id: String) -> bool:
	var slots: Array = ui.get("inventory")
	var index: int = ui.call("hotbar_inventory_index")
	if index < 0 or index >= slots.size(): return false
	var item: Dictionary = slots[index]
	return str(item.get("id", "")) == item_id and int(item.get("quantity", 0)) >= 1

func place(item_id: String, point: Vector2, ui: Node) -> String:
	if not supports(item_id): return "Objeto não suportado."
	var cell := _cell_at(point)
	var error := _rejection(item_id, cell, ui)
	if not error.is_empty(): return error
	if not _slot_matches(ui, item_id): return "Objeto não está no slot selecionado."
	var slots: Array = ui.get("inventory")
	var index: int = ui.call("hotbar_inventory_index")
	var old: Dictionary = slots[index].duplicate(true)
	var id := str(next_id)
	var state := Storage.make_state(item_id)
	if item_id == "luminaria":
		state["flip_h"] = lamp_preview_flipped
	var record := {"id": id, "item_id": item_id, "x": cell.x, "y": cell.y, "state": state}
	# Todas as verificações são síncronas, antes de consumir o item.
	if int(old["quantity"]) == 1: slots[index] = {}
	else: slots[index]["quantity"] = int(old["quantity"]) - 1
	records[id] = record
	next_id += 1
	if not _commit(slots):
		slots[index] = old
		records.erase(id)
		next_id -= 1
		return "Não foi possível registrar o objeto."
	_spawn(record)
	_refresh_fence_near(cell)
	var inv: Object = ui.get("manager") as Object
	inv.call("_save_inventory")
	ui.call("_refresh_all")
	return ""

func object_at(point: Vector2) -> String:
	var id := str(occupied.get(_cell_at(point), ""))
	if not id.is_empty(): return id
	# Também aceita clique sobre a parte visual acima da base.
	var best := ""
	var best_y := -INF
	for key in records:
		var record: Dictionary = records[key]
		var item_id := str(record["item_id"])
		var bounds := _bounds(item_id, Vector2i(int(record["x"]), int(record["y"])))
		var visual := _visual_size(item_id, bounds)
		var area := Rect2(Vector2(bounds.get_center().x - visual.x * 0.5, bounds.end.y - visual.y), visual)
		if item_id == "luminaria":
			area.position.x += _lamp_visual_shift(bounds, visual, bool(record["state"].get("flip_h", false)))
		if area.has_point(point) and bounds.end.y > best_y:
			best = str(key)
			best_y = bounds.end.y
	return best

# Contexto derivado da instância real, validado novamente antes de fabricar.
# V1.3 — consulta visual somente leitura, com o mesmo alvo e alcance dos cliques.
# O cursor não executa interação, não inicia produção e não modifica o inventário.
static func station_cursor_kind(item_id: String) -> String:
	if Storage.capacity(item_id) > 0: return "chest"
	if Processor.supports(item_id): return "machine"
	var definition: Dictionary = DEFINITIONS.get(item_id, {})
	var station: String = str(definition.get("station", ""))
	if station == "furnace": return "fire"
	if not station.is_empty(): return "craft"
	return ""

static func station_shift_cursor(kind: String, compatible: bool, can_insert: bool, can_remove: bool) -> String:
	if kind.is_empty(): return ""
	# Shift+esquerdo insere; Shift+direito recolhe. O material compatível
	# tem prioridade visual, sem alterar nenhum dos dois comandos.
	if kind == "machine" and compatible: return "insert" if can_insert else "blocked"
	return "remove" if can_remove else "blocked"

# V1.4 — decoração usa o mesmo alvo e a mesma proteção de remoção.
static func decor_cursor_kind(item_id: String, state: Dictionary) -> String:
	match item_id:
		"portao_madeira": return "gate_close" if bool(state.get("open", false)) else "gate_open"
		"luminaria": return "rotate"
		"cama_solteiro", "cama_casal": return "sleep"
	return ""

func station_cursor(id: String, ui: Node, selected: Dictionary, shift: bool, busy: bool) -> String:
	if not records.has(id) or not is_instance_valid(object_nodes.get(id)): return ""
	var record: Dictionary = records[id]
	var item_id: String = str(record["item_id"])
	var kind: String = station_cursor_kind(item_id)
	if not shift:
		if not kind.is_empty(): return kind
		var decor_kind: String = decor_cursor_kind(item_id, record.get("state", {}))
		if decor_kind == "gate_close" and is_instance_valid(player) and is_instance_valid(ground):
			var gate_anchor := Vector2i(int(record["x"]), int(record["y"]))
			if _gate_overlaps_player(_gate_body_rect(_bounds(item_id, gate_anchor), _gate_vertical(_raw_fence_mask(gate_anchor)))): return "blocked"
		return decor_kind
	if kind.is_empty(): kind = "interact" # Shift+direito recolhe também decoração.
	var input_id: String = str(selected.get("id", ""))
	var recipe: Dictionary = Processor.recipe(item_id, input_id) if kind == "machine" else {}
	var compatible: bool = not recipe.is_empty()
	var anchor := Vector2i(int(record["x"]), int(record["y"]))
	if busy or not is_instance_valid(ui) or not is_instance_valid(player) or not is_instance_valid(ground): return "blocked"
	if not _in_reach(_bounds(item_id, anchor)) or not _storage_error().is_empty() or not _inventory_error(ui).is_empty(): return "blocked"
	var state: Dictionary = record.get("state", {})
	var inv := ui.get("manager") as StorageInventory
	if compatible:
		var can_insert: bool = Processor.valid(state, item_id, inv) and _slot_matches(ui, input_id) and int(ui.call("hotbar_inventory_index")) >= StorageInventory.BACKPACK_COUNT
		if can_insert:
			can_insert = Processor.pending(state) < Processor.CAPACITY and inv.item_db.has(str(recipe["output"]))
		# Reserva a produção máxima possível sem sortear o resultado de sementes.
		if can_insert:
			var projected: int = Processor.ready_count(state)
			for job in state.get("queue", []): projected += int(job["output_quantity"])
			for partial_id in state.get("partial", {}): projected += int(Processor.recipe(item_id, str(partial_id)).get("max", 0))
			if Processor.reserved_for(state, input_id) == 0: projected += int(recipe["max"])
			can_insert = projected <= Processor.READY_LIMIT
		return station_shift_cursor(kind, true, can_insert, false)
	var can_remove: bool = false
	if kind == "chest":
		var chest: Dictionary = Storage.normalize(state, item_id, inv)
		can_remove = not chest.is_empty() and Storage.is_empty(chest)
	else:
		can_remove = not _state_blocks_removal(item_id, state)
	if can_remove:
		# Simula a entrada de um objeto em uma CÓPIA dos slots.
		var simulated: Array[Dictionary] = inv.inventory.duplicate(true)
		can_remove = inv.add_to_slots(simulated, item_id, 1) == 0
	return station_shift_cursor(kind, false, false, can_remove)

func station_at(point: Vector2) -> String:
	var id := object_at(point)
	if not records.has(id): return ""
	var record: Dictionary = records[id]
	var definition: Dictionary = DEFINITIONS[str(record["item_id"])]
	return id if not str(definition.get("station", "")).is_empty() else ""

func station_context(id: String, ui: Node) -> Dictionary:
	var error := _storage_error()
	if not error.is_empty(): return {"ok": false, "reason": error}
	if not is_instance_valid(ui) or not is_instance_valid(player): return {"ok": false, "reason": "Estação indisponível."}
	error = _inventory_error(ui)
	if not error.is_empty(): return {"ok": false, "reason": error}
	if not records.has(id) or not is_instance_valid(object_nodes.get(id)): return {"ok": false, "reason": "Estação não encontrada."}
	var record: Dictionary = records[id]
	var item_id := str(record["item_id"])
	var definition: Dictionary = DEFINITIONS[item_id]
	var station := str(definition.get("station", ""))
	if station.is_empty(): return {"ok": false, "reason": "Objeto não é uma estação."}
	var anchor := Vector2i(int(record["x"]), int(record["y"]))
	if not _in_reach(_bounds(item_id, anchor)): return {"ok": false, "reason": "Muito longe!"}
	return {"ok": true, "station": station, "tier": int(definition["tier"]), "item_id": item_id}

# Orientações de decoração não representam materiais armazenados.
# Qualquer outro estado desconhecido continua protegido contra perda de dados.
static func _state_blocks_removal(item_id: String, state: Dictionary) -> bool:
	if state.is_empty(): return false
	if item_id == "luminaria" and state.size() == 1 and state.has("flip_h") and state["flip_h"] is bool: return false
	if item_id == "portao_madeira" and state.size() == 1 and state.has("open") and state["open"] is bool: return false
	return true

func remove_at(point: Vector2, ui: Node) -> String:
	var error := _storage_error()
	if not error.is_empty(): return error
	error = _inventory_error(ui)
	if not error.is_empty(): return error
	var id := object_at(point)
	if id.is_empty(): return "Nenhum objeto aqui."
	var record: Dictionary = records[id]
	var item_id := str(record["item_id"])
	var anchor := Vector2i(int(record["x"]), int(record["y"]))
	if not _in_reach(_bounds(item_id, anchor)): return "Muito longe!"
	# Estações futuras só poderão ser removidas quando seu estado estiver vazio.
	var state: Dictionary = record.get("state", {})
	if Storage.capacity(item_id) > 0:
		var chest := Storage.normalize(state, item_id, storage_inventory)
		if chest.is_empty(): return "Dados do baú inválidos; conteúdo preservado."
		if not Storage.is_empty(chest): return "Esvazie o baú antes de removê-lo."
	elif _state_blocks_removal(item_id, state): return "Esvazie a estação antes de removê-la."
	var inv: Object = ui.get("manager") as Object
	var slots: Array = ui.get("inventory")
	var backup: Array = slots.duplicate(true)
	if int(inv.call("_add_item", item_id, 1)) != 0: return "Inventário cheio."
	records.erase(id)
	if not _commit(slots):
		for i in range(backup.size()): slots[i] = backup[i]
		records[id] = record
		return "Não foi possível registrar a remoção."
	for cell in _cells(item_id, anchor): occupied.erase(cell)
	var node: Node2D = object_nodes.get(id) as Node2D
	if is_instance_valid(node):
		node.hide()
		if node is StaticBody2D: node.collision_layer = 0
		node.queue_free()
	object_nodes.erase(id)
	_invalidate_npc_navigation()
	decor_lights.erase(id)
	gate_animations.erase(id)
	_refresh_fence_near(anchor)
	station_visuals.erase(id)
	chest_animations.erase(id)
	if chest_open_id == id: chest_open_id = ""
	if chest_hover_id == id: _clear_chest_hover()
	inv.call("_save_inventory")
	ui.call("_refresh_all")
	return ""

func _invalidate_npc_navigation() -> void:
	if is_inside_tree(): get_tree().call_group("npc_navigation_areas", "invalidate")

func _spawn(record: Dictionary) -> void:
	var id := str(record["id"])
	var item_id := str(record["item_id"])
	var definition: Dictionary = DEFINITIONS[item_id]
	var anchor := Vector2i(int(record["x"]), int(record["y"]))
	var rect := _bounds(item_id, anchor)
	var node: Node2D
	if bool(definition["solid"]):
		var body := StaticBody2D.new()
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		var body_rect := _body_rect(item_id, rect)
		shape.size = body_rect.size
		collision.shape = shape
		var body_origin := _fence_sort_origin(rect) if DecorVisual.is_fence(item_id) else Vector2(rect.get_center().x, rect.end.y)
		collision.position = body_rect.get_center() - body_origin
		body.add_child(collision)
		node = body
	else:
		node = Node2D.new()
	node.name = "Placed_" + id
	node.set_meta("placed_id", id)
	node.set_meta("item_id", item_id)
	node.set_meta("station", str(definition.get("station", "")))
	node.set_meta("tier", int(definition.get("tier", 0)))
	add_child(node)
	node.global_position = _fence_sort_origin(rect) if DecorVisual.is_fence(item_id) else Vector2(rect.get_center().x, rect.end.y)
	if node is StaticBody2D: _invalidate_npc_navigation()
	if bool(definition.get("floor", false)): node.z_index = -2
	_add_station_shadow(node, item_id, rect)
	var sprite := Sprite2D.new()
	sprite.texture = load(str(definition["texture"])) as Texture2D
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if sprite.texture != null:
		var visual := _visual_size(item_id, rect)
		sprite.scale = visual / sprite.texture.get_size()
		sprite.position = Vector2(0, rect.end.y - node.global_position.y - visual.y * 0.5)
	sprite.name = "ObjectSprite"
	node.add_child(sprite)
	if item_id == "luminaria":
		sprite.flip_h = bool(record.get("state", {}).get("flip_h", false))
		sprite.position.x = _lamp_visual_shift(rect, _visual_size(item_id, rect), sprite.flip_h)
	for cell in _cells(item_id, anchor): occupied[cell] = id
	object_nodes[id] = node
	if DecorVisual.is_fence(item_id): _refresh_fence(id)
	if item_id in ["tocha", "luminaria"] and sprite.texture != null:
		var effect := DecorVisual.new()
		node.add_child(effect)
		effect.setup_light(item_id, sprite, rect.size.x)
		if item_id == "luminaria": effect.set_facing(bool(record.get("state", {}).get("flip_h", false)))
		decor_lights[id] = effect
	if item_id in ["cama_solteiro", "cama_casal"]: _add_placed_bed(node, rect)
	if Storage.capacity(item_id) > 0: _refresh_chest_color(id)
	if StationVisual.supports(item_id) and sprite.texture != null:
		var effect := StationVisual.new()
		effect.setup(item_id, sprite)
		node.add_child(effect)
		station_visuals[id] = effect

# Visual transitório: apenas após fabricação instantânea bem-sucedida.
func pulse_station_visual(id: String, ui: Node, cost: Dictionary = {}) -> void:
	if not station_visuals.has(id) or not records.has(id): return
	var context := station_context(id, ui)
	if not context.get("ok", false): return
	if str(records[id]["item_id"]) not in StationVisual.STATIONS: return
	var effect := station_visuals.get(id) as StationVisual
	if not is_instance_valid(effect): return
	# Mantém o pulso original caso não haja ingredientes ou ícones disponíveis.
	if not _play_station_craft_insert(id, ui, cost): effect.pulse(station_visual_clock)

# Um ícone representativo por material, até cinco efeitos por fabricação.
# Não altera slots, receitas, tempos, XP ou salvamento.
func _play_station_craft_insert(id: String, ui: Node, cost: Dictionary) -> bool:
	var node := object_nodes.get(id) as Node2D
	if not is_instance_valid(node) or not is_instance_valid(player) or not is_instance_valid(ui): return false
	var sprite := node.get_node_or_null("ObjectSprite") as Sprite2D
	if not is_instance_valid(sprite) or sprite.texture == null: return false
	var textures: Array[Texture2D] = []
	for key in cost:
		if int(cost[key]) <= 0: continue
		var input_id: String = str(key)
		var data: Dictionary = storage_inventory.item_db.get(input_id, {})
		var texture: Texture2D = ui.call("_item_texture", input_id, data)
		if texture == null: continue
		textures.append(texture)
		if textures.size() >= 5: break
	if textures.is_empty(): return false
	var area: Rect2 = sprite.get_rect()
	var start: Vector2 = to_local(player.to_global(Vector2(0, 4)))
	var finish: Vector2 = to_local(sprite.to_global(Vector2(area.get_center().x, area.position.y + area.size.y * 0.38)))
	var side: float = clampf(area.size.x * absf(sprite.scale.x) * 0.35, 10.0, 16.0)
	# Distribui os ícones para não ficarem completamente sobrepostos.
	for i in range(textures.size()):
		var spread: float = (float(i) - float(textures.size() - 1) * 0.5) * 8.0
		var fx := ProcessorInsertFX.new()
		fx.name = "StationCraftInsertFX"
		add_child(fx)
		fx.setup(textures[i], start + Vector2(spread, absf(spread) * 0.2), finish + Vector2(spread * 0.55, 0), side)
		# Uma reação e um som por fabricação, não por ingrediente.
		if i == 0: fx.landed.connect(_station_craft_landed.bind(id, node, ui))
	return true

func _station_craft_landed(id: String, node: Node2D, ui: Node) -> void:
	if not is_instance_valid(node) or node.is_queued_for_deletion() or object_nodes.get(id) != node: return
	var effect := station_visuals.get(id) as StationVisual
	if is_instance_valid(effect): effect.pulse(station_visual_clock)
	if is_instance_valid(ui): ui.call("_ui_sound", "ui_move")

# API exclusivamente visual para o futuro núcleo de processamento.
# O chamador deverá passar o estado real de sua produção, inclusive ao restaurar.
func set_processor_visual(id: String, active: bool, ready: bool = false) -> void:
	if not records.has(id): return
	var item_id := str(records[id]["item_id"])
	if item_id not in StationVisual.PROCESSORS: return
	var effect := station_visuals.get(id) as StationVisual
	if is_instance_valid(effect): effect.set_processor_state(active, ready)

func _tick_station_visuals(delta: float) -> void:
	if get_tree().paused: return
	station_visual_clock += maxf(delta, 0.0)
	var darkness: float = _ambient_darkness()
	for id in station_visuals:
		var effect := station_visuals[id] as StationVisual
		if not is_instance_valid(effect) or not records.has(id): continue
		var record: Dictionary = records[id]
		var item_id := str(record["item_id"])
		if item_id in StationVisual.FURNACES:
			var state: Dictionary = record.get("state", {})
			effect.set_processor_products(StationVisual.furnace_products(state), storage_inventory.item_db, station_visual_clock)
			effect.update_furnace(station_visual_clock, state, delta, darkness)
		elif Processor.supports(item_id):
			var state: Dictionary = record.get("state", {})
			effect.set_processor_state(Processor.is_active(state), Processor.ready_count(state) > 0)
			effect.set_processor_products(state.get("ready", {}), storage_inventory.item_db, station_visual_clock)
			effect.update_visual(station_visual_clock)
		else:
			effect.update_visual(station_visual_clock)
		if chest_hover_id == str(id) and chest_hover_key.begins_with("station|"):
			_show_station_hover(str(id))

func _refresh_chest_color(id: String) -> void:
	if not records.has(id) or not is_instance_valid(object_nodes.get(id)): return
	var record: Dictionary = records[id]
	var item_id := str(record["item_id"])
	if Storage.capacity(item_id) == 0: return
	var node := object_nodes[id] as Node2D
	var sprite := node.get_node_or_null("ObjectSprite") as Sprite2D
	if sprite == null: return
	var state: Dictionary = record.get("state", {})
	var color := str(state.get("color", "original"))
	var frame := int(node.get_meta("chest_frame", 0))
	var texture := _chest_frame_texture(item_id, color, frame)
	if texture != null: sprite.texture = texture

func _chest_frame_texture(item_id: String, color: String, frame: int) -> Texture2D:
	return ChestVisual.texture(item_id, Storage.COLORS.find(color), frame)

func _set_chest_frame(id: String, frame: int) -> void:
	var node := object_nodes.get(id) as Node2D
	if not is_instance_valid(node) or not records.has(id): return
	if int(node.get_meta("chest_frame", 0)) == frame: return
	node.set_meta("chest_frame", frame)
	_refresh_chest_color(id)

# Chamado exclusivamente após abertura validada ou ao fechar a interface.
# A animação é visual e nunca modifica o save.
func chest_set_open(id: String, opened: bool) -> void:
	if not records.has(id) or Storage.capacity(str(records[id]["item_id"])) <= 0: return
	var node := object_nodes.get(id) as Node2D
	if not is_instance_valid(node): return
	if opened:
		if chest_open_id == id: return
		if not chest_open_id.is_empty(): chest_set_open(chest_open_id, false)
		chest_open_id = id
		_clear_chest_hover()
	else:
		if chest_open_id != id: return
		chest_open_id = ""
	var target := ChestVisual.LAST_FRAME if opened else 0
	var current := int(node.get_meta("chest_frame", 0))
	if get_tree().paused or current == target:
		chest_animations.erase(id)
		_set_chest_frame(id, target)
	else:
		chest_animations[id] = {"frame": current, "target": target, "elapsed": 0.0}
	_play_chest_sound(opened)

func _tick_chest_animations(delta: float) -> void:
	for id in chest_animations.keys():
		if not records.has(id) or not is_instance_valid(object_nodes.get(id)):
			chest_animations.erase(id)
			continue
		var anim: Dictionary = chest_animations[id]
		var elapsed := float(anim["elapsed"]) + delta
		var frame := int(anim["frame"])
		var target := int(anim["target"])
		while elapsed >= ChestVisual.FRAME_SECONDS and frame != target:
			elapsed -= ChestVisual.FRAME_SECONDS
			frame += 1 if frame < target else -1
		_set_chest_frame(str(id), frame)
		if frame == target:
			chest_animations.erase(id)
		else:
			anim["frame"] = frame
			anim["elapsed"] = elapsed

func _play_chest_sound(opened: bool) -> void:
	var audio := get_tree().get_first_node_in_group("world_sound_manager")
	if not is_instance_valid(audio) or not audio.has_method("play_sfx"): return
	var sound_id := "chest_open" if opened else "chest_close"
	if audio.has_method("register_sound"):
		var registered: bool = audio.call("register_sound", sound_id, ["res://assets/audio/storage/" + sound_id + ".wav"], "SFX", "Armazenamento", "Abrir baú" if opened else "Fechar baú", -17.0, 0.035, 0.5)
		if registered:
			audio.call("play_sfx", sound_id)
			return
	audio.call("play_sfx", "ui_open" if opened else "ui_close")

func _clear_chest_hover() -> void:
	chest_hover_id = ""
	chest_hover_key = ""
	if is_instance_valid(chest_hover_outline): chest_hover_outline.hide()
	if is_instance_valid(chest_hover_label): chest_hover_label.hide()

func _update_chest_hover(ui: Node, blocked: bool, point: Vector2) -> bool:
	if blocked or not is_instance_valid(ui) or not is_instance_valid(player) or not is_instance_valid(ground) or not _storage_error().is_empty():
		_clear_chest_hover()
		return false
	var id := chest_at(point)
	if id.is_empty() or not is_instance_valid(object_nodes.get(id)):
		_clear_chest_hover()
		return false
	if not chest_open_id.is_empty():
		_clear_chest_hover()
		return false
	var record: Dictionary = records[id]
	var item_id := str(record["item_id"])
	var rect := _bounds(item_id, Vector2i(int(record["x"]), int(record["y"])))
	if not _in_reach(rect):
		_clear_chest_hover()
		return false
	var node := object_nodes[id] as Node2D
	var sprite := node.get_node_or_null("ObjectSprite") as Sprite2D
	if sprite == null or sprite.texture == null:
		_clear_chest_hover()
		return false
	var state: Dictionary = record.get("state", {})
	var color := str(state.get("color", "original"))
	var name_text := str(state.get("name", Storage.NAMES[item_id]))
	var tint := Color("#e6ad64") if color == "original" else Color.from_string(color, Color("#e6ad64"))
	var frame := int(node.get_meta("chest_frame", 0))
	var key := "%s|%d" % [item_id, frame]
	var visual := _visual_size(item_id, rect)
	var top := Vector2(rect.get_center().x, rect.end.y - visual.y)
	return _show_object_hover(id, sprite, key, name_text, tint, top)

# Detecta a área visual, inclusive a parte da bancada acima da célula ocupada.
# Não usa _in_reach: somente a interação continua limitada pela distância.
func station_hover_at(point: Vector2) -> String:
	var best: String = ""
	var best_y: float = -INF
	for id in station_visuals:
		var node := object_nodes.get(id) as Node2D
		if not is_instance_valid(node) or not node.is_visible_in_tree() or node.is_queued_for_deletion(): continue
		var sprite := node.get_node_or_null("ObjectSprite") as Sprite2D
		if not is_instance_valid(sprite) or sprite.texture == null or not sprite.is_visible_in_tree(): continue
		if not sprite.get_rect().has_point(sprite.to_local(point)): continue
		if node.global_position.y >= best_y:
			best = str(id)
			best_y = node.global_position.y
	return best

func _update_station_hover(ui: Node, blocked: bool, point: Vector2) -> bool:
	if blocked or not is_instance_valid(ui) or not is_instance_valid(ground) or not chest_open_id.is_empty(): return false
	var id := station_hover_at(point)
	if id.is_empty() or not records.has(id): return false
	return _show_station_hover(id)

func _show_station_hover(id: String) -> bool:
	var node := object_nodes.get(id) as Node2D
	if not is_instance_valid(node) or not records.has(id): return false
	var sprite := node.get_node_or_null("ObjectSprite") as Sprite2D
	if not is_instance_valid(sprite) or sprite.texture == null: return false
	var item_id := str(records[id]["item_id"])
	var data: Dictionary = storage_inventory.item_db.get(item_id, {})
	var name_text := str(data.get("name", item_id))
	# Cada quadro possui uma textura distinta; não reutiliza a máscara do atlas inteiro.
	var effect := station_visuals.get(id) as StationVisual
	var frame: int = effect.frame_textures.find(sprite.texture) if is_instance_valid(effect) else -1
	var key := "station|%s|%d" % [item_id, frame]
	var area := sprite.get_rect()
	var top := sprite.to_global(Vector2(area.get_center().x, area.position.y))
	if is_instance_valid(effect) and is_instance_valid(effect.product_badge) and effect.product_badge.visible:
		top.y = minf(top.y, effect.product_badge.to_global(Vector2(0, -12)).y)
	return _show_object_hover(id, sprite, key, name_text, Color("#e6ad64"), top)

# Contorno compartilhado com os baús. Um único alvo e uma única etiqueta por mapa.
func _show_object_hover(id: String, sprite: Sprite2D, key: String, name_text: String, tint: Color, top: Vector2) -> bool:
	if not chest_outline_cache.has(key):
		var source: Image
		if sprite.texture is AtlasTexture:
			var atlas := sprite.texture as AtlasTexture
			var sheet: Image = atlas.atlas.get_image() if atlas.atlas != null else null
			if sheet != null: source = sheet.get_region(Rect2i(atlas.region))
		else:
			source = sprite.texture.get_image()
		var mask := ChestVisual.outline_image(source)
		if mask == null:
			_clear_chest_hover()
			return false
		chest_outline_cache[key] = ImageTexture.create_from_image(mask)
	if not is_instance_valid(chest_hover_outline) or chest_hover_outline.is_queued_for_deletion():
		chest_hover_outline = Sprite2D.new()
		chest_hover_outline.show_behind_parent = true
		chest_hover_outline.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.add_child(chest_hover_outline)
	elif chest_hover_outline.get_parent() != sprite:
		chest_hover_outline.reparent(sprite, false)
	var outline_texture := chest_outline_cache[key] as Texture2D
	if chest_hover_outline.texture != outline_texture: chest_hover_outline.texture = outline_texture
	chest_hover_outline.position = Vector2.ZERO
	chest_hover_outline.scale = Vector2.ONE
	chest_hover_outline.modulate = tint
	chest_hover_outline.show()
	if not is_instance_valid(chest_hover_label):
		chest_hover_label = Label.new()
		chest_hover_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chest_hover_label.z_as_relative = false
		chest_hover_label.z_index = 6
		chest_hover_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		chest_hover_label.add_theme_font_size_override("font_size", 13)
		chest_hover_label.add_theme_color_override("font_color", Color("#fff3d7"))
		chest_hover_label.add_theme_color_override("font_outline_color", Color("#2c1c13"))
		chest_hover_label.add_theme_constant_override("outline_size", 5)
		add_child(chest_hover_label)
	if chest_hover_label.text != name_text:
		chest_hover_label.text = name_text
		chest_hover_label.reset_size()
	var label_size := chest_hover_label.get_combined_minimum_size()
	chest_hover_label.size = label_size
	chest_hover_label.global_position = top - Vector2(label_size.x * 0.5, label_size.y + 5.0)
	chest_hover_label.show()
	chest_hover_id = id
	chest_hover_key = key
	return true

func update_preview(ui: Node, blocked: bool, point: Vector2, busy: bool = false) -> void:
	if not is_instance_valid(ghost): return
	var hovering_station := _update_station_hover(ui, blocked, point)
	var hovering_chest := false
	if not hovering_station: hovering_chest = _update_chest_hover(ui, blocked or busy, point)
	if blocked or busy or ui == null or hovering_chest or hovering_station:
		ghost.hide()
		return
	var item: Dictionary = ui.call("get_selected_item")
	var item_id := str(item.get("id", ""))
	if not supports(item_id):
		ghost.hide()
		return
	var anchor := _cell_at(point)
	var rect := _bounds(item_id, anchor)
	var visual := _visual_size(item_id, rect)
	ghost.global_position = rect.position
	ghost_rect = Rect2(Vector2.ZERO, rect.size)
	ghost_image_rect = Rect2(Vector2((rect.size.x - visual.x) * 0.5, rect.size.y - visual.y), visual)
	ghost_texture = load(str(DEFINITIONS[item_id]["texture"])) as Texture2D
	ghost_flip_h = item_id == "luminaria" and lamp_preview_flipped
	if item_id == "luminaria":
		ghost_image_rect.position.x += _lamp_visual_shift(rect, visual, ghost_flip_h)
	if DecorVisual.is_fence(item_id):
		var mask := _fence_mask(anchor)
		ghost_texture = DecorVisual.fence_texture(item_id, mask, false, _gate_vertical(_raw_fence_mask(anchor)))
	ghost_valid = _rejection(item_id, anchor, ui).is_empty() and _slot_matches(ui, item_id)
	ghost.show()
	ghost.queue_redraw()

func _draw_ghost() -> void:
	var tint := Color(0.37, 0.94, 0.36, 0.72) if ghost_valid else Color(1, 0.28, 0.25, 0.75)
	ghost.draw_rect(ghost_rect, Color(tint.r, tint.g, tint.b, 0.18))
	if ghost_texture != null:
		if ghost_flip_h:
			ghost.draw_set_transform(Vector2(ghost_image_rect.get_center().x * 2.0, 0), 0.0, Vector2(-1, 1))
		ghost.draw_texture_rect(ghost_texture, ghost_image_rect, false, tint)
		ghost.draw_set_transform(Vector2.ZERO)
	ghost.draw_rect(ghost_rect, tint, false, 1.5)

func _commit(inventory_snapshot: Array = []) -> bool:
	if not _storage_error().is_empty(): return false
	if not inventory_snapshot.is_empty() and not Storage.valid_slots(inventory_snapshot, StorageInventory.SLOT_COUNT, storage_inventory): return false
	if world_id.is_empty(): return true # F6, apenas sessão local.
	var raw: Variant = Saves.current.get(SAVE_KEY, {})
	if not raw is Dictionary: return false
	var maps: Dictionary = raw.duplicate(true)
	maps[map_id] = {"version": 1, "next_id": next_id, "objects": records.values().duplicate(true)}
	# Não emitir sinais nem aguardar entre os dois snapshots. O autosave
	# existente escreve o mundo completo, com baú e inventário juntos.
	var update: Dictionary = {}
	update[SAVE_KEY] = maps
	if not inventory_snapshot.is_empty(): update["inventory"] = inventory_snapshot.duplicate(true)
	Saves.current.merge(update, true)
	return true

func _integer(value: Variant, minimum: int, maximum: int) -> bool:
	if not (value is int or value is float): return false
	return is_finite(float(value)) and float(value) == floor(float(value)) and value >= minimum and value <= maximum

func _invalid() -> void:
	load_error = "Save de objetos incompatível; alterações bloqueadas."
	push_warning(load_error)

func _restore() -> void:
	if world_id.is_empty(): return
	var raw: Variant = Saves.current.get(SAVE_KEY, {})
	if not raw is Dictionary:
		_invalid()
		return
	if not raw.has(map_id): return
	var snapshot: Variant = raw[map_id]
	if not snapshot is Dictionary or snapshot.get("version") != 1 or not _integer(snapshot.get("next_id"), 1, 2147483647) or not snapshot.get("objects") is Array:
		_invalid()
		return
	if snapshot["objects"].size() > MAX_OBJECTS:
		_invalid()
		return
	var staged: Dictionary = {}
	var staged_cells: Dictionary = {}
	var saved_next := int(snapshot["next_id"])
	for entry in snapshot["objects"]:
		if not entry is Dictionary or not entry.get("id") is String or not entry.get("item_id") is String or not entry.get("state") is Dictionary:
			_invalid()
			return
		var id := str(entry["id"])
		var item_id := str(entry["item_id"])
		if not id.is_valid_int() or int(id) < 1 or int(id) >= saved_next or str(int(id)) != id or staged.has(id) or not supports(item_id) or not _integer(entry.get("x"), -1000000, 1000000) or not _integer(entry.get("y"), -1000000, 1000000):
			_invalid()
			return
		var definition: Dictionary = DEFINITIONS[item_id]
		if item_id == "portao_madeira" and (not entry["state"].is_empty() and (not entry["state"].has("open") or not (entry["state"]["open"] is bool) or entry["state"].size() != 1)):
			_invalid()
			return
		if Processor.supports(item_id) and not Processor.valid(entry["state"], item_id, storage_inventory):
			_invalid()
			return
		if definition.get("station") == "furnace" and not Furnace.valid(entry["state"], int(definition["tier"]), furnace_core):
			_invalid()
			return
		var anchor := Vector2i(int(entry["x"]), int(entry["y"]))
		for cell in _cells(item_id, anchor):
			if staged_cells.has(cell):
				_invalid()
				return
			staged_cells[cell] = id
		staged[id] = entry.duplicate(true)
		if Storage.capacity(item_id) > 0:
			var chest := Storage.normalize(entry["state"], item_id, storage_inventory)
			if chest.is_empty():
				_invalid()
				return
			staged[id]["state"] = chest
		# V1.5: os valores antigos em minutos passam a representar segundos,
		# preservando a fração concluída e todas as reservas.
		if definition.get("station") == "furnace" and not entry["state"].is_empty():
			staged[id]["state"]["time_unit"] = "seconds"
	next_id = saved_next
	records = staged
	for record in records.values(): _spawn(record)
	for id in records: _refresh_fence(str(id))

# Armazenamento V1.0: API para a próxima interface, sem alterar os cliques atuais.
func chest_at(point: Vector2) -> String:
	var id := object_at(point)
	if not records.has(id): return ""
	return id if Storage.capacity(str(records[id]["item_id"])) > 0 else ""

func chest_status(id: String, ui: Node) -> Dictionary:
	var error := _storage_error()
	if not error.is_empty(): return {"ok": false, "reason": error}
	if not is_instance_valid(ui) or not is_instance_valid(player) or not is_instance_valid(ground):
		return {"ok": false, "reason": "Baú indisponível."}
	error = _inventory_error(ui)
	if not error.is_empty(): return {"ok": false, "reason": error}
	if not records.has(id) or not is_instance_valid(object_nodes.get(id)):
		return {"ok": false, "reason": "Baú não encontrado."}
	var record: Dictionary = records[id]
	var item_id := str(record["item_id"])
	if Storage.capacity(item_id) == 0: return {"ok": false, "reason": "Objeto não é um baú."}
	if not _in_reach(_bounds(item_id, Vector2i(int(record["x"]), int(record["y"])))):
		return {"ok": false, "reason": "Muito longe!"}
	var inv := ui.get("manager") as StorageInventory
	var state := Storage.normalize(record["state"], item_id, inv)
	if state.is_empty(): return {"ok": false, "reason": "Baú inválido; dados preservados."}
	return {"ok": true, "id": id, "item_id": item_id, "capacity": Storage.capacity(item_id), "state": state}

func chest_transfer(id: String, ui: Node, from_player: bool, source_index: int, quantity: int, target_index: int = -1) -> Dictionary:
	var status := chest_status(id, ui)
	if not status.get("ok", false): return status
	var inv := ui.get("manager") as StorageInventory
	if inv == null: return {"ok": false, "reason": "Inventário indisponível."}
	var result := Storage.transfer(status["state"], str(status["item_id"]), inv, from_player, source_index, quantity, target_index)
	if not result.get("ok", false): return result
	return _apply_chest_result(id, ui, inv, result)

func chest_move(id: String, ui: Node, from_player: bool, source_index: int, to_player: bool, target_index: int, quantity: int) -> Dictionary:
	var status := chest_status(id, ui)
	if not status.get("ok", false): return status
	var inv := ui.get("manager") as StorageInventory
	var result := Storage.move_slot(status["state"], str(status["item_id"]), inv, from_player, source_index, to_player, target_index, quantity)
	if not result.get("ok", false): return result
	return _apply_chest_result(id, ui, inv, result)

func chest_customize(id: String, ui: Node, new_name: String, color: String) -> Dictionary:
	var status := chest_status(id, ui)
	if not status.get("ok", false): return status
	var inv := ui.get("manager") as StorageInventory
	var result := Storage.customize(status["state"], str(status["item_id"]), inv, new_name, color)
	if not result.get("ok", false): return result
	# Não confirme uma cor cuja textura não pôde ser carregada.
	if _chest_frame_texture(str(status["item_id"]), color, 0) == null:
		return {"ok": false, "reason": "Textura da cor indisponível."}
	var previous: Dictionary = records[id]["state"]
	records[id]["state"] = result["state"]
	if not _commit():
		records[id]["state"] = previous
		return {"ok": false, "reason": "Não foi possível registrar a personalização."}
	_refresh_chest_color(id)
	_clear_chest_hover()
	return {"ok": true, "message": "Baú personalizado."}

func chest_manage(id: String, ui: Node, action: String) -> Dictionary:
	var status := chest_status(id, ui)
	if not status.get("ok", false): return status
	var inv := ui.get("manager") as StorageInventory
	var result := Storage.manage(status["state"], str(status["item_id"]), inv, action)
	if not result.get("ok", false): return result
	return _apply_chest_result(id, ui, inv, result)

func _apply_chest_result(id: String, ui: Node, inv: StorageInventory, result: Dictionary) -> Dictionary:
	if not records.has(id) or inv == null or inv.save_blocked or inv.world_id != world_id or not _storage_error().is_empty():
		return {"ok": false, "reason": "Armazenamento indisponível."}
	var item_id := str(records[id]["item_id"])
	var previous: Dictionary = records[id]["state"]
	var old_state := Storage.normalize(previous, item_id, inv)
	var proposed: Variant = result.get("state")
	var next_inventory: Variant = result.get("inventory")
	if old_state.is_empty() or not Storage.valid(proposed, item_id, inv) or not Storage.valid_slots(inv.inventory, StorageInventory.SLOT_COUNT, inv) or not Storage.valid_slots(next_inventory, StorageInventory.SLOT_COUNT, inv):
		return {"ok": false, "reason": "Transferência inválida; itens preservados."}
	var next_state := Storage.normalize(proposed, item_id, inv)
	var before: Array = []
	before.append_array(inv.inventory)
	before.append_array(old_state["slots"])
	var after: Array = []
	after.append_array(next_inventory)
	after.append_array(next_state["slots"])
	if old_state["name"] != next_state["name"] or old_state["color"] != next_state["color"] or not Storage.conserves_items(before, after):
		return {"ok": false, "reason": "Transferência inconsistente; itens preservados."}
	records[id]["state"] = next_state
	if not _commit(next_inventory):
		records[id]["state"] = previous
		return {"ok": false, "reason": "Não foi possível registrar a transferência."}
	for i in range(inv.inventory.size()): inv.inventory[i] = next_inventory[i]
	if is_instance_valid(ui): ui.call("_refresh_all")
	var feedback := {"ok": true, "moved": result["moved"], "remaining": result["remaining"]}
	if result.has("message"): feedback["message"] = result["message"]
	return feedback

func chest_drop(id: String, ui: Node, index: int, quantity: int) -> Dictionary:
	var status := chest_status(id, ui)
	if not status.get("ok", false): return status
	var state: Dictionary = status["state"]
	var slots: Array = state["slots"]
	if index < 0 or index >= slots.size() or slots[index].is_empty() or quantity <= 0 or quantity > int(slots[index]["quantity"]):
		return {"ok": false, "reason": "Quantidade indisponível."}
	var stack: Dictionary = slots[index].duplicate(true)
	stack["quantity"] = quantity
	slots[index]["quantity"] = int(slots[index]["quantity"]) - quantity
	if int(slots[index]["quantity"]) == 0: slots[index] = {}
	var inv := ui.get("manager") as StorageInventory
	if not Storage.valid(state, str(status["item_id"]), inv) or not bool(ui.call("_manual_drop_storage_valid")):
		return {"ok": false, "reason": "Não foi possível soltar o item; conteúdo preservado."}
	var previous: Dictionary = records[id]["state"]
	var had_maps := Saves.current.has(SAVE_KEY)
	var previous_maps: Variant = Saves.current.get(SAVE_KEY)
	records[id]["state"] = state
	if not _commit():
		records[id]["state"] = previous
		return {"ok": false, "reason": "Não foi possível registrar a retirada."}
	if not bool(ui.call("_register_manual_drop", stack)):
		records[id]["state"] = previous
		if not world_id.is_empty() and str(Saves.current.get("id", "")) == world_id:
			if had_maps: Saves.current[SAVE_KEY] = previous_maps
			else: Saves.current.erase(SAVE_KEY)
		return {"ok": false, "reason": "Sem espaço livre para soltar o item."}
	ui.call("_refresh_all")
	return {"ok": true, "moved": quantity, "remaining": 0}

# V1.5: operações de produção validadas na instância, sem alteração parcial do inventário.
func furnace_status(id: String, ui: Node) -> Dictionary:
	var context := station_context(id, ui)
	if not context.get("ok", false) or context.get("station") != "furnace":
		return {"ok": false, "reason": str(context.get("reason", "Fornalha inválida."))}
	var state: Dictionary = records[id]["state"]
	if not Furnace.valid(state, int(context["tier"]), furnace_core):
		return {"ok": false, "reason": "Produção inválida; dados preservados."}
	return {"ok": true, "tier": int(context["tier"]), "state": state.duplicate(true)}

func furnace_preview(id: String, ui: Node, recipe_id: String, batches: int = 1) -> Dictionary:
	var status := furnace_status(id, ui)
	if not status.get("ok", false): return status
	if not status["state"].is_empty(): return {"ok": false, "reason": "Recolha a produção antes de iniciar outra."}
	var tier := int(status["tier"])
	if batches < 1 or batches > Furnace.capacity(tier): return {"ok": false, "reason": "Quantidade acima da capacidade."}
	var recipe := furnace_core.get_recipe(recipe_id)
	if recipe.is_empty() or recipe.get("station") != "furnace" or recipe.get("mode") != "timed" or int(recipe["min_station_tier"]) > tier:
		return {"ok": false, "reason": "Receita incompatível."}
	if not furnace_core.is_unlocked(recipe):
		return {"ok": false, "reason": Professions.requirement(recipe)}
	var inv: Object = ui.get("manager") as Object
	var db: Dictionary = inv.get("item_db")
	if not db.has(recipe["output"]["id"]) or int(recipe["output"]["quantity"]) != 1: return {"ok": false, "reason": "Produto indisponível."}
	var duration := furnace_core.duration_per_unit(recipe_id, tier)
	if duration <= 0: return {"ok": false, "reason": "Tempo de produção inválido."}
	var unit_cost := furnace_core.get_cost(recipe_id, 1)
	var slots: Array = ui.get("inventory")
	var upper := Furnace.capacity(tier)
	for key in unit_cost:
		if not db.has(key): return {"ok": false, "reason": "Ingrediente indisponível."}
		var have := 0
		for stack in slots:
			if stack.get("id") == key: have += int(stack["quantity"])
		upper = mini(upper, floori(float(have) / float(unit_cost[key])))
	if batches > upper: return {"ok": false, "reason": "Materiais ou carvão insuficientes.", "max": upper, "duration": duration}
	return {"ok": true, "max": upper, "duration": duration, "unit_cost": unit_cost}

func _restore_inventory(slots: Array, backup: Array) -> void:
	for i in range(backup.size()): slots[i] = backup[i]

func _finish_furnace_action(id: String, previous: Dictionary, slots: Array, backup: Array, ui: Node) -> bool:
	var inv: Object = ui.get("manager") as Object
	if inv == null or not bool(inv.call("_validate_save", slots)) or not _commit(slots):
		_restore_inventory(slots, backup)
		records[id]["state"] = previous
		return false
	return true

func furnace_start(id: String, ui: Node, recipe_id: String, batches: int) -> Dictionary:
	_tick_furnaces(true)
	var preview := furnace_preview(id, ui, recipe_id, batches)
	if not preview.get("ok", false): return preview
	var slots: Array = ui.get("inventory")
	var backup: Array = slots.duplicate(true)
	var cost: Dictionary = furnace_core.get_cost(recipe_id, batches)
	for key in cost:
		var left := int(cost[key])
		for i in range(slots.size()):
			if slots[i].get("id") != key: continue
			var used := mini(left, int(slots[i]["quantity"]))
			slots[i]["quantity"] = int(slots[i]["quantity"]) - used
			if int(slots[i]["quantity"]) == 0: slots[i] = {}
			left -= used
			if left == 0: break
		if left > 0:
			_restore_inventory(slots, backup)
			return {"ok": false, "reason": "Materiais insuficientes."}
	records[id]["state"] = Furnace.make_order(furnace_core.get_recipe(recipe_id), preview["unit_cost"], int(preview["duration"]), batches)
	if not _finish_furnace_action(id, {}, slots, backup, ui): return {"ok": false, "reason": "Não foi possível registrar a produção."}
	_play_furnace_insert(id, ui, preview["unit_cost"])
	return {"ok": true, "reason": "Produção iniciada."}

func furnace_collect(id: String, ui: Node) -> Dictionary:
	_tick_furnaces(true)
	var status := furnace_status(id, ui)
	if not status.get("ok", false): return status
	var state: Dictionary = status["state"]
	var ready := int(state.get("ready", 0))
	if ready <= 0: return {"ok": false, "reason": "Nenhuma barra pronta."}
	var inv: Object = ui.get("manager") as Object
	var slots: Array = ui.get("inventory")
	var backup: Array = slots.duplicate(true)
	var previous := state.duplicate(true)
	var left := int(inv.call("_add_item", str(state["output_id"]), ready))
	if left >= ready:
		_restore_inventory(slots, backup)
		return {"ok": false, "reason": "Inventário cheio. Barras preservadas."}
	var notices := _furnace_notices(state, ready)
	var collected_xp := 0
	var old_level := Professions.level_for("metalurgia")
	var new_level := old_level
	for i in range(ready - left):
		var event: Dictionary = notices.pop_front()
		if int(event.get("xp", 0)) <= 0: continue
		if collected_xp == 0:
			old_level = int(event["old"])
			new_level = int(event["new"])
		else:
			old_level = mini(old_level, int(event["old"]))
			new_level = maxi(new_level, int(event["new"]))
		collected_xp += int(event["xp"])
	state["xp_notices"] = notices
	state["ready"] = left
	records[id]["state"] = {} if left == 0 and int(state["pending"]) == 0 else state
	if not _finish_furnace_action(id, previous, slots, backup, ui): return {"ok": false, "reason": "Não foi possível recolher."}
	var output_id: String = str(state["output_id"])
	var remaining_products: Dictionary = {output_id: left} if left > 0 else {}
	_play_processor_collection(id, ui, {output_id: ready}, remaining_products)
	if collected_xp > 0:
		Saves.profession_progressed.emit("metalurgia", collected_xp, old_level, new_level)
	return {"ok": true, "reason": "%d barra(s) recolhida(s)." % (ready - left)}

func furnace_cancel(id: String, ui: Node) -> Dictionary:
	_tick_furnaces(true)
	var status := furnace_status(id, ui)
	if not status.get("ok", false): return status
	var state: Dictionary = status["state"]
	var waiting := int(state.get("pending", 0)) - 1
	if waiting <= 0: return {"ok": false, "reason": "A unidade atual terminará normalmente."}
	var slots: Array = ui.get("inventory")
	var backup: Array = slots.duplicate(true)
	var inv: Object = ui.get("manager") as Object
	var previous := state.duplicate(true)
	for key in state["unit_cost"]:
		if int(inv.call("_add_item", str(key), int(state["unit_cost"][key]) * waiting)) != 0:
			_restore_inventory(slots, backup)
			return {"ok": false, "reason": "Libere espaço para devolver os materiais."}
	state["pending"] = 1
	state["total"] = int(state["completed"]) + 1
	records[id]["state"] = state
	if not _finish_furnace_action(id, previous, slots, backup, ui): return {"ok": false, "reason": "Não foi possível cancelar."}
	return {"ok": true, "reason": "Materiais devolvidos. A última unidade continuará."}

# FIFO de avisos por barra pronta. Barras de saves antigos já foram notificadas.
func _furnace_notices(state: Dictionary, ready: int) -> Array[Dictionary]:
	var notices: Array[Dictionary] = []
	var raw: Variant = state.get("xp_notices", [])
	if raw is Array and raw.size() == ready:
		for event in raw:
			if event is Dictionary and _integer(event.get("xp"), 0, Professions.MAX_XP) and _integer(event.get("old"), 1, Professions.MAX_LEVEL) and _integer(event.get("new"), int(event["old"]), Professions.MAX_LEVEL):
				notices.append(event.duplicate(true))
			else:
				notices.append({"xp": 0, "old": 1, "new": 1})
	else:
		for i in range(ready): notices.append({"xp": 0, "old": 1, "new": 1})
	return notices

func advance_furnaces(seconds: float) -> void:
	if seconds <= 0 or not is_finite(seconds) or not _storage_error().is_empty(): return
	var previous: Dictionary = {}
	var gained := 0
	var start_xp := Professions.total_for("metalurgia")
	for id in records:
		var record: Dictionary = records[id]
		var definition: Dictionary = DEFINITIONS[record["item_id"]]
		if definition.get("station") != "furnace": continue
		var state: Dictionary = record["state"]
		if state.is_empty() or int(state.get("pending", 0)) == 0: continue
		if not Furnace.valid(state, int(definition["tier"]), furnace_core): continue
		previous[id] = state.duplicate(true)
		var completed_before := int(state["completed"])
		var notices := _furnace_notices(state, int(state["ready"]))
		Furnace.advance(state, seconds)
		var recipe := furnace_core.get_recipe(str(state["recipe_id"]))
		for i in range(int(state["completed"]) - completed_before):
			var before := start_xp + gained
			var xp := mini(maxi(0, Professions.MAX_XP - before), maxi(0, int(recipe.get("xp", 0)))) if not world_id.is_empty() else 0
			var old := Professions.describe(before)
			var next := Professions.describe(before + xp)
			notices.append({"xp": xp, "old": int(old["level"]), "new": int(next["level"])})
			gained += xp
		state["xp_notices"] = notices
	if previous.is_empty(): return
	if not _commit():
		for id in previous: records[id]["state"] = previous[id]
		return
	# O estado da produção e o XP são gravados no mesmo Saves.current.
	Professions.award("metalurgia", gained, false)


# Decoração: conexão cardinal, sem alterar a reserva das células nem o save de cercas antigas.
const FENCE_DIRS := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

func _raw_fence_mask(anchor: Vector2i) -> int:
	var mask := 0
	for i in range(4):
		var neighbor := str(occupied.get(anchor + FENCE_DIRS[i], ""))
		if records.has(neighbor) and DecorVisual.is_fence(str(records[neighbor]["item_id"])):
			mask |= 1 << i
	return mask

func _fence_mask(anchor: Vector2i) -> int:
	var mask := _raw_fence_mask(anchor)
	for i in range(4):
		if (mask & (1 << i)) == 0: continue
		var neighbor_cell: Vector2i = anchor + FENCE_DIRS[i]
		var neighbor := str(occupied.get(neighbor_cell, ""))
		if records.has(neighbor) and str(records[neighbor]["item_id"]) == "portao_madeira":
			var vertical := _gate_vertical(_raw_fence_mask(neighbor_cell))
			if vertical != (i == 0 or i == 2): mask &= ~(1 << i)
	return mask

static func _gate_vertical(mask: int) -> bool:
	var vertical := int((mask & 1) != 0) + int((mask & 4) != 0)
	var horizontal := int((mask & 2) != 0) + int((mask & 8) != 0)
	return vertical > horizontal

# A origem de profundidade coincide com a linha física da cerca, não com o
# limite inferior do tile. A arte fica no mesmo lugar; o Y-Sort compara os pés.
static func _fence_sort_origin(rect: Rect2) -> Vector2:
	return rect.get_center()

static func _gate_body_rect(rect: Rect2, vertical: bool) -> Rect2:
	var thin := rect.size * 0.26
	var size := Vector2(thin.x, rect.size.y) if vertical else Vector2(rect.size.x, thin.y)
	return Rect2(rect.get_center() - size * 0.5, size)

func _refresh_fence_near(anchor: Vector2i) -> void:
	# Recalcula cada vizinho uma única vez, inclusive conexões indiretas de portões.
	var affected: Dictionary = {anchor: true}
	for direction in FENCE_DIRS:
		var cell: Vector2i = anchor + direction
		affected[cell] = true
		for next_direction in FENCE_DIRS:
			var next_cell: Vector2i = cell + next_direction
			affected[next_cell] = true
	for cell in affected:
		_refresh_fence(str(occupied.get(cell, "")))

# Retângulos das sombras em coordenadas do mapa. O pé dos postes na
# arte está a 34/48 da altura, perto do centro do tile (34 - 32 px).
static func _fence_shadow_parts(item_id: String, rect: Rect2, mask: int, vertical: bool, opened: bool) -> Array[Rect2]:
	var parts: Array[Rect2] = []
	var unit: Vector2 = rect.size / 16.0
	var center: Vector2 = rect.get_center() + Vector2(0.0, unit.y)
	var post_size: Vector2 = Vector2(8.0, 5.0) * unit
	if item_id == "portao_madeira":
		var axis: Vector2 = Vector2(0.0, 1.0) if vertical else Vector2(1.0, 0.0)
		# Os dois postes permanecem mesmo quando a folha está aberta.
		for side_index in range(2):
			var side: float = -1.0 if side_index == 0 else 1.0
			var post: Vector2 = center + axis * rect.size * (0.37 * side)
			parts.append(Rect2(post - post_size * 0.5, post_size))
		if not opened:
			var rail_size: Vector2 = Vector2(4.0, 16.0) * unit if vertical else Vector2(16.0, 4.0) * unit
			parts.append(Rect2(center - rail_size * 0.5, rail_size))
		return parts
	parts.append(Rect2(center - post_size * 0.5, post_size))
	for i in range(4):
		if (mask & (1 << i)) == 0: continue
		var direction: Vector2 = Vector2(FENCE_DIRS[i])
		var rail_size: Vector2 = Vector2(3.5, 10.0) * unit if direction.x == 0.0 else Vector2(10.0, 3.5) * unit
		var middle: Vector2 = center + direction * rect.size * 0.25
		parts.append(Rect2(middle - rail_size * 0.5, rail_size))
	return parts

func _refresh_fence_shadow(node: Node2D, item_id: String, rect: Rect2, mask: int, vertical: bool, opened: bool) -> void:
	var group := node.get_node_or_null("FenceGroundShadows") as Node2D
	if not is_instance_valid(group):
		group = Node2D.new()
		group.name = "FenceGroundShadows"
		node.add_child(group)
	var parts: Array[Rect2] = _fence_shadow_parts(item_id, rect, mask, vertical, opened)
	# Reaproveita os sprites quando um vizinho muda; não acumula nós.
	while group.get_child_count() < parts.size():
		var shadow := Sprite2D.new()
		shadow.texture = STATION_SHADOW
		shadow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		shadow.z_as_relative = false
		shadow.z_index = -1
		group.add_child(shadow)
	for i in range(group.get_child_count()):
		var shadow := group.get_child(i) as Sprite2D
		shadow.visible = i < parts.size()
		if not shadow.visible: continue
		var area: Rect2 = parts[i]
		shadow.position = group.to_local(area.get_center())
		shadow.scale = area.size / STATION_SHADOW.get_size()
		# A travessa tem uma sombra mais leve que o poste.
		var post_count: int = 2 if item_id == "portao_madeira" else 1
		shadow.modulate.a = 0.95 if i < post_count else 0.65

func _refresh_fence(id: String) -> void:
	if not records.has(id): return
	var record: Dictionary = records[id]
	var item_id := str(record["item_id"])
	if not DecorVisual.is_fence(item_id): return
	var node := object_nodes.get(id) as StaticBody2D
	if not is_instance_valid(node): return
	var anchor := Vector2i(int(record["x"]), int(record["y"]))
	var rect := _bounds(item_id, anchor)
	var mask := _fence_mask(anchor)
	var vertical := _gate_vertical(_raw_fence_mask(anchor))
	var opened := item_id == "portao_madeira" and bool(record["state"].get("open", false))
	var sprite := node.get_node_or_null("ObjectSprite") as Sprite2D
	if is_instance_valid(sprite):
		if item_id == "portao_madeira" and gate_animations.has(id):
			sprite.texture = DecorVisual.gate_texture(vertical, int(gate_animations[id]["frame"]))
		else:
			sprite.texture = DecorVisual.fence_texture(item_id, mask, opened, vertical)
	_refresh_fence_shadow(node, item_id, rect, mask, vertical, opened)
	_invalidate_npc_navigation()
	# Remove shapes immediately from the body before queuing their deletion.
	for child in node.get_children():
		if child is CollisionShape2D:
			node.remove_child(child)
			child.queue_free()
	if opened: return
	var center := node.to_local(rect.get_center())
	var thin := rect.size * 0.26
	if item_id == "portao_madeira":
		_add_fence_shape(node, center, _gate_body_rect(rect, vertical).size)
		return
	_add_fence_shape(node, center, thin)
	for i in range(4):
		if (mask & (1 << i)) == 0: continue
		var direction := Vector2(FENCE_DIRS[i])
		var size := Vector2(thin.x, rect.size.y * 0.5) if direction.x == 0.0 else Vector2(rect.size.x * 0.5, thin.y)
		_add_fence_shape(node, center + direction * rect.size * 0.25, size)

# O estado físico continua autoritativo; animações nunca modificam o save.
func _tick_gate_animations(delta: float) -> void:
	for key in gate_animations.keys():
		var id := str(key)
		var node := object_nodes.get(id) as Node2D
		if not records.has(id) or not is_instance_valid(node):
			gate_animations.erase(id)
			continue
		var anim: Dictionary = gate_animations[id]
		var elapsed := float(anim["elapsed"]) + delta
		var frame := int(anim["frame"])
		var goal := int(anim["target"])
		while elapsed >= DecorVisual.GATE_FRAME_SECONDS and frame != goal:
			elapsed -= DecorVisual.GATE_FRAME_SECONDS
			frame += 1 if frame < goal else -1
		if frame != int(anim["frame"]):
			var record: Dictionary = records[id]
			var anchor := Vector2i(int(record["x"]), int(record["y"]))
			var sprite := node.get_node_or_null("ObjectSprite") as Sprite2D
			if is_instance_valid(sprite):
				sprite.texture = DecorVisual.gate_texture(_gate_vertical(_raw_fence_mask(anchor)), frame)
		if frame == goal:
			gate_animations.erase(id)
		else:
			anim["frame"] = frame
			anim["elapsed"] = elapsed

func _gate_overlaps_player(area: Rect2) -> bool:
	var feet := player.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if is_instance_valid(feet) and feet.shape is RectangleShape2D:
		var shape := feet.shape as RectangleShape2D
		var half := shape.size * 0.5
		var a := feet.to_global(-half)
		var b := feet.to_global(half)
		var player_rect := Rect2(a, b - a).abs()
		return area.grow(0.5).intersects(player_rect, true)
	return area.grow_individual(10, 5, 10, 5).has_point(_foot())

func _add_fence_shape(node: StaticBody2D, center: Vector2, size: Vector2) -> void:
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collision.shape = shape
	collision.position = center
	node.add_child(collision)

func _add_placed_bed(node: Node2D, rect: Rect2) -> void:
	var bed := SleepBed.new()
	bed.name = "SleepPoint"
	bed.home_bed = false
	bed.interaction_radius = REACH
	bed.set_meta("placed_bed", true)
	node.add_child(bed)
	var center := rect.get_center()
	var gap := Vector2(14, 10)
	bed.global_position = Vector2(center.x, rect.end.y + gap.y)
	bed.set_meta("wake_candidates", [bed.global_position, Vector2(rect.position.x - gap.x, center.y), Vector2(rect.end.x + gap.x, center.y), Vector2(center.x, rect.position.y - gap.y)])

func decor_at(point: Vector2) -> String:
	var id := object_at(point)
	if not records.has(id): return ""
	return id if str(records[id]["item_id"]) in ["portao_madeira", "cama_solteiro", "cama_casal", "luminaria"] else ""

func interact_decor(id: String, ui: Node) -> String:
	var error := _storage_error()
	if not error.is_empty(): return error
	error = _inventory_error(ui)
	if not error.is_empty(): return error
	if not records.has(id): return "Objeto indisponível."
	var record: Dictionary = records[id]
	var item_id := str(record["item_id"])
	var anchor := Vector2i(int(record["x"]), int(record["y"]))
	var rect := _bounds(item_id, anchor)
	if not _in_reach(rect): return "Muito longe!"
	if item_id in ["cama_solteiro", "cama_casal"]:
		var node := object_nodes.get(id) as Node2D
		var clock := controller.get("_world_clock") as Node
		if not is_instance_valid(node) or not is_instance_valid(clock): return "Cama indisponível."
		var sleep := clock.get_node_or_null("SleepSystem")
		if not is_instance_valid(sleep) or not bool(sleep.call("request_sleep", node.get_node_or_null("SleepPoint"))): return "Não é possível dormir agora."
		return ""
	if item_id == "luminaria":
		var previous_light: Dictionary = record["state"].duplicate(true)
		var flipped := bool(previous_light.get("flip_h", false))
		record["state"] = previous_light.duplicate(true)
		record["state"]["flip_h"] = not flipped
		if not _commit():
			record["state"] = previous_light
			return "Não foi possível girar a luminária."
		var node_light := object_nodes.get(id) as Node2D
		if is_instance_valid(node_light):
			var sprite_light := node_light.get_node_or_null("ObjectSprite") as Sprite2D
			if is_instance_valid(sprite_light):
				sprite_light.flip_h = not flipped
				sprite_light.position.x = _lamp_visual_shift(rect, _visual_size(item_id, rect), not flipped)
		var effect_light := decor_lights.get(id) as DecorVisual
		if is_instance_valid(effect_light): effect_light.set_facing(not flipped)
		return ""
	if item_id != "portao_madeira": return "Objeto indisponível."
	var previous: Dictionary = record["state"].duplicate(true)
	var opened := bool(previous.get("open", false))
	if opened:
		# A porta não pode fechar sobre os pés do personagem.
		var vertical := _gate_vertical(_raw_fence_mask(anchor))
		if _gate_overlaps_player(_gate_body_rect(rect, vertical)): return "Afaste-se do portão para fechar."
	record["state"] = {"open": not opened}
	if not _commit():
		record["state"] = previous
		return "Não foi possível registrar o portão."
	var last := DecorVisual.GATE_FRAMES - 1
	var current := last if opened else 0
	if gate_animations.has(id): current = int(gate_animations[id]["frame"])
	gate_animations[id] = {"frame": current, "target": 0 if opened else last, "elapsed": 0.0}
	_refresh_fence_near(anchor)
	return ""

func _ambient_darkness() -> float:
	if not is_instance_valid(controller): return 0.0
	var clock := controller.get("_world_clock") as Node
	if is_instance_valid(clock):
		var ambient := clock.get("_world_light") as CanvasModulate
		if is_instance_valid(ambient): return clampf(1.0 - ambient.color.get_luminance(), 0.0, 1.0)
	return 0.0

func _tick_decor_lights(delta: float) -> void:
	if decor_lights.is_empty(): return
	var darkness: float = _ambient_darkness()
	for effect in decor_lights.values():
		if is_instance_valid(effect): effect.update_light(delta, darkness)

# Processamento V1.0. API para a próxima interface e o futuro clique pela hotbar.
func processor_at(point: Vector2) -> String:
	var id := object_at(point)
	if not records.has(id): return ""
	return id if Processor.supports(str(records[id]["item_id"])) else ""

func processor_status(id: String, ui: Node) -> Dictionary:
	var error := _storage_error()
	if not error.is_empty(): return {"ok": false, "reason": error}
	if not is_instance_valid(ui) or not is_instance_valid(player) or not is_instance_valid(ground) or get_tree().paused:
		return {"ok": false, "reason": "Máquina indisponível."}
	error = _inventory_error(ui)
	if not error.is_empty(): return {"ok": false, "reason": error}
	if not records.has(id) or not is_instance_valid(object_nodes.get(id)):
		return {"ok": false, "reason": "Máquina não encontrada."}
	var record: Dictionary = records[id]
	var item_id := str(record["item_id"])
	if not Processor.supports(item_id): return {"ok": false, "reason": "Objeto não é uma máquina."}
	if not _in_reach(_bounds(item_id, Vector2i(int(record["x"]), int(record["y"])))):
		return {"ok": false, "reason": "Muito longe!"}
	var state: Dictionary = record["state"]
	var inv := ui.get("manager") as StorageInventory
	if not Processor.valid(state, item_id, inv): return {"ok": false, "reason": "Produção inválida; dados preservados."}
	return {"ok": true, "item_id": item_id, "state": state.duplicate(true), "capacity": Processor.CAPACITY, "pending": Processor.pending(state), "ready": Processor.ready_count(state), "active": Processor.is_active(state)}

func processor_enqueue(id: String, ui: Node, input_id: String, quantity: int = 1, source_index: int = -1) -> Dictionary:
	_tick_furnaces(true)
	var status := processor_status(id, ui)
	if not status.get("ok", false): return status
	var inv := ui.get("manager") as StorageInventory
	return _apply_processor_result(id, ui, inv, Processor.enqueue(status["state"], str(status["item_id"]), inv, input_id, quantity, source_index))

# Shift + clique esquerdo = um material do slot ativo. Incompatíveis não são consumidos.
# A animação começa apenas após a transação de inventário e estado ser aceita.
func processor_insert_hotbar(id: String, ui: Node) -> Dictionary:
	if not records.has(id) or not is_instance_valid(ui): return {"handled": false}
	var machine := str(records[id]["item_id"])
	var selected: Dictionary = ui.call("get_selected_item")
	var input_id := str(selected.get("id", ""))
	if Processor.recipe(machine, input_id).is_empty(): return {"handled": false}
	if bool(ui.get("inventory_visible")) or bool(ui.get("dragging")):
		return {"handled": true, "ok": false, "reason": "Feche o inventário primeiro."}
	var index: int = ui.call("hotbar_inventory_index")
	if index < StorageInventory.BACKPACK_COUNT or not _slot_matches(ui, input_id):
		return {"handled": true, "ok": false, "reason": "Material não está na hotbar."}
	var result := processor_enqueue(id, ui, input_id, 1, index)
	result["handled"] = true
	if result.get("ok", false): _play_processor_insert(id, ui, input_id)
	return result

func _play_processor_insert(id: String, ui: Node, input_id: String) -> void:
	var node := object_nodes.get(id) as Node2D
	if not is_instance_valid(node) or not is_instance_valid(player): return
	var sprite := node.get_node_or_null("ObjectSprite") as Sprite2D
	if not is_instance_valid(sprite) or sprite.texture == null: return
	var data: Dictionary = storage_inventory.item_db.get(input_id, {})
	var texture: Texture2D = ui.call("_item_texture", input_id, data)
	if texture == null: return
	var area := sprite.get_rect()
	var start := to_local(player.to_global(Vector2(0, 4)))
	var finish := to_local(sprite.to_global(Vector2(area.get_center().x, area.position.y + area.size.y * 0.38)))
	var side := clampf(area.size.x * absf(sprite.scale.x) * 0.45, 10.0, 18.0)
	var fx := ProcessorInsertFX.new()
	fx.name = "ProcessorInsertFX"
	add_child(fx)
	fx.setup(texture, start, finish, side)
	fx.landed.connect(_processor_insert_landed.bind(id, node, ui))

func _processor_insert_landed(id: String, node: Node2D, ui: Node) -> void:
	if not is_instance_valid(node) or node.is_queued_for_deletion() or object_nodes.get(id) != node: return
	var effect := station_visuals.get(id) as StationVisual
	if is_instance_valid(effect): effect.receive_item(station_visual_clock)
	if is_instance_valid(ui): ui.call("_ui_sound", "ui_move")

func _play_furnace_insert(id: String, ui: Node, unit_cost: Dictionary) -> void:
	var node := object_nodes.get(id) as Node2D
	if not is_instance_valid(node) or not is_instance_valid(player) or unit_cost.is_empty(): return
	var sprite := node.get_node_or_null("ObjectSprite") as Sprite2D
	if not is_instance_valid(sprite) or sprite.texture == null or not is_instance_valid(ui): return
	var textures: Array[Texture2D] = []
	for key in unit_cost:
		if int(unit_cost[key]) <= 0: continue
		var input_id: String = str(key)
		var data: Dictionary = storage_inventory.item_db.get(input_id, {})
		var texture: Texture2D = ui.call("_item_texture", input_id, data)
		if texture != null: textures.append(texture)
		if textures.size() >= 5: break
	var area: Rect2 = sprite.get_rect()
	var start: Vector2 = to_local(player.to_global(Vector2(0, 4)))
	var finish: Vector2 = to_local(sprite.to_global(Vector2(area.get_center().x, area.position.y + area.size.y * 0.65)))
	var side: float = clampf(area.size.x * absf(sprite.scale.x) * 0.40, 10.0, 16.0)
	for i in range(textures.size()):
		var spread: float = (float(i) - float(textures.size() - 1) * 0.5) * 8.0
		var fx := ProcessorInsertFX.new()
		fx.name = "FurnaceInsertFX"
		add_child(fx)
		fx.setup(textures[i], start + Vector2(spread, 0), finish + Vector2(spread * 0.35, 0), side)
		if i == 0: fx.landed.connect(_furnace_insert_landed.bind(id, node, ui))

func _furnace_insert_landed(id: String, node: Node2D, ui: Node) -> void:
	if not is_instance_valid(node) or node.is_queued_for_deletion() or object_nodes.get(id) != node: return
	var effect := station_visuals.get(id) as StationVisual
	if is_instance_valid(effect): effect.receive_item(station_visual_clock)
	if is_instance_valid(ui): ui.call("_ui_sound", "ui_move")

func processor_collect(id: String, ui: Node) -> Dictionary:
	_tick_furnaces(true)
	var status := processor_status(id, ui)
	if not status.get("ok", false): return status
	var inv := ui.get("manager") as StorageInventory
	var before: Dictionary = status["state"].get("ready", {}).duplicate(true)
	var result := _apply_processor_result(id, ui, inv, Processor.collect(status["state"], str(status["item_id"]), inv))
	if result.get("ok", false):
		var after: Dictionary = result["state"].get("ready", {})
		_play_processor_collection(id, ui, before, after)
	return result

# Somente produtos efetivamente transferidos geram o efeito; nunca altera o inventário.
func _play_processor_collection(id: String, ui: Node, before: Dictionary, after: Dictionary) -> void:
	var node := object_nodes.get(id) as Node2D
	if not is_instance_valid(node) or not is_instance_valid(player) or not is_instance_valid(ui): return
	var sprite := node.get_node_or_null("ObjectSprite") as Sprite2D
	if not is_instance_valid(sprite) or sprite.texture == null: return
	var effect := station_visuals.get(id) as StationVisual
	if is_instance_valid(effect):
		effect.set_processor_products(after, storage_inventory.item_db, station_visual_clock)
		effect.receive_item(station_visual_clock)
	var area: Rect2 = sprite.get_rect()
	var start: Vector2 = to_local(sprite.to_global(Vector2(area.get_center().x, area.position.y)))
	var finish: Vector2 = to_local(player.to_global(Vector2(0, 4)))
	var displayed: int = 0
	for key in before:
		if int(before[key]) <= int(after.get(key, 0)): continue
		var data: Dictionary = storage_inventory.item_db.get(str(key), {})
		var tex: Texture2D = ui.call("_item_texture", str(key), data)
		if tex == null: continue
		var fx := ProcessorInsertFX.new()
		fx.name = "ProcessorCollectFX"
		add_child(fx)
		fx.setup(tex, start + Vector2(float(displayed) * 3.0, 0), finish + Vector2(float(displayed) * 2.0, 0), 15.0)
		displayed += 1
		if displayed >= 5: break

func processor_cancel(id: String, ui: Node) -> Dictionary:
	_tick_furnaces(true)
	var status := processor_status(id, ui)
	if not status.get("ok", false): return status
	var inv := ui.get("manager") as StorageInventory
	return _apply_processor_result(id, ui, inv, Processor.cancel(status["state"], str(status["item_id"]), inv))

func _apply_processor_result(id: String, ui: Node, inv: StorageInventory, result: Dictionary) -> Dictionary:
	if not result.get("ok", false): return result
	if not records.has(id) or inv == null or inv.save_blocked or inv.world_id != world_id or not _storage_error().is_empty():
		return {"ok": false, "reason": "Máquina indisponível."}
	var item_id := str(records[id]["item_id"])
	var previous: Dictionary = records[id]["state"]
	var proposed: Dictionary = result["state"]
	var slots: Array = result["inventory"]
	if not Processor.valid(proposed, item_id, inv) or not Storage.valid_slots(slots, StorageInventory.SLOT_COUNT, inv):
		return {"ok": false, "reason": "Operação inválida; itens preservados."}
	records[id]["state"] = proposed
	if not _commit(slots):
		records[id]["state"] = previous
		return {"ok": false, "reason": "Não foi possível registrar a operação."}
	for i in range(inv.inventory.size()): inv.inventory[i] = slots[i]
	set_processor_visual(id, Processor.is_active(proposed), Processor.ready_count(proposed) > 0)
	if is_instance_valid(ui): ui.call("_refresh_all")
	return {"ok": true, "moved": result["moved"], "state": proposed.duplicate(true)}

# Mesmo relógio monotônico das fornalhas: sem contar pausa ou jogo fechado.
func advance_processors(seconds: float) -> void:
	if seconds <= 0.0 or not is_finite(seconds) or not _storage_error().is_empty(): return
	var previous: Dictionary = {}
	for id in records:
		var record: Dictionary = records[id]
		var item_id := str(record["item_id"])
		if not Processor.supports(item_id): continue
		var state: Dictionary = record["state"]
		if state.is_empty(): continue
		if not Processor.is_active(state): continue # advance() valida uma única vez.
		var next := Processor.advance(state, item_id, storage_inventory, seconds)
		if next == state: continue
		previous[id] = state
		record["state"] = next
	if previous.is_empty(): return
	if not _commit():
		for id in previous: records[id]["state"] = previous[id]

func building_mode_active() -> bool:
	return is_instance_valid(building_placement) and bool(building_placement.call("active"))

func start_building_mode(id: String, station_id: String, ui: Node) -> String:
	if not is_instance_valid(building_placement): return "Construções só podem ser posicionadas na fazenda."
	var context := station_context(station_id, ui)
	if not bool(context.get("ok", false)) or context.get("station") != "building_management": return "Bancada indisponível."
	if bool(controller.call("is_busy")): return "Termine a ação atual primeiro."
	return str(building_placement.call("begin", id, ui))

# A mesma validação é usada na prévia e na confirmação; sem limite de alcance
# da bancada, pois a câmera livre pode percorrer a fazenda inteira.
func building_rejection(id: String, anchor: Vector2i) -> String:
	var error := _storage_error()
	if not error.is_empty(): return error
	if map_id != BUILDING_DB.FARM_SCENE or world_id.is_empty(): return "Fazenda indisponível."
	if BUILDINGS.site_action(id).is_empty(): return "Construção indisponível."
	var area := BUILDING_DB.footprint(id, anchor)
	var soil: Dictionary = farm.get("soil")
	# Uma varredura de recursos por área (até 24 células), não por célula.
	# A confirmação chama este método novamente, com um índice novo.
	var resource_cells: Dictionary = farm.call("resource_cells_for_area", area)
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var cell := Vector2i(x, y)
			var center: Vector2 = ground.call("map_to_local", cell)
			var point := ground.to_global(center)
			if not _layer_has_tile(ground, point) or bool(farm.call("is_water_source", cell)): return "Escolha terra firme."
			if soil.has(cell) or bool(farm.call("has_sapling", cell)): return "Terreno cultivado ou com muda."
			if bool(farm.call("_occupied", cell, id, resource_cells)): return "Terreno ocupado."
			for layer_name in ["NonFarmable", "Objects", "Builds", "Above"]:
				var layer := ground.get_parent().get_node_or_null(layer_name) as Node2D
				if is_instance_valid(layer) and _layer_has_tile(layer, point): return "Terreno ocupado."
	var rect := building_bounds(area)
	if _gate_overlaps_player(rect): return "O jogador ocupa este espaço."
	var shape := RectangleShape2D.new()
	shape.size = (rect.size - Vector2(2, 2)).max(Vector2.ONE)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, rect.get_center())
	query.collide_with_bodies = true
	query.collide_with_areas = false
	query.collision_mask = 0xffffffff
	# Ao mover, a instalação selecionada não é um obstáculo para si mesma.
	if is_instance_valid(building_placement):
		var own_rid: RID = building_placement.call("collision_rid", id)
		if own_rid.is_valid(): query.exclude = [own_rid]
	if not get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty(): return "Espaço bloqueado por colisão."
	return ""

func building_bounds(area: Rect2i) -> Rect2:
	var tile := _tile_size()
	var center: Vector2 = ground.call("map_to_local", area.position)
	var start := ground.to_global(center - tile * 0.5)
	var end := ground.to_global(center - tile * 0.5 + tile * Vector2(area.size))
	return Rect2(start, end - start).abs()
