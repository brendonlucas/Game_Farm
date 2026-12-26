extends Node
## V1.6.1 — roteamento visual; não altera InputEvent, inventário ou save.
const ResourceCursor = preload("res://scripts/cursors/ResourceCursor.gd")
const WORLD := "world"
const UI := "ui"
const OVERLAY := "overlay"
# As consultas de mundo podem percorrer recursos, construções e validar solo.
# Não precisam seguir o FPS; animação e UI continuam por quadro.
const WORLD_QUERY_INTERVAL_MS: int = 83
const TEXTURES := {
	"default": preload("res://assets/ui/cursors/default.png"),
	"interact": preload("res://assets/ui/cursors/interact.png"),
	"pickup": preload("res://assets/ui/cursors/pickup.png"),
	"harvest": preload("res://assets/ui/cursors/harvest.png"),
	"talk": preload("res://assets/ui/cursors/talk.png"),
	"chest": preload("res://assets/ui/cursors/chest.png"),
	"craft": preload("res://assets/ui/cursors/craft.png"),
	"pickaxe": preload("res://assets/ui/cursors/pickaxe.png"),
	"axe": preload("res://assets/ui/cursors/axe.png"),
	"hoe": preload("res://assets/ui/cursors/hoe.png"),
	"scythe": preload("res://assets/ui/cursors/scythe.png"),
	"water": preload("res://assets/ui/cursors/water.png"),
	"plant": preload("res://assets/ui/cursors/plant.png"),
	"fertilize": preload("res://assets/ui/cursors/fertilize.png"),
	"sword": preload("res://assets/ui/cursors/sword.png"),
	"machine": preload("res://assets/ui/cursors/machine.png"),
	"fire": preload("res://assets/ui/cursors/fire.png"),
	"sleep": preload("res://assets/ui/cursors/sleep.png"),
	"gate_open": preload("res://assets/ui/cursors/gate_open.png"),
	"gate_close": preload("res://assets/ui/cursors/gate_close.png"),
	"rotate": preload("res://assets/ui/cursors/rotate.png"),
	"insert": preload("res://assets/ui/cursors/insert.png"),
	"remove": preload("res://assets/ui/cursors/remove.png"),
	"fish": preload("res://assets/ui/cursors/fish.png"),
	"blocked": preload("res://assets/ui/cursors/blocked.png"),
	"point": preload("res://assets/ui/cursors/point.png"),
	"grab": preload("res://assets/ui/cursors/grab.png"),
	"drag": preload("res://assets/ui/cursors/drag.png"),
	"text": preload("res://assets/ui/cursors/text.png"),
	"ui_blocked": preload("res://assets/ui/cursors/ui_blocked.png"),
}
const HOTSPOTS := {
	"default": Vector2(2, 2),
	"interact": Vector2(2, 2),
	"pickup": Vector2(2, 2),
	"harvest": Vector2(2, 2),
	"talk": Vector2(2, 2),
	"chest": Vector2(2, 2),
	"craft": Vector2(2, 2),
	"pickaxe": Vector2(2, 2),
	"axe": Vector2(2, 2),
	"hoe": Vector2(2, 2),
	"scythe": Vector2(2, 2),
	"water": Vector2(2, 2),
	"plant": Vector2(2, 2),
	"fertilize": Vector2(2, 2),
	"sword": Vector2(2, 2),
	"machine": Vector2(2, 2),
	"fire": Vector2(2, 2),
	"sleep": Vector2(2, 2),
	"gate_open": Vector2(2, 2),
	"gate_close": Vector2(2, 2),
	"rotate": Vector2(2, 2),
	"insert": Vector2(2, 2),
	"remove": Vector2(2, 2),
	"fish": Vector2(2, 2),
	"blocked": Vector2(2, 2),
	"point": Vector2(12, 3),
	"grab": Vector2(17, 15),
	"drag": Vector2(16, 16),
	"text": Vector2(16, 16),
	"ui_blocked": Vector2(16, 16),
}
const NATIVE_SHAPES := {
	"default": Input.CURSOR_ARROW,
	"point": Input.CURSOR_POINTING_HAND,
	"grab": Input.CURSOR_CAN_DROP,
	"drag": Input.CURSOR_DRAG,
	"text": Input.CURSOR_IBEAM,
	"ui_blocked": Input.CURSOR_FORBIDDEN,
}
# Pulso de cor somente no símbolo: ponta e hotspot permanecem fixos.
const ANIMATION_STEP: float = 0.22
const ANIMATED := {
	"interact": [preload("res://assets/ui/cursors/interact.png"), preload("res://assets/ui/cursors/interact_pulse_1.png"), preload("res://assets/ui/cursors/interact_pulse_2.png"), preload("res://assets/ui/cursors/interact_pulse_1.png")],
	"insert": [preload("res://assets/ui/cursors/insert.png"), preload("res://assets/ui/cursors/insert_pulse_1.png"), preload("res://assets/ui/cursors/insert_pulse_2.png"), preload("res://assets/ui/cursors/insert_pulse_1.png")],
	"pickup": [preload("res://assets/ui/cursors/pickup.png"), preload("res://assets/ui/cursors/pickup_pulse_1.png"), preload("res://assets/ui/cursors/pickup_pulse_2.png"), preload("res://assets/ui/cursors/pickup_pulse_1.png")],
}
var _animation_elapsed: float = 0.0
var _applied_frame: int = -1
var _providers: Dictionary = {}
var _sequence: int = 0
var _applied: String = ""
var _scene_id: int = -1
var _native_override: bool = false
var _world_next_query_ms: int = 0
var _world_candidates: Array = []

func _invalidate_world_query() -> void:
	_world_next_query_ms = 0
	_world_candidates.clear()

static func world_query_due(now_ms: int, next_ms: int) -> bool:
	return now_ms >= next_ms

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 100
	register_native_cursors()

func register_native_cursors() -> void:
	for key in NATIVE_SHAPES:
		Input.set_custom_mouse_cursor(TEXTURES[key], NATIVE_SHAPES[key], HOTSPOTS[key])
	_applied = "default"
	_applied_frame = 0
	_animation_elapsed = 0.0
	_native_override = false

# Um provedor por proprietário e escopo. Retorne "" para não reivindicar o cursor.
# A função deve ser somente leitura, sem consumir eventos nem executar ações.
func register_provider(owner: Node, resolver: Callable, priority: int = 0, scope: String = WORLD) -> bool:
	if not is_instance_valid(owner) or not resolver.is_valid(): return false
	if scope not in [WORLD, UI, OVERLAY]: return false
	var key: String = "%d:%s" % [owner.get_instance_id(), scope]
	_sequence += 1
	_providers[key] = {"owner": weakref(owner), "resolver": resolver, "priority": priority, "scope": scope, "order": _sequence}
	if scope == WORLD: _invalidate_world_query()
	return true

func unregister_provider(owner: Node, scope: String = WORLD) -> void:
	if is_instance_valid(owner):
		_providers.erase("%d:%s" % [owner.get_instance_id(), scope])
		if scope == WORLD: _invalidate_world_query()

func active_cursor() -> String:
	return _applied if not _applied.is_empty() else "default"

static func valid_cursor(key: String) -> bool:
	return TEXTURES.has(key)

# Regra pura para os testes: overlay > escopo elegível > prioridade > ordem.
static func select_cursor(candidates: Array, over_ui: bool, paused: bool) -> String:
	var best: String = "default"
	var best_scope: int = -1
	var best_priority: int = 0
	var best_order: int = -1
	for candidate in candidates:
		var key: String = str(candidate.get("cursor", ""))
		if not valid_cursor(key): continue
		var scope: String = str(candidate.get("scope", WORLD))
		var rank: int = -1
		if scope == OVERLAY: rank = 2
		elif scope == UI and over_ui: rank = 1
		elif scope == WORLD and not over_ui and not paused: rank = 0
		if rank < 0: continue
		var priority: int = int(candidate.get("priority", 0))
		var order: int = int(candidate.get("order", 0))
		if rank > best_scope or (rank == best_scope and (priority > best_priority or (priority == best_priority and order > best_order))):
			best = key
			best_scope = rank
			best_priority = priority
			best_order = order
	return best

# Classificação somente visual. Campos de texto mantêm precedência sobre botões ancestrais.
static func control_cursor(hovered: Control) -> String:
	var current: Node = hovered
	while is_instance_valid(current) and current is Control:
		if current is LineEdit: return "text" if (current as LineEdit).editable else "ui_blocked"
		if current is TextEdit: return "text" if (current as TextEdit).editable else "ui_blocked"
		if current is BaseButton: return "ui_blocked" if (current as BaseButton).disabled else "point"
		# Sliders e barras de rolagem conservam sua interação nativa.
		if current is Slider or current is ScrollBar: return ""
		var shape: int = (current as Control).mouse_default_cursor_shape
		for key in NATIVE_SHAPES:
			if key != "default" and shape == int(NATIVE_SHAPES[key]): return str(key)
		current = current.get_parent()
	return ""

# Controles interativos (inclusive filhos de botões) bloqueiam o mundo.
# Um painel decorativo do HUD não bloqueia por si só.
static func interactive_control(hovered: Control) -> bool:
	var current: Node = hovered
	while is_instance_valid(current) and current is Control:
		if current is BaseButton or current is LineEdit or current is TextEdit or current is Range or current is ItemList or current is Tree or current is ScrollContainer: return true
		current = current.get_parent()
	return not control_cursor(hovered).is_empty()

func world_pointer_blocked(viewport: Viewport, inventory_ui: Node) -> bool:
	if not is_instance_valid(viewport) or get_tree().paused: return true
	if is_instance_valid(inventory_ui):
		if bool(inventory_ui.get("inventory_visible")) or bool(inventory_ui.get("dragging")): return true
		var hotbar: Control = inventory_ui.get("hotbar_panel") as Control
		if is_instance_valid(hotbar) and hotbar.is_visible_in_tree() and Rect2(Vector2.ZERO, hotbar.size).has_point(hotbar.get_local_mouse_position()): return true
	return interactive_control(viewport.gui_get_hovered_control())

static func animation_frame(key: String, elapsed: float) -> int:
	if not ANIMATED.has(key): return 0
	return posmod(floori(maxf(0.0, elapsed) / ANIMATION_STEP), 4)

func _apply_cursor(key: String, native_override: bool = false, delta: float = 0.0) -> void:
	var next: String = key if valid_cursor(key) else "default"
	if next != _applied or native_override != _native_override:
		_animation_elapsed = 0.0
	else:
		_animation_elapsed = fmod(_animation_elapsed + maxf(delta, 0.0), ANIMATION_STEP * 4.0)
	var frame: int = animation_frame(next, _animation_elapsed)
	if next == _applied and native_override == _native_override and frame == _applied_frame: return
	var texture: Texture2D = TEXTURES[next]
	if ANIMATED.has(next): texture = ANIMATED[next][frame]
	if native_override:
		for native_key in NATIVE_SHAPES:
			Input.set_custom_mouse_cursor(texture, NATIVE_SHAPES[native_key], HOTSPOTS[next])
	else:
		if _native_override: register_native_cursors()
		Input.set_custom_mouse_cursor(texture, Input.CURSOR_ARROW, HOTSPOTS[next])
	_applied = next
	_applied_frame = frame
	_native_override = native_override

func _process(_delta: float) -> void:
	var tree: SceneTree = get_tree()
	var scene: Node = tree.current_scene
	var current_id: int = scene.get_instance_id() if is_instance_valid(scene) else 0
	if current_id != _scene_id:
		_scene_id = current_id
		_invalidate_world_query()
		_apply_cursor("default")
		return
	var viewport: Viewport = get_viewport()
	if not is_instance_valid(scene) or not get_window().has_focus() or Input.mouse_mode != Input.MOUSE_MODE_VISIBLE or not viewport.get_visible_rect().has_point(viewport.get_mouse_position()):
		_invalidate_world_query()
		_apply_cursor("default")
		return
	var hovered: Control = viewport.gui_get_hovered_control()
	var over_ui: bool = is_instance_valid(hovered) and hovered.is_visible_in_tree()
	var inventory_ui: Node = tree.get_first_node_in_group("player_inventory_ui")
	var inventory_here: bool = is_instance_valid(inventory_ui) and inventory_ui.is_inside_tree() and (scene == inventory_ui or scene.is_ancestor_of(inventory_ui))
	if inventory_here: over_ui = world_pointer_blocked(viewport, inventory_ui)
	if inventory_here and not tree.paused and bool(inventory_ui.get("dragging")):
		_invalidate_world_query()
		_apply_cursor("drag", true)
		return
	var candidates: Array = []
	var ui_key: String = ""
	if over_ui:
		if inventory_here and inventory_ui.has_method("cursor_for_control"):
			ui_key = str(inventory_ui.call("cursor_for_control", hovered))
		if ui_key.is_empty(): ui_key = control_cursor(hovered)
		if not ui_key.is_empty(): candidates.append({"cursor": ui_key, "scope": UI, "priority": 10, "order": 0})
	# Guarda também resultados vazios: em terreno livre não repete a busca
	# completa em cada frame. Não usa movimento do mouse como gatilho ilimitado.
	var allow_world: bool = not over_ui and not tree.paused
	if not allow_world: _invalidate_world_query()
	var refresh_world: bool = allow_world and world_query_due(Time.get_ticks_msec(), _world_next_query_ms)
	if refresh_world:
		_world_candidates.clear()
		# Nome e cursor usam a mesma autorização e retângulo de hover.
		var drop_key: String = ResourceCursor.drop_cursor(viewport)
		if not drop_key.is_empty(): _world_candidates.append({"cursor": drop_key, "scope": WORLD, "priority": 100, "order": 0})
	# keys() é um snapshot; a remoção de provedores antigos é segura nesta iteração.
	for key in _providers.keys():
		if not _providers.has(key): continue
		var entry: Dictionary = _providers[key]
		var ref: WeakRef = entry["owner"]
		var owner: Node = ref.get_ref() as Node
		var resolver: Callable = entry["resolver"]
		if not is_instance_valid(owner) or not resolver.is_valid() or owner.is_queued_for_deletion():
			_providers.erase(key)
			continue
		if not owner.is_inside_tree(): continue
		if owner != scene and not scene.is_ancestor_of(owner): continue
		var scope: String = str(entry["scope"])
		if scope == WORLD and not refresh_world: continue
		if scope == UI and not over_ui: continue
		var result: Variant = resolver.call()
		if result is String or result is StringName:
			var candidate: Dictionary = {"cursor": str(result), "scope": scope, "priority": entry["priority"], "order": entry["order"]}
			if scope == WORLD: _world_candidates.append(candidate)
			else: candidates.append(candidate)
	if refresh_world:
		# Agenda após a busca: não acumula consultas atrasadas em FPS baixo.
		_world_next_query_ms = Time.get_ticks_msec() + WORLD_QUERY_INTERVAL_MS
	if allow_world: candidates.append_array(_world_candidates)
	var selected: String = select_cursor(candidates, over_ui, tree.paused)
	_apply_cursor(selected, (over_ui or is_instance_valid(hovered)) and selected != "default", _delta)
