extends Control
class_name PlayerInventoryUI

const ProductQuality = preload("res://scripts/economy/ProductQuality.gd")
const ItemShadow = preload("res://scripts/ui/ItemIconShadow.gd")

## Inventário funcional de exemplo para Godot 4.x.
## Os dados dos itens ficam em items_database.json.

@export_range(0.4, 1.0, 0.05) var inventory_scale: float = 0.70
@export var panel_width: float = 1060.0
@export var panel_height: float = 290.0
@export var slot_size: float = 82.0
@export var slot_gap: float = 8.0
@export var bottom_margin: float = 16.0
@export var database_path: String = "res://data/items/items_database.json"

const BACKPACK_COUNT := 30
const SLOT_COUNT := 40
@export_range(0.4, 1.0, 0.05) var hotbar_scale: float = 0.70
@export var title_font_size: int = 32
var ref_title: Label
var ref_tab_marker: TextureRect
var ref_count: Label
var ref_tip: Panel
var ref_tip_label: Label
var ref_status: Control
var ref_craft: Control
var ref_skills: Control
var ref_relationships: Control
var relationship_scroll: ScrollContainer
var relationship_list: VBoxContainer
var relationship_known: Label
var relationship_best: Label
var relationship_fade_top: TextureRect
var relationship_fade_bottom: TextureRect
var relationship_detail: Control
var social_season_index := 0
const SOCIAL_CALENDAR = preload("res://scripts/npcs/NPCSocialCalendar.gd")
var relationship_list_offset: int = 0
var skill_scroll: ScrollContainer
var skill_canvas: Control
var skill_tabs: Array[Button] = []
var skill_nodes: Array[Button] = []
var skill_glows: Array[Panel] = []
var skill_category: int = 0
var skill_selected: int = 0
var skill_title: Label
var skill_description: Label
var skill_points: Label
const FishingProgress = preload("res://scripts/fishing/FishingProgress.gd")
const SkillProgress = preload("res://scripts/skills/SkillProgress.gd")
const FishingCatalog = preload("res://scripts/fishing/FishingCatalogUI.gd")
const FishingCollection = preload("res://scripts/fishing/FishingCollection.gd")
var fishing_catalog: Control
var fishing_catalog_from_hotbar: bool = false
const FishingGear = preload("res://scripts/fishing/FishingGear.gd")
var fishing_skill_buy: Button
var fishing_skill_summary: Label
var fishing_skill_bar: ProgressBar
var skill_detail_icon: TextureRect
const SKILL_ART := "res://assets/ui/inventory_reference/skills/"
var craft_grid: GridContainer
var craft_scroll: ScrollContainer
var craft_materials: VBoxContainer
var craft_title: Label
var craft_icon: TextureRect
var craft_buttons: Array[Button] = []
var craft_slot_images: Array[TextureRect] = []
var craft_item_images: Array[TextureRect] = []
var craft_item_shadows: Array[TextureRect] = []
var craft_slot_glows: Array[TextureRect] = []
var craft_name_labels: Array[Label] = []
var craft_gray_material: ShaderMaterial
var craft_selected: int = 0
const CRAFT_ART := "res://assets/ui/inventory_reference/crafting/"
const RELATIONSHIP_ART := "res://assets/ui/inventory_reference/relationships/"
const NPC_FRIENDSHIP = preload("res://scripts/npcs/NPCFriendship.gd")
const Professions = preload("res://scripts/crafting/ProfessionProgress.gd")
var profession_panel: Control
var profession_toggle: Button
var profession_tree_parts: Array[Control] = []
var profession_rows: Dictionary = {}
var profession_selected: String = "fabricacao"
var profession_detail: Label
var profession_detail_title: Label
var profession_detail_meta: Label
var profession_toast: Panel
var profession_toast_label: Label
var profession_toast_until: int = 0
var profession_toast_events: Dictionary = {}
var craft_profession_label: Label
var furnace_profession_label: Label
const CraftingCore = preload("res://scripts/crafting/CraftingManager.gd")
var crafting_core: CraftingCore = CraftingCore.new()
var craft_recipes: Array[Dictionary] = []
var craft_quantity: int = 1
# Armazenamento V1.1: contexto independente de uma estação de crafting.
var storage_source: Node
var storage_id: String = ""
var storage_page: Control
var storage_check_elapsed: float = 0.0
const STORAGE_SIZE := Vector2(378, 740)
const STORAGE_SLOT := 48
const STORAGE_GAP := 6
const STORAGE_GRID_WIDTH := 6 * STORAGE_SLOT + 5 * STORAGE_GAP
const STORAGE_CHEST_HEIGHT := 4 * STORAGE_SLOT + 3 * STORAGE_GAP
const STORAGE_SECTION_BG := Color("#f5dbaf")
const STORAGE_BG := Color("#f8d49e")
var storage_chest_cells: Array[Panel] = []
var storage_player_cells: Array[Panel] = []
var storage_chest_count: Label
var storage_player_count: Label
var storage_title: Label
var storage_kind: Label
var storage_title_edit: LineEdit
var storage_color_button: MenuButton
var storage_color_swatches: Array[Texture2D] = []
var storage_chest_icon: TextureRect
var storage_chest_icon_shadow: TextureRect
var storage_header_band: Panel
var storage_chest_section: Panel
var storage_player_section: Panel
var storage_footer_band: Panel
const StoragePersonalization = preload("res://scripts/storage/StorageCore.gd")
const StorageChestVisual = preload("res://scripts/storage/ChestVisual.gd")
const STORAGE_COLOR_NAMES := ["Original", "Vermelho", "Azul", "Verde", "Roxo", "Amarelo", "Branco", "Preto"]
var storage_scroll: ScrollContainer
var storage_fade_top: TextureRect
var storage_fade_bottom: TextureRect
var storage_snapshot: Dictionary = {}
var storage_player_snapshot: Array = []
var storage_tip_key: String = ""
var storage_drag_player := false
var storage_drag_index := -1
var storage_drag_stack: Dictionary = {}
var storage_drag_quantity := 0
var storage_menu: Panel
var storage_amount: SpinBox
var storage_hint: Label
var craft_station_manager: Node
var craft_station_id: String = ""
var craft_station: String = "manual"
var craft_station_tier: int = 1
var craft_station_name: String = ""
var craft_search: LineEdit
var craft_filter: CheckButton
var craft_list_bg: Panel
var craft_list_count: Label
var craft_empty_hint: Label
var craft_list_fade_top: TextureRect
var craft_list_fade_bottom: TextureRect
var craft_max: int = 0
var craft_create: Button
var craft_minus: Button
var craft_plus: Button
var craft_max_button: Button
var craft_quantity_label: Label
var craft_quantity_caption: Label
var craft_quantity_bg: Panel
var craft_result_label: Label
var craft_note: Label
var furnace_panel: Panel
var furnace_output_icon: TextureRect
var furnace_title: Label
var furnace_status_label: Label
var furnace_progress: ProgressBar
var furnace_time: Label
var furnace_ready_label: Label
var furnace_reserved: Label
var furnace_collect_button: Button
var furnace_cancel_button: Button
var furnace_message: Label
var furnace_ui_elapsed: float = 0.0
var furnace_feedback_until: int = 0
var status_portrait: TextureRect
var status_name: Label
var status_fills: Dictionary = {}
var status_attributes: VBoxContainer
const STATUS_ART := "res://assets/ui/inventory_reference/status/"
var ref_equip: Control
const EQUIP_ART := "res://assets/ui/inventory_reference/equipment/"
const EQUIP_KEYS := ["head", "body", "legs", "boots", "gloves", "ring", "necklace", "rune"]
var equip_buttons: Dictionary = {}
var equip_item_icons: Dictionary = {}
var equip_grid: GridContainer
var equip_scroll: ScrollContainer
var equip_fade_top: TextureRect
var equip_fade_bottom: TextureRect
var equip_notice: Label
var equip_portrait: TextureRect
var equipped_items: Dictionary = {}
var hotbar_panel: Panel
var selected_slot: int = 0
var selected_label: Label
const HOTBAR_PAD := 10.0
const HOTBAR_NAME_HEIGHT := 30.0

func _hotbar_width() -> float:
	return slot_size * 10.0 + slot_gap * 9.0 + HOTBAR_PAD * 2.0

func _hotbar_height() -> float:
	return slot_size + HOTBAR_PAD * 2.0

# Área reservada inclusive quando o slot selecionado está vazio, evitando saltos de câmera.
func interior_hud_reserve(view: Vector2) -> float:
	var factor := minf(hotbar_scale, minf(maxf(1.0, view.x - 24.0) / _hotbar_width(), view.y / (_hotbar_height() + 60.0)))
	return bottom_margin + (_hotbar_height() + HOTBAR_NAME_HEIGHT + 6.0) * factor + 12.0
var art_cache: Dictionary = {}
var shortcut_box: VBoxContainer
var shortcut_rows: Array[Control] = []
const ART := "res://assets/ui/inventory/"
const C_OUTLINE := Color("#63351e")
const C_BORDER := Color("#a95a2c")
const C_PANEL := Color("#f3cf88")
const C_SLOT := Color("#dfaa65")
const C_TEXT := Color("#63351e")
const C_TRASH := Color("#d18b48")

const Manager = preload("res://scripts/inventory/InventoryManager.gd")
var manager: Manager = Manager.new()
var item_db: Dictionary:
	get: return manager.item_db
var inventory: Array[Dictionary]:
	get: return manager.inventory
var slot_panels: Array[Panel] = []
var icon_rects: Array[TextureRect] = []
var icon_shadows: Array[TextureRect] = []
var name_labels: Array[Label] = []
var quantity_labels: Array[Label] = []
var water_tracks: Array[ColorRect] = []
var water_fills: Array[ColorRect] = []
var main_panel: Panel
var character_page: Control
var backpack_scroll: ScrollContainer
var backpack_row_step: int = 78
var other_page: Control
var active_tab := 0
var tab_buttons: Array[Button] = []
var detail_name: Label
var detail_text: Label
var detail_category: Label
var detail_price: Label
var detail_icon: TextureRect
var player_summary: Label
var stat_values: Dictionary = {}
var stat_bars: Dictionary = {}
var selected_backpack := -1
var action_menu: Panel
var action_title: Label
var action_hint: Label
var action_buttons: VBoxContainer
var action_index: int = -1
var action_snapshot: Dictionary = {}
var action_world: String = ""
const MENU_HEIGHT := 666.0
const MENU_WIDTH := 328.0
# Preserve the original content layout inside the decorative frame.
const FRAME_INSET := Vector2(14.0, 14.0)
const FRAME_SIZE := Vector2(MENU_WIDTH, MENU_HEIGHT) + FRAME_INSET * 2.0
const BACKPACK_SLOT_SIZE := 70.0
const BACKPACK_SLOT_WIDTH := 80.0
# The artwork is 364 x 32. Keep the fill inside its inner dark track.
const STAT_FILL_WIDTH := 346.0
const STAT_FILL_HEIGHT := 16.0
var trash_button: Button
var trash_box: Panel
var trash_open := false
var inventory_visible := true
var dragging := false
var drag_source := -1
var drag_preview: Control
const MANUAL_DROP_SCENE = preload("res://scenes/world/resources/ItemDrop.tscn")
const DROP_SAVE_KEY := "manual_ground_drops"
const MAX_MANUAL_DROPS := 1000
var manual_drop_records: Dictionary = {}
var manual_drop_map: String = ""
var manual_drop_ready := false
var manual_drop_error := ""
var tooltip: Panel
var craft_tooltip_key: String = ""
var tooltip_label: Label
var tooltip_icon: TextureRect
var tooltip_category: Label
var tooltip_rarity: Label
var tooltip_description: Label
var tooltip_stats: Label
var tooltip_rows: Control
var tooltip_body: Control
var tooltip_footer: TextureRect
var tooltip_rarity_value: Label
var tooltip_description_panel: Panel
var tooltip_rarity_panel: Panel
var tooltip_row_nodes: Array[Control] = []
const TIP_ART := "res://assets/ui/tooltip/"
@export_range(0.40, 1.0, 0.05) var tooltip_scale: float = 0.70
const TIP_WIDTH := 392.0
var tooltip_separator: ColorRect
var tooltip_header: Panel
var tooltip_decoration: Control
var tooltip_accent := Color("#b78a59")
var tooltip_rarity_rank: int = 0
var game_bold_font: SystemFont
@export var gameplay_font: Font
@export var gameplay_bold_font: Font
@export var tooltip_full := false
var status_label: Label
const PickupFeed = preload("res://scripts/inventory/PickupFeed.gd")
var pickup_feed: PickupFeed
@export var demo_items_on_first_run := false

const ProcessorPanelScript = preload("res://scripts/processing/ProcessorPanel.gd")
var processor_panel: Control
const BuildingPanelScript = preload("res://scripts/buildings/BuildingPanel.gd")
var building_panel: Control

const ShippingPanelScript = preload("res://scripts/economy/ShippingPanel.gd")
var shipping_panel: Control

func is_shipping_panel_open() -> bool:
	return is_instance_valid(shipping_panel)

func _open_shipping_panel(source: Node, station_id: String) -> void:
	_set_inventory_visible(true)
	main_panel.hide()
	_hide_tooltip()
	shipping_panel = ShippingPanelScript.new()
	add_child(shipping_panel)
	shipping_panel.call("setup", self, source, station_id)
	_layout_inventory_panel()

func _close_shipping_panel() -> void:
	if not is_shipping_panel_open(): return
	var panel := shipping_panel
	shipping_panel = null
	panel.hide()
	remove_child(panel)
	panel.queue_free()
	_hide_tooltip()

const AnimalPanelScript = preload("res://scripts/animals/AnimalManagementPanel.gd")
var animal_panel: Control

func is_animal_panel_open() -> bool:
	return is_instance_valid(animal_panel)

func open_animal_panel(id: String) -> bool:
	if inventory_visible or dragging or get_tree().paused or manager.save_blocked: return false
	_set_inventory_visible(true)
	main_panel.hide()
	_hide_tooltip()
	animal_panel = AnimalPanelScript.new()
	add_child(animal_panel)
	animal_panel.call("setup", self, id)
	_layout_inventory_panel()
	return true

func _close_animal_panel() -> void:
	if not is_animal_panel_open(): return
	var panel := animal_panel
	animal_panel = null
	panel.hide()
	remove_child(panel)
	panel.queue_free()
	_hide_tooltip()

func is_building_panel_open() -> bool:
	return is_instance_valid(building_panel)

func _open_building_panel(source: Node, station_id: String) -> void:
	_set_inventory_visible(true)
	main_panel.hide()
	building_panel = BuildingPanelScript.new()
	add_child(building_panel)
	building_panel.call("setup", self, source, station_id)
	_layout_inventory_panel()

func _close_building_panel() -> void:
	if not is_building_panel_open(): return
	var panel := building_panel
	building_panel = null
	panel.hide()
	remove_child(panel)
	panel.queue_free()
	_hide_tooltip()

# Consulta visual V1.5: não muda seleção, arraste, inventário ou save.
func cursor_for_control(hovered: Control) -> String:
	if not is_instance_valid(hovered) or not is_ancestor_of(hovered): return ""
	var current: Node = hovered
	while is_instance_valid(current) and current != self:
		var player_index: int = int(current.get_meta("cursor_inventory_index", current.get_meta("storage_player_index", -1)))
		var chest_index: int = int(current.get_meta("storage_chest_index", -1))
		if player_index >= 0 or chest_index >= 0:
			if manager.save_blocked or get_tree().paused or is_processor_open() or is_building_panel_open() or is_animal_panel_open() or is_shipping_panel_open(): return "ui_blocked"
			if not inventory_visible:
				return "point" if player_index >= BACKPACK_COUNT else "default"
			if not is_storage_open() and active_tab != 0: return "ui_blocked"
			var slots: Array = inventory if chest_index < 0 else storage_snapshot.get("slots", [])
			var index: int = player_index if chest_index < 0 else chest_index
			return "grab" if index >= 0 and index < slots.size() and not slots[index].is_empty() else "default"
		current = current.get_parent()
	return ""

func is_processor_open() -> bool:
	return is_instance_valid(processor_panel)

func open_processor(source: Node, machine_id: String) -> String:
	if inventory_visible or dragging or get_tree().paused or not is_instance_valid(source):
		return "Não é possível abrir a máquina."
	if not source.is_in_group("placed_object_manager") or not source.has_method("processor_status"):
		return "Máquina inválida."
	var status: Dictionary = source.call("processor_status", machine_id, self)
	if not status.get("ok", false): return str(status.get("reason", "Máquina indisponível."))
	_set_inventory_visible(true)
	main_panel.hide()
	processor_panel = ProcessorPanelScript.new()
	add_child(processor_panel)
	processor_panel.call("setup", self, source, machine_id, status)
	_layout_inventory_panel()
	return ""

func _close_processor() -> void:
	if not is_processor_open(): return
	var panel := processor_panel
	processor_panel = null
	panel.hide()
	remove_child(panel)
	panel.queue_free()
	_hide_tooltip()

func _ready() -> void:
	add_to_group("player_inventory_ui")
	manager.initialize(database_path, demo_items_on_first_run)
	if crafting_core.load_database():
		craft_recipes = crafting_core.list_recipes("manual")
	_build_ui()
	_build_profession_toast()
	Saves.profession_progressed.connect(_on_profession_progressed)
	pickup_feed = PickupFeed.new()
	add_child(pickup_feed)
	var stored_equipment: Variant = Saves.current.get("equipment", {})
	if stored_equipment is Dictionary: equipped_items = stored_equipment.duplicate(true)
	status_label.text = manager.message
	selected_slot = clampi(int(Saves.current.get("hotbar_selected", 0)), 0, 9)
	_refresh_all()
	_set_inventory_visible(false)
	resized.connect(_layout_inventory_panel)
	call_deferred("_restore_manual_drops")

func _process(_delta: float) -> void:
	if is_storage_open():
		storage_check_elapsed += _delta
		if storage_check_elapsed >= 0.2:
			storage_check_elapsed = 0.0
			if not _storage_context_valid():
				_set_inventory_visible(false)
	if is_instance_valid(profession_toast) and profession_toast.visible and (Time.get_ticks_msec() >= profession_toast_until or get_tree().paused):
		profession_toast.hide()
		profession_toast_events.clear()
	if inventory_visible and craft_station != "manual" and not _craft_station_valid():
		_set_inventory_visible(false)
	if active_tab == 4 and inventory_visible and skill_selected >= 0 and skill_selected < skill_glows.size():
		var glow := skill_glows[skill_selected]
		if is_instance_valid(glow):
			glow.modulate.a = 0.78 + 0.22 * sin(float(Time.get_ticks_msec()) * 0.004)
	_animate_craft_selection(_delta)
	if inventory_visible and active_tab == 3 and craft_station == "furnace" and is_instance_valid(furnace_panel) and furnace_panel.visible and not get_tree().paused:
		furnace_ui_elapsed += _delta
		if furnace_ui_elapsed >= 0.1:
			furnace_ui_elapsed = 0.0
			if not _refresh_furnace_panel(): _refresh_crafting()
	if is_instance_valid(pickup_feed):
		pickup_feed.visible = not inventory_visible and not get_tree().paused
		pickup_feed.update_feed(_delta, get_viewport_rect().size, hotbar_panel.position.y - 12.0)
	if get_tree().paused:
		_close_action_menu()
		_hide_tooltip()
		if inventory_visible: _set_inventory_visible(false)
		shortcut_box.hide()
		hotbar_panel.hide()
		return
	shortcut_box.visible = not inventory_visible
	hotbar_panel.show()
	_layout_profession_toast()
	if is_storage_open():
		_update_storage_tooltip()
	else:
		_update_craft_tooltip()
	if dragging and is_instance_valid(drag_preview):
		_position_drag_preview()
	if is_instance_valid(ref_tip) and ref_tip.visible:
		var bounds := get_viewport_rect()
		var pos := get_global_mouse_position() + Vector2(18, 12)
		var dims := ref_tip.size * ref_tip.scale
		if pos.x + dims.x > bounds.end.x: pos.x = get_global_mouse_position().x - dims.x - 12
		ref_tip.global_position = pos.clamp(bounds.position, (bounds.end - dims).max(bounds.position))
	if is_instance_valid(tooltip) and tooltip.visible:
		var bounds := get_viewport_rect()
		var pos := get_global_mouse_position() + Vector2(18, 20)
		var tip_size := tooltip.size * tooltip.scale
		if pos.x + tip_size.x > bounds.end.x:
			pos.x = get_global_mouse_position().x - tip_size.x - 12
		if pos.y + tip_size.y > bounds.end.y:
			pos.y = get_global_mouse_position().y - tip_size.y - 12
		tooltip.global_position = pos.clamp(bounds.position, (bounds.end - tip_size).max(bounds.position))

func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var regular := SystemFont.new()
	regular.font_names = PackedStringArray(["Arial", "Segoe UI", "Noto Sans", "DejaVu Sans"])
	regular.font_weight = 400
	regular.hinting = TextServer.HINTING_LIGHT
	regular.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	# Keep text sharp when the inventory Control is scaled down.
	regular.multichannel_signed_distance_field = true
	regular.msdf_pixel_range = 16
	regular.msdf_size = 48
	game_bold_font = SystemFont.new()
	game_bold_font.font_names = regular.font_names
	game_bold_font.font_weight = 400
	game_bold_font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	var ui_theme := Theme.new()
	ui_theme.default_font = regular
	ui_theme.default_font_size = 16
	theme = ui_theme
	main_panel = Panel.new()
	main_panel.name = "InventoryPanel"
	main_panel.custom_minimum_size = Vector2(MENU_WIDTH, MENU_HEIGHT)
	main_panel.size = Vector2(MENU_WIDTH, MENU_HEIGHT)
	main_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	add_child(main_panel)
	# Frame is authored at the complete logical dimensions; no nine-slice seams.
	var frame_bg := TextureRect.new()
	frame_bg.name = "FrameBG"
	frame_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame_bg.stretch_mode = TextureRect.STRETCH_SCALE
	frame_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	frame_bg.texture = load("res://assets/ui/inventory_reference/panel.png") as Texture2D
	frame_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_panel.add_child(frame_bg)
	frame_bg.position = Vector2.ZERO
	frame_bg.size = Vector2(MENU_WIDTH, MENU_HEIGHT)

	_build_character_menu()

	var grid := GridContainer.new()
	grid.name = "SlotsGrid"
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", int(slot_gap))
	grid.add_theme_constant_override("v_separation", int(slot_gap))
	var backpack_side := minf(slot_size, BACKPACK_SLOT_SIZE)
	var backpack_gap := 8.0
	var backpack_width := backpack_side
	grid.add_theme_constant_override("h_separation", int(backpack_gap))
	grid.add_theme_constant_override("v_separation", int(backpack_gap))
	backpack_row_step = roundi(backpack_side + backpack_gap)
	backpack_scroll = ScrollContainer.new()
	backpack_scroll.name = "BackpackScroll"
	backpack_scroll.position = Vector2(39, 102)
	backpack_scroll.size = Vector2(243, backpack_side * 6.0 + backpack_gap * 5.0)
	backpack_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	backpack_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	backpack_scroll.focus_mode = Control.FOCUS_NONE
	backpack_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	backpack_scroll.clip_contents = true
	backpack_scroll.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	character_page.add_child(backpack_scroll)
	grid.mouse_filter = Control.MOUSE_FILTER_PASS
	backpack_scroll.add_child(grid)
	var scrollbar := backpack_scroll.get_v_scroll_bar()
	scrollbar.custom_minimum_size.x = 12.0
	backpack_scroll.add_theme_constant_override("scrollbar_h_separation", 5)
	scrollbar.focus_mode = Control.FOCUS_NONE
	scrollbar.add_theme_stylebox_override("scroll", _scroll_style(Color("#d6a16c"), Color("#b77c44")))
	scrollbar.add_theme_stylebox_override("scroll_focus", _scroll_style(Color("#d6a16c"), Color("#b77c44")))
	scrollbar.add_theme_stylebox_override("grabber", _scroll_style(Color("#edbd84"), Color("#ad713c")))
	scrollbar.add_theme_stylebox_override("grabber_highlight", _scroll_style(Color("#f1c17e"), Color("#8d542c")))
	scrollbar.add_theme_stylebox_override("grabber_pressed", _scroll_style(Color("#ae703d"), Color("#754321")))
	scrollbar.value_changed.connect(func(_value: float): _hide_tooltip())

	hotbar_panel = Panel.new()
	hotbar_panel.name = "HotbarPanel"
	hotbar_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hotbar_panel.add_theme_stylebox_override("panel", _art_style("hotbar_frame_v2", 8))
	add_child(hotbar_panel)
	var hot_grid := GridContainer.new()
	hot_grid.columns = 10
	hot_grid.add_theme_constant_override("h_separation", int(slot_gap))
	hot_grid.position = Vector2(HOTBAR_PAD, HOTBAR_PAD)
	hotbar_panel.add_child(hot_grid)
	selected_label = Label.new()
	selected_label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	selected_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	selected_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	selected_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	selected_label.add_theme_stylebox_override("normal", _art_style("hotbar_name_v2", 7))
	selected_label.add_theme_color_override("font_color", Color("#fff2df"))
	selected_label.add_theme_font_size_override("font_size", 18)
	selected_label.clip_text = true
	selected_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	selected_label.add_theme_font_override("font", _bold_font())
	selected_label.position = Vector2((_hotbar_width() - 300) / 2, -HOTBAR_NAME_HEIGHT - 6)
	selected_label.size = Vector2(300, HOTBAR_NAME_HEIGHT)
	hotbar_panel.add_child(selected_label)
	for i in range(SLOT_COUNT):
		var slot := Panel.new()
		slot.name = "Slot_%02d" % i
		if i < BACKPACK_COUNT: slot.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		var side: float = backpack_side if i < BACKPACK_COUNT else slot_size
		var slot_width: float = backpack_width if i < BACKPACK_COUNT else side
		slot.custom_minimum_size = Vector2(slot_width, side)
		slot.add_theme_stylebox_override("panel", _ref_style("slot") if i < BACKPACK_COUNT else _art_style("hotbar_slot_v2"))
		slot.mouse_filter = Control.MOUSE_FILTER_STOP
		slot.gui_input.connect(_on_slot_input.bind(i))
		slot.mouse_entered.connect(_highlight_slot.bind(i))
		slot.mouse_entered.connect(_show_slot_tooltip.bind(i))
		slot.mouse_exited.connect(_unhighlight_slot.bind(i))
		slot.mouse_exited.connect(_hide_tooltip)
		if i < BACKPACK_COUNT:
			grid.add_child(slot)
		else:
			hot_grid.add_child(slot)
			var number := Label.new()
			number.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			number.text = str((i - BACKPACK_COUNT + 1) % 10)
			number.position = Vector2(7, 3)
			number.z_index = 2
			number.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_style_label(number, 15)
			number.add_theme_color_override("font_color", Color("#ffefd0"))
			number.add_theme_color_override("font_outline_color", Color("#52351f"))
			number.add_theme_constant_override("outline_size", 3)
			number.add_theme_font_override("font", _bold_font())
			slot.add_child(number)
		slot_panels.append(slot)
		slot.set_meta("cursor_inventory_index", i)
		if i >= BACKPACK_COUNT: slot.set_meta("storage_player_index", i)

		var icon := TextureRect.new()
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var icon_side := minf(60.0, maxf(1.0, side - 12.0))
		icon.position = Vector2((slot_width - icon_side) / 2, minf(10.0, (side - icon_side) / 2.0))
		icon.size = Vector2(icon_side, icon_side)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var icon_shadow := _icon_shadow(slot, null, icon.position, icon.size, Vector2(2, 2), 0.20)
		slot.add_child(icon)
		icon_shadows.append(icon_shadow)
		icon_rects.append(icon)

		var item_name := Label.new()
		item_name.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		item_name.position = Vector2(2, 1)
		item_name.size = Vector2(slot_width - 4, 15)
		item_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		item_name.add_theme_font_size_override("font_size", 8)
		item_name.add_theme_color_override("font_color", C_TEXT)
		item_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(item_name)
		name_labels.append(item_name)

		var amount := Label.new()
		amount.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		amount.position = Vector2(4, side - 29)
		amount.size = Vector2(slot_width - 9, 25)
		amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		amount.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		_style_label(amount, 21 if i < BACKPACK_COUNT else 19)
		amount.add_theme_font_override("font", _bold_font())
		amount.add_theme_color_override("font_color", Color("#fffaf0"))
		amount.add_theme_color_override("font_outline_color", Color("#472a19"))
		amount.add_theme_constant_override("outline_size", 4)
		amount.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(amount)
		quantity_labels.append(amount)
		var water_track := ColorRect.new()
		water_track.color = Color("#251b15")
		water_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
		water_track.position = Vector2(7, side - 11)
		water_track.size = Vector2(slot_width - 14, 7)
		slot.add_child(water_track)
		var water_fill := ColorRect.new()
		water_fill.color = Color("#39a6ec")
		water_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		water_fill.position = Vector2(1, 1)
		water_fill.size = Vector2(water_track.size.x - 2, 5)
		water_track.add_child(water_fill)
		water_track.hide()
		water_tracks.append(water_track)
		water_fills.append(water_fill)
		_build_fishing_equipped_marker(slot)

	_build_footer()
	status_label.visible = false
	_build_drag_preview()
	_build_tooltip()
	_build_action_menu()

func _build_inventory_title() -> void:
	var plaque := Control.new()
	plaque.name = "InventoryTitlePlaque"
	plaque.size = Vector2(minf(420.0, panel_width - 24.0), 66.0)
	plaque.position = Vector2(floorf((panel_width - plaque.size.x) / 2.0), -33.0)
	plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plaque.z_index = 2
	main_panel.add_child(plaque)
	var art := Panel.new()
	art.size = plaque.size
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.add_theme_stylebox_override("panel", _art_style("title", 12))
	plaque.add_child(art)

	var title := Label.new()
	title.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var player_name := str(Saves.current.get("name", "")).strip_edges()
	title.text = player_name if not player_name.is_empty() else "Player Inventory"
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.position = Vector2(12, 8)
	title.size = plaque.size - Vector2(24, 20)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.add_theme_font_size_override("font_size", title_font_size)
	title.add_theme_font_override("font", _bold_font())
	title.add_theme_color_override("font_color", Color("#fff2df"))
	title.add_theme_color_override("font_shadow_color", Color("#32150f"))
	title.add_theme_constant_override("shadow_offset_x", 2)
	title.add_theme_constant_override("shadow_offset_y", 2)
	plaque.add_child(title)

func _build_trash() -> void:
	trash_button = Button.new()
	trash_button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	trash_button.focus_mode = Control.FOCUS_NONE
	trash_button.text = ""
	trash_button.tooltip_text = "Abrir/fechar lixeira"
	trash_button.position = Vector2(panel_width - 78, panel_height - 67)
	trash_button.size = Vector2(54, 48)
	trash_button.add_theme_font_size_override("font_size", 12)
	trash_button.add_theme_color_override("font_color", C_TEXT)
	trash_button.add_theme_stylebox_override("normal", _art_style("trash"))
	trash_button.add_theme_stylebox_override("hover", _art_style("trash"))
	trash_button.add_theme_stylebox_override("pressed", _art_style("trash"))
	trash_button.pressed.connect(_toggle_trash)
	main_panel.add_child(trash_button)

	trash_box = Panel.new()
	trash_box.name = "TrashDropArea"
	trash_box.position = Vector2(panel_width - 205, panel_height - 112)
	trash_box.size = Vector2(112, 92)
	trash_box.visible = false
	trash_box.add_theme_stylebox_override("panel", _panel_style(Color("#edbd79"), C_BORDER, 4))
	trash_box.mouse_filter = Control.MOUSE_FILTER_STOP
	main_panel.add_child(trash_box)
	var symbol := Label.new()
	symbol.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	symbol.text = "LIXO"
	symbol.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	symbol.position = Vector2(0, 5)
	symbol.size = Vector2(112, 48)
	symbol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_style_label(symbol, 18)
	trash_box.add_child(symbol)
	var hint := Label.new()
	hint.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	hint.text = "SOLTE AQUI"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.position = Vector2(0, 54)
	hint.size = Vector2(112, 24)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_style_label(hint, 11)
	trash_box.add_child(hint)

func _build_footer() -> void:
	shortcut_box = VBoxContainer.new()
	shortcut_box.name = "InventoryShortcutHUD"
	shortcut_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shortcut_box.add_theme_constant_override("separation", 6)
	add_child(shortcut_box)
	for pair in [["I", "Inventário"], ["O", "Organizar"], ["T", "Dicas"], ["ESC", "Fechar / Pausa"], ["Esq.", "Arrastar"], ["Dir.", "Opções do item"], ["Shift", "Transferir"]]:
		var row := Panel.new()
		row.custom_minimum_size = Vector2(190, 34)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_stylebox_override("panel", _art_style("title", 10))
		shortcut_box.add_child(row)
		shortcut_rows.append(row)
		var key := Label.new()
		key.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		key.name = "Key"
		key.text = pair[0]
		key.position = Vector2(4, 3)
		key.size = Vector2(40, 28)
		key.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		key.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		key.mouse_filter = Control.MOUSE_FILTER_IGNORE
		key.add_theme_stylebox_override("normal", _art_style("key", 6))
		_style_label(key, 14)
		key.add_theme_font_override("font", _bold_font())
		row.add_child(key)
		var desc := Label.new()
		desc.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		desc.text = pair[1]
		desc.position = Vector2(50, 3)
		desc.size = Vector2(135, 28)
		desc.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		desc.add_theme_color_override("font_color", Color("#fff2df"))
		desc.add_theme_font_size_override("font_size", 15)
		row.add_child(desc)
	status_label = Label.new()
	status_label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	status_label.position = Vector2(26, panel_height - 40)
	status_label.size = Vector2(panel_width - 150, 20)
	status_label.add_theme_font_size_override("font_size", 16)
	status_label.add_theme_color_override("font_color", C_TEXT)
	status_label.visible = false
	main_panel.add_child(status_label)
	_update_shortcut_hud()

func _update_shortcut_hud() -> void:
	if not is_instance_valid(shortcut_box): return
	var key := shortcut_rows[0].get_node("Key") as Label
	key.text = OS.get_keycode_string(int(Settings.values.get("inventory", KEY_I)))
	shortcut_rows[1].visible = inventory_visible
	shortcut_rows[2].visible = inventory_visible
	for i in range(4, shortcut_rows.size()):
		shortcut_rows[i].visible = inventory_visible
	_layout_inventory_panel()

func _layout_inventory_panel() -> void:
	_close_action_menu()
	_close_storage_menu()
	if not is_instance_valid(hotbar_panel) or not is_instance_valid(shortcut_box): return
	var available := get_viewport_rect().size
	var factor := minf(available.y / 756.0, available.x / 800.0) * inventory_scale / 0.7
	factor = clampf(factor, 0.1, minf(available.y / 720.0, available.x / 450.0))
	main_panel.scale = Vector2.ONE * factor
	main_panel.size = Vector2(MENU_WIDTH, MENU_HEIGHT)
	main_panel.position = Vector2(112, 38) * factor
	var bar_height := _hotbar_height()
	var bar_width := _hotbar_width()
	var left := (MENU_WIDTH + 120.0) * factor if inventory_visible and not is_processor_open() and not is_building_panel_open() and not is_animal_panel_open() and not is_shipping_panel_open() else 0.0
	if is_storage_open() and is_instance_valid(storage_page):
		# Align with the normal inventory, using the full vertical space beside the hotbar.
		var top := main_panel.position.y
		var storage_left := main_panel.position.x
		var room := maxf(1.0, available.y - top - bottom_margin)
		# Keep enough horizontal space for a usable hotbar on narrow windows.
		var storage_width := maxf(1.0, available.x * 0.58 - storage_left - 12.0)
		var storage_scale := minf(factor, minf(storage_width / STORAGE_SIZE.x, room / STORAGE_SIZE.y))
		storage_page.scale = Vector2.ONE * storage_scale
		storage_page.position = Vector2(storage_left, top)
		left = storage_page.position.x + STORAGE_SIZE.x * storage_scale + 12.0 * factor
	var free_width := maxf(1.0, available.x - left - 24.0)
	var bar_factor := minf(hotbar_scale, minf(free_width / bar_width, available.y / (bar_height + 60.0)))
	hotbar_panel.scale = Vector2.ONE * bar_factor
	hotbar_panel.size = Vector2(bar_width, bar_height)
	hotbar_panel.position = Vector2(left + (available.x - left - bar_width * bar_factor) / 2.0, available.y - bottom_margin - bar_height * bar_factor)
	var side_scale := minf(1.0, available.x / 1100.0)
	shortcut_box.scale = Vector2.ONE * side_scale
	shortcut_box.position = Vector2(available.x - 190.0 * side_scale - 12.0, maxf(12.0, available.y - bottom_margin - 74.0 * side_scale - bar_height * bar_factor))
	shortcut_box.visible = not inventory_visible
	if is_processor_open():
		processor_panel.call("fit", available, available.y - hotbar_panel.position.y + 8.0)
	if is_building_panel_open():
		building_panel.call("fit", available, available.y - hotbar_panel.position.y + 8.0)
	if is_animal_panel_open():
		animal_panel.call("fit", available, available.y - hotbar_panel.position.y + 8.0)
	if is_shipping_panel_open():
		shipping_panel.call("fit", available, available.y - hotbar_panel.position.y + 8.0)

func _build_drag_preview() -> void:
	drag_preview = Control.new()
	drag_preview.size = Vector2(48, 48)
	drag_preview.visible = false
	drag_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drag_preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	drag_preview.z_index = 100
	add_child(drag_preview)

func _position_drag_preview() -> void:
	var factor := clampf(main_panel.scale.x, 0.65, 1.25)
	drag_preview.scale = Vector2.ONE * factor
	drag_preview.global_position = get_global_mouse_position() - Vector2(24, 24) * factor

func _bold_font() -> Font:
	return theme.default_font

func _tooltip_text(parent: Control, pos: Vector2, dimensions: Vector2, font_size: int, color: Color, bold: bool = false) -> Label:
	var label := Label.new()
	label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	label.position = pos
	label.size = dimensions
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if bold: label.add_theme_font_override("font", _bold_font())
	parent.add_child(label)
	return label

func _tip_panel(parent: Control, art: String, pos: Vector2, dims: Vector2, margin: int = 8) -> Panel:
	var panel := Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.position = pos
	panel.size = dims
	var style := StyleBoxTexture.new()
	style.texture = load(TIP_ART + art + ".png") as Texture2D
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style.set_texture_margin(side, margin)
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	return panel

func _tip_image(parent: Control, path: String, pos: Vector2, dims: Vector2) -> TextureRect:
	var tex := TextureRect.new()
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_SCALE
	tex.position = pos
	tex.size = dims
	tex.texture = load(TIP_ART + path + ".png") as Texture2D
	parent.add_child(tex)
	return tex

func _build_tooltip() -> void:
	tooltip = _tip_panel(self, "frame", Vector2.ZERO, Vector2(TIP_WIDTH, 340), 35)
	tooltip.hide()
	tooltip.z_index = 110
	tooltip_header = _tip_panel(tooltip, "header", Vector2(14, 14), Vector2(364, 88), 12)
	var icon_slot := _tip_panel(tooltip_header, "icon_frame", Vector2(10, 10), Vector2(68, 68), 12)
	tooltip_icon = TextureRect.new()
	tooltip_icon.position = Vector2(7, 7)
	tooltip_icon.size = Vector2(54, 54)
	tooltip_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tooltip_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tooltip_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_slot.add_child(tooltip_icon)
	tooltip_label = _tooltip_text(tooltip_header, Vector2(87, 8), Vector2(267, 42), 21, Color("#fff0d0"), true)
	tooltip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tooltip_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var badge := _tip_panel(tooltip_header, "category_badge", Vector2(87, 53), Vector2(247, 25), 8)
	tooltip_category = _tooltip_text(badge, Vector2(5, 0), Vector2(237, 25), 15, Color("#58321d"))
	tooltip_category.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tooltip_category.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tooltip_body = Control.new()
	tooltip_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tooltip_body.position = Vector2(23, 111)
	tooltip_body.size = Vector2(346, 200)
	tooltip.add_child(tooltip_body)
	tooltip_rarity_panel = _tip_panel(tooltip_body, "attribute_row", Vector2.ZERO, Vector2(346, 33))
	_tip_image(tooltip_rarity_panel, "icons/star", Vector2(6, 4), Vector2(25, 25))
	tooltip_rarity = _tooltip_text(tooltip_rarity_panel, Vector2(37, 0), Vector2(120, 33), 17, Color("#58321d"))
	tooltip_rarity.text = "Raridade:"
	tooltip_rarity.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var rarity_badge := _tip_panel(tooltip_rarity_panel, "rarity_badge", Vector2(170, 3), Vector2(170, 27))
	tooltip_rarity_value = _tooltip_text(rarity_badge, Vector2(3, 0), Vector2(164, 27), 17, Color("#58321d"))
	tooltip_rarity_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tooltip_rarity_value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tooltip_description_panel = _tip_panel(tooltip_body, "description_frame", Vector2(0, 41), Vector2(346, 60))
	_tip_image(tooltip_description_panel, "icons/plant", Vector2(8, 10), Vector2(32, 32))
	tooltip_description = _tooltip_text(tooltip_description_panel, Vector2(48, 7), Vector2(289, 46), 17, Color("#58321d"))
	tooltip_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tooltip_description.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tooltip_rows = Control.new()
	tooltip_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tooltip_body.add_child(tooltip_rows)
	tooltip_footer = _tip_image(tooltip_body, "separator", Vector2.ZERO, Vector2(346, 8))
	tooltip_separator = ColorRect.new()
	tooltip_separator.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tooltip_separator.hide()
	tooltip.add_child(tooltip_separator)
	tooltip_decoration = Control.new()
	tooltip_decoration.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tooltip.add_child(tooltip_decoration)
	tooltip_decoration.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tooltip_decoration.draw.connect(_draw_tooltip_decoration)
	tooltip.resized.connect(tooltip_decoration.queue_redraw)

func _tip_row(title: String, value: String, icon: String, index: int) -> void:
	var row := _tip_panel(tooltip_rows, "attribute_row", Vector2(0, index * 35), Vector2(346, 31))
	tooltip_row_nodes.append(row)
	_tip_image(row, "icons/" + icon, Vector2(5, 3), Vector2(25, 25))
	var key := _tooltip_text(row, Vector2(36, 0), Vector2(150, 31), 15, Color("#58321d"))
	key.text = title + ":"
	key.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var badge := _tip_panel(row, "value_frame", Vector2(181, 3), Vector2(160, 25))
	var val := _tooltip_text(badge, Vector2(4, 0), Vector2(152, 25), 15, Color("#58321d"))
	val.text = value
	val.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	val.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS

func _set_tooltip_decoration(rarity: String) -> void:
	_tooltip_rarity_palette(rarity)
	_tooltip_refresh_decoration()

func _tooltip_rarity_palette(rarity: String) -> void:
	tooltip_rarity_rank = 0
	tooltip_accent = Color("#b78a59")
	match rarity.strip_edges().to_lower():
		"incomum", "uncommon":
			tooltip_rarity_rank = 1
			tooltip_accent = Color("#65bb53")
		"raro", "rare":
			tooltip_rarity_rank = 2
			tooltip_accent = Color("#55a9f5")
		"épico", "epico", "epic":
			tooltip_rarity_rank = 3
			tooltip_accent = Color("#b778e8")
		"lendário", "lendario", "legendary":
			tooltip_rarity_rank = 4
			tooltip_accent = Color("#ffc84b")
		"mítico", "mitico", "mythic":
			tooltip_rarity_rank = 5
			tooltip_accent = Color("#f36b65")

func _tooltip_refresh_decoration() -> void:
	tooltip_separator.color = tooltip_accent.darkened(0.22)
	tooltip_decoration.queue_redraw()

func _draw_tooltip_decoration() -> void:
	var w: float = tooltip.size.x
	var h: float = tooltip.size.y
	var accent := tooltip_accent
	var shade := accent.darkened(0.58)
	var shine := accent.lightened(0.42)
	var thickness: float = 2.0 if tooltip_rarity_rank < 2 else 3.0
	# Narrow colored rails, safely outside the content area (x = 14..336).
	for x_value in [5.0, w - 5.0 - thickness]:
		var x: float = float(x_value)
		tooltip_decoration.draw_rect(Rect2(x - 1.0, 12.0, thickness + 2.0, h - 24.0), shade)
		tooltip_decoration.draw_rect(Rect2(x, 14.0, thickness, h - 28.0), accent)
	# Pixel-style corner brackets with small reflective highlights.
	var arm: float = 12.0 + float(tooltip_rarity_rank) * 3.0
	for x_value in [4.0, w - 4.0 - arm]:
		var x: float = float(x_value)
		for y_value in [4.0, h - 7.0]:
			var y: float = float(y_value)
			tooltip_decoration.draw_rect(Rect2(x, y, arm, 3.0), shade)
			tooltip_decoration.draw_rect(Rect2(x + 1.0, y, arm - 2.0, 1.0), shine)
	# Higher rarities receive progressively more inset gems along both sides.
	var gem_count: int = mini(3, tooltip_rarity_rank)
	if h < 120.0: gem_count = mini(1, gem_count)
	for x_value in [7.5, w - 7.5]:
		var x: float = float(x_value)
		for i in range(gem_count):
			var y: float = roundf(h * float(i + 1) / float(gem_count + 1))
			var center := Vector2(x, y)
			tooltip_decoration.draw_colored_polygon(PackedVector2Array([center + Vector2(0, -9), center + Vector2(6, 0), center + Vector2(0, 9), center + Vector2(-6, 0)]), shade)
			tooltip_decoration.draw_colored_polygon(PackedVector2Array([center + Vector2(0, -6), center + Vector2(4, 0), center + Vector2(0, 6), center + Vector2(-4, 0)]), accent)
			tooltip_decoration.draw_rect(Rect2(center + Vector2(-1, -3), Vector2(2, 3)), shine)

func _on_slot_input(event: InputEvent, index: int) -> void:
	if get_tree().get_first_node_in_group("building_placement_active") != null or get_tree().get_first_node_in_group("map_transition_active") != null: return
	if is_instance_valid(fishing_catalog): return
	if is_processor_open() or is_building_panel_open() or is_animal_panel_open() or is_shipping_panel_open(): return
	if is_storage_open():
		if index >= BACKPACK_COUNT: _on_storage_slot_input(event, true, index)
		return
	if get_tree().paused or manager.save_blocked or dragging or (inventory_visible and active_tab != 0):
		return
	if not inventory_visible:
		if index >= BACKPACK_COUNT and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_select_hotbar(index - BACKPACK_COUNT)
		return
	if event is InputEventMouseButton and event.pressed:
		if index == _fishing_locked_slot():
			status_label.text = "Vara em uso durante a pesca."
			get_viewport().set_input_as_handled()
			return
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.ctrl_pressed and not inventory[index].is_empty():
				var before: Array = inventory.duplicate(true)
				manager._split_stack(index)
				if before != inventory:
					_ui_sound("ui_move")
					_refresh_all()
				get_viewport().set_input_as_handled()
				return
			if event.shift_pressed:
				_quick_transfer(index)
				return
			if not inventory[index].is_empty():
				_ui_sound("ui_pick")
				dragging = true
				drag_source = index
				_hide_tooltip()
				_update_drag_preview(index)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			if not inventory[index].is_empty():
				_open_action_menu(index)
			get_viewport().set_input_as_handled()

func _input(event: InputEvent) -> void:
	if get_tree().get_first_node_in_group("building_placement_active") != null or get_tree().get_first_node_in_group("map_transition_active") != null: return
	if get_tree().paused: return
	if is_instance_valid(fishing_catalog):
		if event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_ESCAPE or event.is_action_pressed("inventory")):
			_close_fishing_catalog()
			get_viewport().set_input_as_handled()
		return
	if is_processor_open() or is_building_panel_open() or is_animal_panel_open() or is_shipping_panel_open():
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode == KEY_ESCAPE or event.is_action_pressed("inventory"):
				_set_inventory_visible(false)
				get_viewport().set_input_as_handled()
		return
	if is_storage_open():
		_storage_input(event)
		return
	if inventory_visible and craft_station != "manual" and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE or (event.is_action_pressed("inventory") and not craft_search.has_focus()):
			_set_inventory_visible(false)
			get_viewport().set_input_as_handled()
			return
	if is_instance_valid(action_menu) and action_menu.visible:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode == KEY_ESCAPE:
				_close_action_menu()
				get_viewport().set_input_as_handled()
				return
			if not event.is_action_pressed("inventory"):
				get_viewport().set_input_as_handled()
				return
		if event is InputEventMouseButton and event.pressed:
			var inside := Rect2(Vector2.ZERO, action_menu.size).has_point(action_menu.get_global_transform().affine_inverse() * get_global_mouse_position())
			if not inside or event.button_index == MOUSE_BUTTON_RIGHT:
				_close_action_menu()
				get_viewport().set_input_as_handled()
				return
	if inventory_visible and active_tab == 4 and is_instance_valid(skill_scroll) and skill_scroll.is_visible_in_tree() and event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			var skill_mouse := skill_scroll.get_global_transform().affine_inverse() * get_global_mouse_position()
			if Rect2(Vector2.ZERO, skill_scroll.size).has_point(skill_mouse):
				skill_scroll.scroll_vertical += -85 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 85
				get_viewport().set_input_as_handled()
				return
	if inventory_visible and active_tab == 3 and is_instance_valid(craft_scroll) and craft_scroll.is_visible_in_tree() and event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			var local_mouse := craft_scroll.get_global_transform().affine_inverse() * get_global_mouse_position()
			if Rect2(Vector2.ZERO, craft_scroll.size).has_point(local_mouse):
				var direction := -1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1
				craft_scroll.scroll_vertical += direction * (94 if craft_station == "manual" else 78)
				get_viewport().set_input_as_handled()
				return
	if inventory_visible and active_tab == 0 and event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if _mouse_inside_backpack():
				var direction := -1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1
				backpack_scroll.scroll_vertical += direction * backpack_row_step
				_hide_tooltip()
				get_viewport().set_input_as_handled()
				return
	if not inventory_visible and event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_select_hotbar(posmod(selected_slot + (-1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1), 10))
			get_viewport().set_input_as_handled()
			return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed and dragging:
		if inventory_visible and active_tab == 0 and not manager.save_blocked and main_panel.is_visible_in_tree() and drag_source >= 0 and drag_source < inventory.size():
			var target := _slot_at_mouse()
			if trash_open and is_instance_valid(trash_box) and trash_box.is_visible_in_tree() and Rect2(Vector2.ZERO, trash_box.size).has_point(trash_box.get_global_transform().affine_inverse() * get_global_mouse_position()):
				inventory[drag_source] = {}
				status_label.text = "Item descartado."
				_ui_sound("ui_confirm")
			elif target >= 0 and target != drag_source and target != _fishing_locked_slot():
				var before: Array = inventory.duplicate(true)
				manager._move_or_stack(drag_source, target)
				if before != inventory: _ui_sound("ui_move")
			elif target < 0 and _outside_inventory_at_mouse():
				_drop_inventory_stack(drag_source)
			_refresh_all()
			manager._save_inventory()
		_cancel_drag()
		get_viewport().set_input_as_handled()

func _unhandled_key_input(event: InputEvent) -> void:
	if get_tree().get_first_node_in_group("building_placement_active") != null or get_tree().get_first_node_in_group("map_transition_active") != null: return
	if is_instance_valid(fishing_catalog): return
	if is_storage_open() or is_processor_open() or is_building_panel_open() or is_animal_panel_open() or is_shipping_panel_open(): return
	if get_tree().paused or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.is_action_pressed("inventory"):
		_set_inventory_visible(not inventory_visible)
		get_viewport().set_input_as_handled()
		return
	if not inventory_visible and event.keycode >= KEY_0 and event.keycode <= KEY_9:
		_select_hotbar(9 if event.keycode == KEY_0 else int(event.keycode - KEY_1))
		get_viewport().set_input_as_handled()
		return
	match event.keycode:
		KEY_O:
			if manager.save_blocked or not inventory_visible or dragging or active_tab != 0: return
			manager._organize_inventory()
			status_label.text = manager.message
			_refresh_all()
		KEY_T:
			if not inventory_visible or dragging: return
			tooltip_full = not tooltip_full
			_hide_tooltip()
			status_label.text = "Dicas completas" if tooltip_full else "Dicas compactas"
		KEY_ESCAPE:
			if not inventory_visible: return
			if dragging:
				_cancel_drag()
			elif trash_open:
				_toggle_trash(false)
			else:
				_set_inventory_visible(false)
		_:
			return
	get_viewport().set_input_as_handled()

func _cancel_drag() -> void:
	storage_drag_index = -1
	storage_drag_stack.clear()
	storage_drag_quantity = 0
	dragging = false
	drag_source = -1
	if is_instance_valid(drag_preview): drag_preview.visible = false
	_hide_tooltip()

func _set_inventory_visible(state: bool, play_sound: bool = true) -> void:
	if not state: _close_fishing_catalog()
	if state != inventory_visible and play_sound and not is_storage_open():
		_ui_sound("ui_open" if state else "ui_close")
	_close_action_menu()
	_cancel_drag()
	inventory_visible = state
	if not state and is_processor_open(): _close_processor()
	if not state and is_building_panel_open(): _close_building_panel()
	if not state and is_animal_panel_open(): _close_animal_panel()
	if not state and is_shipping_panel_open(): _close_shipping_panel()
	if not state and is_storage_open(): _close_storage()
	if not state and craft_station != "manual": _close_crafting_station()
	main_panel.visible = state
	if state:
		_switch_tab(0)
		if is_instance_valid(backpack_scroll): backpack_scroll.scroll_vertical = 0
	_update_shortcut_hud()
	if not state: _toggle_trash(false)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_close_storage_menu()
		_close_action_menu()
		_cancel_drag()

func _mouse_inside_backpack() -> bool:
	if not is_instance_valid(backpack_scroll) or not backpack_scroll.is_visible_in_tree(): return false
	var local_mouse := backpack_scroll.get_global_transform().affine_inverse() * get_global_mouse_position()
	return Rect2(Vector2.ZERO, backpack_scroll.size).has_point(local_mouse)

func _scroll_style(fill: Color, edge: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(2)
	style.set_corner_radius_all(5)
	return style

func _slot_at_mouse() -> int:
	if not inventory_visible or not main_panel.is_visible_in_tree(): return -1
	var mouse := get_global_mouse_position()
	for i in range(slot_panels.size()):
		if i < BACKPACK_COUNT and not _mouse_inside_backpack(): continue
		if slot_panels[i].is_visible_in_tree() and Rect2(Vector2.ZERO, slot_panels[i].size).has_point(slot_panels[i].get_global_transform().affine_inverse() * mouse):
			return i
	return -1

func _update_drag_preview(index: int) -> void:
	_show_drag_stack(inventory[index])

func _show_drag_stack(item: Dictionary) -> void:
	for child in drag_preview.get_children():
		drag_preview.remove_child(child)
		child.queue_free()
	var data: Dictionary = item_db.get(item.get("id", ""), {})
	var icon := TextureRect.new()
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = _item_texture(str(item.get("id", "")), data)
	icon.position = Vector2(4, 0)
	icon.size = Vector2(40, 40)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drag_preview.add_child(icon)
	ItemShadow.sync(icon)
	var amount := Label.new()
	amount.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	amount.text = str(int(item.get("quantity", 1))) if int(item.get("quantity", 1)) > 1 else ""
	amount.position = Vector2(0, 29)
	amount.size = Vector2(48, 19)
	amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	amount.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_style_label(amount, 14)
	amount.add_theme_color_override("font_color", Color.WHITE)
	amount.add_theme_color_override("font_outline_color", Color("#362217"))
	amount.add_theme_constant_override("outline_size", 4)
	drag_preview.add_child(amount)
	_position_drag_preview()
	drag_preview.visible = true

func _drop_pointer_inside(control: Control) -> bool:
	return is_instance_valid(control) and control.is_visible_in_tree() and Rect2(Vector2.ZERO, control.size).has_point(control.get_local_mouse_position())

func _outside_inventory_at_mouse() -> bool:
	if not get_viewport_rect().has_point(get_global_mouse_position()): return false
	if _drop_pointer_inside(main_panel) or _drop_pointer_inside(hotbar_panel): return false
	# The tabs and close button protrude beyond the panel itself.
	for child in main_panel.get_children():
		if child is Control and _drop_pointer_inside(child as Control): return false
	# Don't treat a release over another interactive HUD control as a world drop.
	var hovered := get_viewport().gui_get_hovered_control()
	return not (hovered is BaseButton or hovered is LineEdit or hovered is TextEdit or hovered is ScrollBar)

func _manual_drop_player() -> Node2D:
	return get_tree().get_first_node_in_group("mining_player") as Node2D

func _manual_drop_parent(player: Node2D) -> Node2D:
	if not is_instance_valid(player): return null
	return player.get_parent() as Node2D

func _manual_drop_storage_valid() -> bool:
	if not manual_drop_ready or not manual_drop_error.is_empty() or manager.save_blocked: return false
	if str(Saves.current.get("id", "")) != manager.world_id: return false
	if manager.world_id.is_empty(): return true # F6: session only.
	return manual_drop_map.begins_with("res://") and Saves.current.get(DROP_SAVE_KEY, {}) is Dictionary

func _commit_manual_drops() -> void:
	if manager.world_id.is_empty(): return
	var maps: Dictionary = Saves.current.get(DROP_SAVE_KEY, {}).duplicate(true)
	maps[manual_drop_map] = manual_drop_records.duplicate(true)
	Saves.current[DROP_SAVE_KEY] = maps

func _restore_manual_drops() -> void:
	var player := _manual_drop_player()
	var world := _manual_drop_parent(player)
	if world == null: return
	manual_drop_map = world.scene_file_path
	if not manager.world_id.is_empty():
		var maps: Variant = Saves.current.get(DROP_SAVE_KEY, {})
		if not maps is Dictionary or not manual_drop_map.begins_with("res://"):
			manual_drop_error = "Dados dos itens no chão inválidos."
			return
		var raw: Variant = maps.get(manual_drop_map, {})
		if not raw is Dictionary or raw.size() > MAX_MANUAL_DROPS:
			manual_drop_error = "Dados dos itens no chão inválidos."
			return
		for key in raw:
			var rec: Variant = raw[key]
			if not key is String or not rec is Dictionary or not rec.get("stack") is Dictionary or not manager._validate_save([rec["stack"]]) or rec["stack"].is_empty():
				manual_drop_error = "Pilha no chão inválida."
				return
			for coord in ["x", "y"]:
				var value: Variant = rec.get(coord)
				if not (value is float or value is int) or not is_finite(float(value)):
					manual_drop_error = "Posição de item no chão inválida."
					return
		manual_drop_records = raw.duplicate(true)
	manual_drop_ready = true
	for key in manual_drop_records:
		_spawn_manual_drop(str(key), manual_drop_records[key], world, player, true)

func _spawn_manual_drop(key: String, record: Dictionary, world: Node2D, player: Node2D, restored: bool) -> bool:
	var stack: Dictionary = record["stack"]
	var id := str(stack.get("id", ""))
	var drop := MANUAL_DROP_SCENE.instantiate() as Node2D
	if drop == null: return false
	world.add_child(drop)
	var landing := Vector2(float(record["x"]), float(record["y"]))
	drop.global_position = landing if restored else player.to_global(Vector2(0, 24.76))
	drop.call("setup_manual", key, stack, item_db[id], self, player, restored, landing)
	return true

# Search nearby reachable points, preferring those away from existing piles.
# Keep the landing within the pickup radius so it cannot arm itself by being thrown.
func _manual_drop_landing(player: Node2D) -> Variant:
	var origin := player.to_global(Vector2(0, 24.76))
	var body := player as CharacterBody2D
	if body == null: return null
	var space := player.get_world_2d().direct_space_state
	var excluded: Array[RID] = [body.get_rid()]
	var shape := CircleShape2D.new()
	shape.radius = 5.0
	var probe := PhysicsShapeQueryParameters2D.new()
	probe.shape = shape
	probe.exclude = excluded
	probe.collision_mask = body.collision_mask
	var base_angle := randf() * TAU
	var best: Variant = null
	var best_score := -1.0
	for radius in [28.0, 40.0, 18.0]:
		for i in range(12):
			var angle := base_angle + float(i) * TAU / 12.0
			var candidate := origin + Vector2.RIGHT.rotated(angle) * float(radius)
			var ray := PhysicsRayQueryParameters2D.create(origin, candidate, body.collision_mask, excluded)
			if not space.intersect_ray(ray).is_empty(): continue
			probe.transform = Transform2D(0.0, candidate)
			if not space.intersect_shape(probe, 1).is_empty(): continue
			var clearance := 24.0
			for existing in manual_drop_records.values():
				var other := Vector2(float(existing["x"]), float(existing["y"]))
				clearance = minf(clearance, candidate.distance_to(other))
			# Slight preference for lateral throws and longer distances when equally free.
			var score := clearance + absf(cos(angle)) * 0.7 + float(radius) * 0.015 + randf() * 0.4
			if score > best_score:
				best_score = score
				best = candidate
			# Stop scanning once a well-separated landing is found on this ring.
		if best_score >= 24.0: break
	return best

func _register_manual_drop(stack: Dictionary) -> bool:
	# A vila ainda não possui armazenamento de drops separado. Não gravar coordenadas remotas no mapa da fazenda.
	if get_tree().get_first_node_in_group("village_active") != null: return false
	if not _manual_drop_storage_valid() or manual_drop_records.size() >= MAX_MANUAL_DROPS: return false
	if stack.is_empty() or not manager._validate_save([stack]): return false
	var player := _manual_drop_player()
	var world := _manual_drop_parent(player)
	if world == null or world.scene_file_path != manual_drop_map: return false
	var landing: Variant = _manual_drop_landing(player)
	if not landing is Vector2: return false
	var point: Vector2 = landing
	var key := str(Time.get_ticks_usec())
	while manual_drop_records.has(key): key += "_"
	var record := {"stack": stack.duplicate(true), "x": point.x, "y": point.y}
	if not _spawn_manual_drop(key, record, world, player, false): return false
	manual_drop_records[key] = record
	_commit_manual_drops()
	return true

func _drop_inventory_stack(index: int, quantity: int = -1) -> bool:
	if index == _fishing_locked_slot(): return false
	if index < 0 or index >= inventory.size(): return false
	var stack: Dictionary = inventory[index].duplicate(true)
	if stack.is_empty(): return false
	var total := int(stack["quantity"])
	var count := total if quantity == -1 else quantity
	if count <= 0 or count > total: return false
	stack["quantity"] = count
	if not _register_manual_drop(stack):
		status_label.text = "Não foi possível soltar o item."
		_ui_sound("ui_invalid")
		return false
	if count == total: inventory[index] = {}
	else: inventory[index]["quantity"] = total - count
	manager._save_inventory()
	status_label.text = "Item solto no chão."
	_ui_sound("ui_move")
	return true

# Read-only capacity check before starting a manual drop's magnet animation.
func can_attract_manual_drop(key: String, amount: int) -> bool:
	if not _manual_drop_storage_valid() or dragging or inventory_visible or not manual_drop_records.has(key): return false
	if inventory.size() != SLOT_COUNT: return false
	var record: Dictionary = manual_drop_records[key]
	var stack: Dictionary = record["stack"]
	if int(stack.get("quantity", 0)) != amount or amount <= 0: return false
	var id := str(stack.get("id", ""))
	if not item_db.has(id): return false
	var stack_limit: int = manager._max_stack(id)
	for slot in inventory:
		if slot.is_empty(): return true
		if Manager.stacks_compatible(slot, stack) and int(slot.get("quantity", 0)) < stack_limit: return true
	return false

func collect_manual_drop(key: String, amount: int) -> int:
	if not _manual_drop_storage_valid() or dragging or inventory_visible or not manual_drop_records.has(key): return amount
	var record: Dictionary = manual_drop_records[key]
	var stack: Dictionary = record["stack"]
	if int(stack.get("quantity", 0)) != amount: return amount
	var remaining: int = manager.add_ground_stack(stack)
	if remaining >= amount: return amount
	if remaining <= 0:
		manual_drop_records.erase(key)
	else:
		stack["quantity"] = remaining
		record["stack"] = stack
		manual_drop_records[key] = record
	_commit_manual_drops()
	var id := str(stack.get("id", ""))
	var data: Dictionary = item_db.get(id, {})
	if is_instance_valid(pickup_feed):
		pickup_feed.notify_item(id, str(data.get("name", id)), _item_texture(id, data), amount - remaining)
	_refresh_all()
	return remaining

func _show_slot_tooltip(index: int) -> void:
	if is_storage_open() or is_processor_open() or is_building_panel_open() or is_animal_panel_open() or is_shipping_panel_open(): return
	if index < BACKPACK_COUNT and not _mouse_inside_backpack(): return
	if is_instance_valid(action_menu) and action_menu.visible: return
	if not inventory_visible or active_tab != 0 or dragging or index >= inventory.size() or inventory[index].is_empty(): return
	_show_item_detail(index)
	var item: Dictionary = inventory[index]
	var data: Dictionary = item_db.get(item.get("id", ""), {})
	if not tooltip_full:
		ref_tip_label.text = "%s - %s\nVenda: %d G/un." % [data.get("name", "Item"), data.get("description", ""), Economy.sell_price(item)]
		ref_tip_label.size = Vector2(350, 42)
		ref_tip.size = Vector2(366, maxf(50.0, ref_tip_label.get_minimum_size().y + 14.0))
		ref_tip_label.size.y = ref_tip.size.y - 14.0
		ref_tip.scale = Vector2.ONE * minf(main_panel.scale.x, get_viewport_rect().size.x / 380.0)
		ref_tip.show()
		_process(0.0)
		return
	_show_full_item_tooltip(item, data)
	_process(0.0)

func _show_full_item_tooltip(item: Dictionary, data: Dictionary, crafting: bool = false, quantity_text: String = "") -> void:
	if is_instance_valid(ref_tip): ref_tip.hide()
	tooltip_label.text = str(data.get("name", "Item desconhecido"))
	tooltip_icon.texture = _item_texture(str(item.get("id", "")), data)
	ItemShadow.sync(tooltip_icon)
	tooltip_category.text = str(data.get("category", ""))
	if ProductQuality.supports(str(item.get("id", ""))):
		tooltip_category.text += " • " + ProductQuality.grade(item)
	if _fishing_stack_equipped(item):
		tooltip_category.text += " • Equipado na pesca"
	if data.has("tier"):
		tooltip_category.text += "  •  Tier %s" % data["tier"]
	var rarity := str(data.get("rarity", "Comum"))
	tooltip_rarity_value.text = rarity
	_set_tooltip_decoration(rarity)
	tooltip_rarity_value.add_theme_color_override("font_color", tooltip_accent.darkened(0.50))
	tooltip_description.text = str(data.get("description", ""))
	var desc_height := maxf(60.0, tooltip_description.get_minimum_size().y + 14.0)
	tooltip_description_panel.size.y = desc_height
	tooltip_description.size.y = desc_height - 14.0
	for old_row in tooltip_row_nodes:
		tooltip_rows.remove_child(old_row)
		old_row.queue_free()
	tooltip_row_nodes.clear()
	var rows: Array = []
	if data.has("damage_min"):
		rows.append(["Dano", "%s–%s" % [data.get("damage_min"), data.get("damage_max")], "damage"])
		rows.append(["Velocidade", str(data.get("attack_speed", 0)), "speed"])
	if data.has("efficiency"):
		rows.append(["Eficiência", str(data.get("efficiency")), "efficiency"])
		rows.append(["Energia/uso", str(data.get("energy_cost", 0)), "energy"])
	if manager.water_capacity(str(item.get("id", ""))) > 0:
		rows.append(["Água", "%d / %d" % [manager.water_amount(item), manager.water_capacity(str(item.get("id", "")))], "water"])
	if data.has("required_level"): rows.append(["Nível necessário", str(data.get("required_level")), "level"])
	if data.has("growth_days"):
		rows.append(["Estação", str(data.get("season", "")), "sun"])
		rows.append(["Crescimento", "%s dias" % data.get("growth_days"), "plant"])
		if int(data.get("regrow_days", 0)) > 0: rows.append(["Rebrota", "%s dias" % data.get("regrow_days"), "regrow"])
	if data.get("consumable", false):
		for entry in [["Vida", "health_restore", "health"], ["Mana", "mana_restore", "mana"], ["Energia", "energy_restore", "energy"]]:
			if int(data.get(entry[1], 0)) > 0: rows.append([entry[0], "+%s" % data.get(entry[1]), entry[2]])
	rows.append(["Venda (un.)", "%d G" % Economy.sell_price(item), "coin"])
	rows.append(["Peso", str(data.get("weight", 0)), "weight"])
	rows.append(["Quantidade", quantity_text if crafting else "%d / %d" % [int(item.get("quantity", 1)), int(data.get("max_stack", 1))], "quantity"])
	for i in range(rows.size()):
		_tip_row(str(rows[i][0]), str(rows[i][1]), str(rows[i][2]), i)
	tooltip_footer.position.y = 41 + desc_height + 7
	tooltip_rows.position = Vector2(0, tooltip_footer.position.y + 15)
	tooltip_body.visible = tooltip_full or crafting
	tooltip.size = Vector2(TIP_WIDTH, 111 + tooltip_rows.position.y + rows.size() * 35 + 20 if tooltip_body.visible else 116)
	var viewport_size := get_viewport_rect().size
	var factor := minf(tooltip_scale, minf((viewport_size.x - 8.0) / tooltip.size.x, (viewport_size.y - 8.0) / tooltip.size.y))
	tooltip.scale = Vector2.ONE * maxf(0.1, factor)
	tooltip.visible = true

# Crafting uses the same detailed item card, without selecting inventory slots.
func _update_craft_tooltip() -> void:
	if not is_instance_valid(tooltip): return
	var hovered: Control = null
	if inventory_visible and (active_tab == 3 or is_processor_open()) and not dragging and not get_tree().paused:
		hovered = get_viewport().gui_get_hovered_control()
	while is_instance_valid(hovered) and not hovered.has_meta("craft_tip_id"):
		hovered = hovered.get_parent() as Control
	if not is_instance_valid(hovered) or not hovered.is_visible_in_tree():
		if not craft_tooltip_key.is_empty(): _hide_tooltip()
		return
	var id := str(hovered.get_meta("craft_tip_id", ""))
	var data: Dictionary = item_db.get(id, {})
	if data.is_empty():
		if not craft_tooltip_key.is_empty(): _hide_tooltip()
		return
	var quantity_text := str(hovered.get_meta("craft_tip_quantity", "1"))
	var grade := str(hovered.get_meta("craft_tip_quality", "Normal"))
	var key := id + "|" + quantity_text + "|" + grade
	if key == craft_tooltip_key and tooltip.visible: return
	craft_tooltip_key = key
	_show_full_item_tooltip(ProductQuality.stack(id, 1, grade), data, true, quantity_text)

func _hide_tooltip() -> void:
	craft_tooltip_key = ""
	storage_tip_key = ""
	if is_instance_valid(tooltip): tooltip.visible = false
	if is_instance_valid(ref_tip): ref_tip.hide()

func _toggle_trash(force_state: Variant = null) -> void:
	if not is_instance_valid(trash_box):
		trash_open = false
		return
	trash_open = not trash_open if force_state == null else bool(force_state)
	trash_box.visible = trash_open

func _refresh_all() -> void:
	_close_action_menu()
	_hide_tooltip()
	while inventory.size() < SLOT_COUNT: inventory.append({})
	for i in range(SLOT_COUNT):
		var item: Dictionary = inventory[i]
		var has_item := not item.is_empty()
		_update_fishing_equipped_marker(slot_panels[i], item)
		icon_rects[i].visible = has_item
		icon_shadows[i].visible = has_item
		name_labels[i].visible = false
		quantity_labels[i].visible = has_item
		var capacity: int = manager.water_capacity(str(item.get("id", "")))
		water_tracks[i].visible = has_item and capacity > 0
		if capacity > 0:
			water_fills[i].size.x = (water_tracks[i].size.x - 2.0) * float(manager.water_amount(item)) / float(capacity)
		if has_item:
			var data: Dictionary = item_db.get(item.get("id", ""), {})
			icon_rects[i].texture = _item_texture(str(item.get("id", "")), data)
			icon_shadows[i].texture = icon_rects[i].texture
			name_labels[i].text = str(data.get("name", item.get("id", "")))
			quantity_labels[i].text = str(int(item.get("quantity", 1))) if int(item.get("quantity", 1)) > 1 else ""
	_update_hotbar_selection()
	if is_instance_valid(ref_count):
		var occupied := 0
		for i in range(BACKPACK_COUNT):
			if not inventory[i].is_empty(): occupied += 1
		ref_count.text = "%d / %d" % [occupied, BACKPACK_COUNT]
	if selected_backpack >= 0: _show_item_detail(selected_backpack)
	if is_instance_valid(equip_grid): _refresh_equipment()
	if is_instance_valid(ref_craft) and active_tab == 3: _refresh_crafting()

func add_item(item_id: String, amount: int) -> int:
	if dragging: return maxi(0, amount)
	var remaining: int = manager.add_item(item_id, amount)
	var received: int = maxi(0, amount - remaining)
	if received > 0 and is_instance_valid(pickup_feed):
		var data: Dictionary = item_db.get(item_id, {})
		pickup_feed.notify_item(item_id, str(data.get("name", item_id)), _item_texture(item_id, data), received)
	_refresh_all()
	if remaining > 0: status_label.text = "Espaço insuficiente ou item inválido: %s" % remaining
	return remaining

# Produtos animais mantêm a qualidade em pilhas independentes.
func add_animal_product(stack: Dictionary) -> int:
	if dragging: return int(stack.get("quantity", 1))
	var remaining: int = manager.add_ground_stack(stack)
	if remaining == 0:
		var id := str(stack["id"])
		var data: Dictionary = item_db.get(id, {})
		if is_instance_valid(pickup_feed):
			pickup_feed.notify_item(id, str(data.get("name", id)), _item_texture(id, data), int(stack["quantity"]))
		_refresh_all()
	return remaining

func _style_label(label: Label, size: int) -> void:
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", C_TEXT)
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)

func _panel_style(bg: Color, border: Color, width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(0)
	style.anti_aliasing = false
	style.shadow_color = Color(0, 0, 0, 0.3)
	style.shadow_size = 0
	return style

func _highlight_slot(index: int) -> void:
	if index < BACKPACK_COUNT:
		slot_panels[index].add_theme_stylebox_override("panel", _ref_style("slot_hover"))
		return
	slot_panels[index].add_theme_stylebox_override("panel", _art_style("hotbar_slot_selected_v2" if index == BACKPACK_COUNT + selected_slot else "hotbar_slot_hover_v2"))

func _unhighlight_slot(index: int) -> void:
	if index < BACKPACK_COUNT:
		slot_panels[index].add_theme_stylebox_override("panel", _ref_style("slot"))
		return
	slot_panels[index].add_theme_stylebox_override("panel", _art_style("hotbar_slot_selected_v2" if index == BACKPACK_COUNT + selected_slot else "hotbar_slot_v2"))

var icon_cache: Dictionary = {}
func _item_texture(id: String, data: Dictionary) -> Texture2D:
	if icon_cache.has(id): return icon_cache[id]
	var path := str(data.get("icon", "res://assets/items/icons/%s.png" % id))
	if not ResourceLoader.exists(path):
		path = "res://assets/items/icons/%s.png" % id
	var tex: Texture2D
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	else:
		var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		img.fill(Color(data.get("color", "#aaaaaa")))
		tex = ImageTexture.create_from_image(img)
	icon_cache[id] = tex
	return tex

func _art_style(name: String, margin: int = 0) -> StyleBoxTexture:
	var cache_key := name + ":" + str(margin)
	if art_cache.has(cache_key): return art_cache[cache_key] as StyleBoxTexture
	var style := StyleBoxTexture.new()
	style.texture = load(ART + name + ".png") as Texture2D
	if margin > 0:
		for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			style.set_texture_margin(side, margin)
			style.set_content_margin(side, 0)
	art_cache[cache_key] = style
	return style

func _fishing_locked_slot() -> int:
	var player := _manual_drop_player()
	var fishing := player.get_node_or_null("FishingController") if is_instance_valid(player) else null
	return int(fishing.call("locked_hotbar_slot")) if is_instance_valid(fishing) else -1

func _select_hotbar(index: int) -> void:
	if _fishing_locked_slot() >= 0: return
	if clampi(index, 0, 9) != selected_slot:
		_ui_sound("ui_slot")
	selected_slot = clampi(index, 0, 9)
	if not manager.world_id.is_empty() and str(Saves.current.get("id", "")) == manager.world_id:
		Saves.current["hotbar_selected"] = selected_slot
	_update_hotbar_selection()

func _update_hotbar_selection() -> void:
	for i in range(BACKPACK_COUNT, SLOT_COUNT):
		_unhighlight_slot(i)
	var item := get_selected_item()
	selected_label.text = str(item_db.get(item.get("id", ""), {}).get("name", ""))
	var capacity: int = manager.water_capacity(str(item.get("id", "")))
	if capacity > 0:
		selected_label.text += "  %d/%d" % [manager.water_amount(item), capacity]
	selected_label.visible = not item.is_empty()

func hotbar_inventory_index() -> int:
	return BACKPACK_COUNT + selected_slot

func get_selected_item() -> Dictionary:
	if inventory.size() != SLOT_COUNT: return {}
	return inventory[BACKPACK_COUNT + selected_slot].duplicate(true)

func selected_water() -> int:
	return manager.water_amount(get_selected_item())

func selected_water_capacity() -> int:
	return manager.water_capacity(str(get_selected_item().get("id", "")))

func can_change_selected_water(index: int, item_id: String) -> bool:
	return not dragging and not inventory_visible and index == BACKPACK_COUNT + selected_slot and manager.can_change_water(index, item_id)

func set_selected_water(index: int, item_id: String, amount: int) -> bool:
	if not can_change_selected_water(index, item_id): return false
	if not manager.set_water(index, item_id, amount): return false
	_refresh_all()
	return true

func _quick_transfer(index: int) -> void:
	if index == _fishing_locked_slot() or inventory[index].is_empty(): return
	var before: Array = inventory.duplicate(true)
	var start := BACKPACK_COUNT if index < BACKPACK_COUNT else 0
	var end := SLOT_COUNT if index < BACKPACK_COUNT else BACKPACK_COUNT
	var id := str(inventory[index].get("id", ""))
	for i in range(start, end):
		if i == _fishing_locked_slot(): continue
		if inventory[index].is_empty(): break
		if Manager.stacks_compatible(inventory[i], inventory[index]) and int(inventory[i].get("quantity", 0)) < manager._max_stack(id):
			manager._move_or_stack(index, i)
	for i in range(start, end):
		if i == _fishing_locked_slot(): continue
		if inventory[index].is_empty(): break
		if inventory[i].is_empty():
			manager._move_or_stack(index, i)
			break
	if before != inventory: _ui_sound("ui_move")
	manager._save_inventory()
	_refresh_all()

func _menu_art(name: String, margin: int = 0) -> StyleBoxTexture:
	var cache_key := "menu:" + name + ":" + str(margin)
	if art_cache.has(cache_key): return art_cache[cache_key] as StyleBoxTexture
	var style := StyleBoxTexture.new()
	style.texture = load("res://assets/ui/character_menu/" + name + ".png") as Texture2D
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style.set_texture_margin(side, margin)
		style.set_content_margin(side, 0)
	art_cache[cache_key] = style
	return style

func _menu_label(parent: Control, value: String, pos: Vector2, dims: Vector2, font_size: int = 22) -> Label:
	var label := Label.new()
	label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	label.text = value
	label.position = pos
	label.size = dims
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("#fff0d6"))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label

func _menu_panel(parent: Control, pos: Vector2, dims: Vector2, art_name: String = "frame", margin: int = 18) -> Panel:
	var panel := Panel.new()
	panel.position = pos
	panel.size = dims
	panel.add_theme_stylebox_override("panel", _menu_art(art_name, margin))
	parent.add_child(panel)
	return panel

func _ref_style(asset: String, margin: int = 0) -> StyleBoxTexture:
	var key := "ref:" + asset + str(margin)
	if art_cache.has(key): return art_cache[key] as StyleBoxTexture
	var style := StyleBoxTexture.new()
	style.texture = load("res://assets/ui/inventory_reference/" + asset + ".png") as Texture2D
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style.set_texture_margin(side, margin)
		style.set_content_margin(side, 0)
	art_cache[key] = style
	return style

func _ref_label(parent: Control, value: String, pos: Vector2, dims: Vector2, fs: int, bold: bool = false) -> Label:
	var label := _menu_label(parent, value, pos, dims, fs)
	label.add_theme_color_override("font_color", Color("#532b16"))
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if bold: label.add_theme_font_override("font", game_bold_font)
	return label

func _ref_icon(parent: Control, asset: String, pos: Vector2, dims: Vector2) -> void:
	var tex := TextureRect.new()
	tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tex.texture = load("res://assets/ui/inventory_reference/" + asset + ".png") as Texture2D
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tex.set_meta("reference_footer", true)
	parent.add_child(tex)
	tex.position = pos
	tex.size = dims

func _build_character_menu() -> void:
	game_bold_font.font_weight = 700
	ref_title = _ref_label(main_panel, "INVENTÁRIO", Vector2(20, 18), Vector2(288, 48), 31, true)
	ref_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ref_title.clip_text = true
	var close := Button.new()
	close.position = Vector2(295, -8)
	close.size = Vector2(46, 46)
	close.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	close.focus_mode = Control.FOCUS_NONE
	close.z_index = 4
	for state in ["normal", "hover", "pressed"]: close.add_theme_stylebox_override(state, _ref_style("close"))
	close.pressed.connect(func(): _set_inventory_visible(false))
	main_panel.add_child(close)
	var names := ["Inventário", "Equipamentos", "Status", "Criação", "Habilidades", "Relacionamentos", "Missões"]
	for i in range(names.size()):
		var button := Button.new()
		button.position = Vector2(-86, 27 + i * 89)
		button.size = Vector2(89, 86)
		button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		button.focus_mode = Control.FOCUS_NONE
		button.tooltip_text = names[i]
		button.set_meta("tab_name", names[i])
		for state in ["normal", "hover", "pressed"]:
			button.add_theme_stylebox_override(state, _ref_style(("tab_normal_%d" if state == "normal" else "tab_active_%d") % i))
		button.pressed.connect(_switch_tab.bind(i))
		main_panel.add_child(button)
		tab_buttons.append(button)
	ref_tab_marker = TextureRect.new()
	ref_tab_marker.texture = load("res://assets/ui/inventory_reference/tab_marker.png") as Texture2D
	ref_tab_marker.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ref_tab_marker.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ref_tab_marker.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ref_tab_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ref_tab_marker.size = Vector2(37, 86) # Full-height connector; retains original aspect ratio.
	ref_tab_marker.z_index = 5
	main_panel.add_child(ref_tab_marker)
	character_page = Control.new()
	character_page.size = Vector2(MENU_WIDTH, MENU_HEIGHT)
	character_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_panel.add_child(character_page)
	_ref_icon(main_panel, "coin", Vector2(34, 589), Vector2(23, 27))
	stat_values["gold"] = _ref_label(main_panel, "0g", Vector2(61, 584), Vector2(145, 36), 24, true)
	(stat_values["gold"] as Label).set_meta("reference_footer", true)
	ref_count = _ref_label(character_page, "0 / 30", Vector2(221, 587), Vector2(78, 30), 17)
	ref_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ref_icon(main_panel, "heart", Vector2(34, 622), Vector2(24, 24))
	stat_values["hp"] = _ref_label(main_panel, "0/0", Vector2(62, 617), Vector2(98, 32), 18)
	(stat_values["hp"] as Label).set_meta("reference_footer", true)
	_ref_icon(main_panel, "energy", Vector2(177, 620), Vector2(23, 26))
	stat_values["energy"] = _ref_label(main_panel, "0/0", Vector2(205, 617), Vector2(96, 32), 18)
	(stat_values["energy"] as Label).set_meta("reference_footer", true)
	other_page = Control.new()
	other_page.position = Vector2(42, 98)
	other_page.size = Vector2(243, 480)
	other_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_panel.add_child(other_page)
	other_page.hide()
	# Actual previous equipment and status functionality retained on separate tabs.
	ref_equip = Control.new()
	ref_equip.size = Vector2(243, 480)
	ref_equip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	other_page.add_child(ref_equip)
	_build_equipment_page()
	ref_status = Control.new()
	ref_status.size = Vector2(243, 480)
	ref_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	other_page.add_child(ref_status)
	_build_reference_status()
	_build_crafting_page()
	_build_skills_page()
	_build_relationships_page()
	var pm := get_node_or_null("/root/PlayerManager")
	if pm != null: pm.stats_changed.connect(_refresh_character_summary)
	_refresh_character_summary()
	ref_tip = Panel.new()
	ref_tip.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ref_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ref_tip.z_index = 110
	ref_tip.add_theme_stylebox_override("panel", _ref_style("tooltip", 10))
	add_child(ref_tip)
	ref_tip_label = _ref_label(ref_tip, "", Vector2(8, 7), Vector2(350, 42), 19)
	ref_tip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ref_tip.hide()
	_switch_tab(0)

func _build_status_box() -> void:
	var panel := _menu_panel(character_page, Vector2(40, 440), Vector2(433, 185), "subpanel", 12)
	var rows := [["hp", "heart", "Vida"], ["mp", "mana", "Mana"], ["energy", "energy", "Energia"]]
	for i in range(rows.size()):
		var key: String = rows[i][0]
		var y: float = 12.0 + i * 40.0
		var icon := TextureRect.new()
		icon.position = Vector2(13, y)
		icon.size = Vector2(32, 32)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture = load("res://assets/ui/character_menu/icon_%s.png" % rows[i][1]) as Texture2D
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(icon)
		var track := _menu_panel(panel, Vector2(53, y), Vector2(364, 32), "stat_row", 0)
		track.tooltip_text = rows[i][2]
		# A plain Control clips the fill without inheriting texture minimum sizes.
		# The texture always keeps the full bar width; only the visible area changes.
		var fill_clip := Control.new()
		fill_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fill_clip.clip_contents = true
		track.add_child(fill_clip)
		fill_clip.position = Vector2(9, 8)
		fill_clip.size = Vector2(STAT_FILL_WIDTH, STAT_FILL_HEIGHT)
		var fill := TextureRect.new()
		fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fill.stretch_mode = TextureRect.STRETCH_SCALE
		fill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fill.texture = load("res://assets/ui/character_menu/fill_%s.png" % key) as Texture2D
		fill_clip.add_child(fill)
		fill.position = Vector2.ZERO
		fill.size = Vector2(STAT_FILL_WIDTH, STAT_FILL_HEIGHT)
		stat_bars[key] = fill_clip
		var val := _menu_label(track, "0/0", Vector2(9, 1), Vector2(STAT_FILL_WIDTH, 30), 20)
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		val.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		val.add_theme_color_override("font_outline_color", Color("#382019"))
		val.add_theme_constant_override("outline_size", 1)
		val.clip_text = true
		val.position = Vector2(9, 1)
		val.size = Vector2(STAT_FILL_WIDTH, 30)
		stat_values[key] = val
	var coin := TextureRect.new()
	coin.position = Vector2(13, 139)
	coin.size = Vector2(32, 32)
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin.texture = load("res://assets/ui/character_menu/icon_coin.png") as Texture2D
	coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(coin)
	var gold_panel := _menu_panel(panel, Vector2(53, 139), Vector2(231, 34), "stat_row", 0)
	var gold_val := _menu_label(gold_panel, "0 G", Vector2(8, 0), Vector2(215, 34), 22)
	gold_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	gold_val.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	gold_val.add_theme_color_override("font_color", Color("#ffdf91"))
	stat_values["gold"] = gold_val
	var badge := _menu_panel(panel, Vector2(292, 139), Vector2(125, 34), "title_badge", 8)
	var lv := _menu_label(badge, "Nv. 1", Vector2(4, 0), Vector2(117, 34), 21)
	lv.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lv.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stat_values["level"] = lv

func _refresh_character_summary() -> void:
	var pm := get_node_or_null("/root/PlayerManager")
	if pm == null: return
	var stats: Dictionary = pm.snapshot()
	for resource in ["hp", "mp", "energy"]:
		var value := "%d/%d" % [int(stats.get(resource, 0)), int(stats.get("max_" + resource, 100))]
		if stat_values.has(resource): (stat_values[resource] as Label).text = value
		if stat_values.has("page_" + resource): (stat_values["page_" + resource] as Label).text = value
	if stat_values.has("gold"): (stat_values["gold"] as Label).text = "%sg" % stats.get("gold", 0)
	if stat_values.has("page_gold"): (stat_values["page_gold"] as Label).text = "%s G" % stats.get("gold", 0)
	if stat_values.has("page_level"): (stat_values["page_level"] as Label).text = str(stats.get("level", 1))
	_refresh_reference_status(stats)

func _switch_tab(index: int) -> void:
	if is_storage_open(): return
	if craft_station != "manual" and index != 3: return
	_hide_tooltip()
	if index != active_tab and inventory_visible: _ui_sound("ui_slot")
	_close_action_menu()
	if is_instance_valid(drag_preview): _cancel_drag()
	active_tab = index
	# Crafting and skills use the frame itself, not a cover over the footer.
	for child in main_panel.get_children():
		if child is Control and child.has_meta("reference_footer"):
			(child as Control).visible = index not in [3, 4, 5]
	character_page.visible = index == 0
	other_page.visible = index != 0
	ref_title.text = craft_station_name.to_upper() if index == 3 and craft_station != "manual" else str(tab_buttons[index].get_meta("tab_name")).to_upper()
	var frame := main_panel.get_node_or_null("FrameBG") as TextureRect
	if frame != null:
		frame.texture = load(SKILL_ART + "frame.png" if index == 4 else "res://assets/ui/inventory_reference/panel.png") as Texture2D
	ref_title.add_theme_font_size_override("font_size", 20 if craft_station != "manual" else (23 if index in [1, 5] else 30))
	for i in range(tab_buttons.size()):
		tab_buttons[i].add_theme_stylebox_override("normal", _ref_style(("tab_active_%d" if i == index else "tab_normal_%d") % i))
	# Join the tab edge and cover the wooden frame seam.
	var selected_button := tab_buttons[index]
	ref_tab_marker.position = selected_button.position + Vector2(selected_button.size.x - 8.0, 0.0)
	for child in other_page.get_children():
		if child == ref_equip or child == ref_status or child == ref_craft or child == ref_skills or child == ref_relationships: continue
		other_page.remove_child(child)
		child.queue_free()
	ref_equip.visible = index == 1
	if index == 1 and is_instance_valid(equip_grid):
		_refresh_equipment()
		_refresh_equipment_portrait()
	ref_status.visible = index == 2
	if index == 2:
		_refresh_equipment_portrait()
		status_portrait.texture = equip_portrait.texture
		_refresh_character_summary()
	ref_craft.visible = index == 3
	if index == 3: _refresh_crafting()
	ref_skills.visible = index == 4
	if index == 4: _refresh_fishing_skills()
	if index == 4 and is_instance_valid(profession_panel) and profession_panel.visible: _refresh_professions()
	ref_relationships.visible = index == 5
	if index == 5: _refresh_relationships()
	if index <= 5: return
	var msg := _ref_label(other_page, "Sistema em desenvolvimento", Vector2(12, 100), Vector2(219, 100), 21)
	msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _show_item_detail(index: int) -> void:
	if not is_instance_valid(detail_name) or index >= inventory.size(): return
	selected_backpack = index
	var item: Dictionary = inventory[index]
	if item.is_empty():
		detail_name.text = "Selecione um item"
		detail_text.text = ""
		detail_category.text = ""
		detail_category.add_theme_color_override("font_color", Color("#fff0d6"))
		detail_icon.texture = null
		ItemShadow.sync(detail_icon)
		return
	var data: Dictionary = item_db.get(item.get("id", ""), {})
	detail_name.text = str(data.get("name", item.get("id", "")))
	detail_category.text = "%s • %s" % [data.get("category", ""), data.get("rarity", "Comum")]
	if ProductQuality.supports(str(item.get("id", ""))):
		detail_category.text += " • " + ProductQuality.grade(item)
	detail_text.text = str(data.get("description", ""))
	var detail_rarity := str(data.get("rarity", "Comum")).to_lower()
	var rarity_colors := {"incomum": Color("#a3d784"), "raro": Color("#78c4ff"), "épico": Color("#ca9aff"), "lendário": Color("#ffd46c"), "mítico": Color("#ff8882")}
	detail_category.add_theme_color_override("font_color", rarity_colors.get(detail_rarity, Color("#fff0d6")))
	detail_text.tooltip_text = detail_text.text
	detail_icon.texture = _item_texture(str(item.get("id", "")), data)
	ItemShadow.sync(detail_icon)


# V5.6 - menu de contexto. Ações operam sobre o slot original, não sobre cópias.
func _build_action_menu() -> void:
	action_menu = Panel.new()
	action_menu.name = "ItemActions"
	action_menu.size = Vector2(158, 130)
	action_menu.z_index = 120
	action_menu.mouse_filter = Control.MOUSE_FILTER_STOP
	action_menu.add_theme_stylebox_override("panel", _menu_art("action_frame", 9))
	add_child(action_menu)
	action_title = _menu_label(action_menu, "", Vector2(12, 9), Vector2(134, 23), 14)
	action_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	action_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	action_title.add_theme_color_override("font_color", Color("#edc894"))
	var divider := ColorRect.new()
	divider.position = Vector2(12, 34)
	divider.size = Vector2(134, 1)
	divider.color = Color("#8c6039")
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	action_menu.add_child(divider)
	action_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	action_buttons = VBoxContainer.new()
	action_buttons.position = Vector2(11, 39)
	action_buttons.size = Vector2(136, 0)
	action_buttons.add_theme_constant_override("separation", 2)
	action_menu.add_child(action_buttons)
	action_hint = _menu_label(action_menu, "", Vector2(12, 0), Vector2(134, 40), 12)
	action_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	action_hint.add_theme_color_override("font_color", Color("#eac48a"))
	action_menu.hide()

func _close_action_menu() -> void:
	if is_instance_valid(action_menu): action_menu.hide()
	action_index = -1
	action_snapshot = {}
	action_world = ""

func _action_valid() -> bool:
	return action_index != _fishing_locked_slot() and inventory_visible and active_tab == 0 and not get_tree().paused and not manager.save_blocked and not dragging and action_index >= 0 and action_index < inventory.size() and action_world == str(Saves.current.get("id", "")) and action_world == manager.world_id and inventory[action_index] == action_snapshot and not action_snapshot.is_empty()

func _open_action_menu(index: int) -> void:
	if not is_instance_valid(action_menu) or index < 0 or index >= inventory.size(): return
	_close_action_menu()
	_hide_tooltip()
	action_index = index
	action_snapshot = inventory[index].duplicate(true)
	action_world = str(Saves.current.get("id", ""))
	if not _action_valid():
		_close_action_menu()
		return
	_show_item_detail(index)
	var data: Dictionary = item_db.get(str(action_snapshot.get("id", "")), {})
	action_title.text = str(data.get("name", "Item"))
	_render_action_buttons(false)
	action_menu.scale = Vector2.ONE * minf(1.0, minf(get_viewport_rect().size.x / 168.0, get_viewport_rect().size.y / (action_menu.size.y + 12.0)))
	var bounds := get_viewport_rect()
	var dimensions := action_menu.size * action_menu.scale
	action_menu.global_position = (get_global_mouse_position() + Vector2(8, 8)).clamp(bounds.position, (bounds.end - dimensions).max(bounds.position))
	action_menu.show()
	_ui_sound("ui_pick")

func _action_button(caption: String, callback: Callable, disabled: bool = false, danger: bool = false, icon_name: String = "cancel") -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(136, 24)
	button.focus_mode = Control.FOCUS_NONE
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	button.add_theme_font_size_override("font_size", 13)
	button.add_theme_color_override("font_color", Color("#efaa98") if danger else Color("#f5e4cd"))
	button.add_theme_color_override("font_hover_color", Color("#fff4df"))
	button.add_theme_color_override("font_disabled_color", Color("#96816d"))
	button.add_theme_constant_override("h_separation", 7)
	var normal := StyleBoxEmpty.new()
	normal.content_margin_left = 6
	normal.content_margin_right = 5
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("disabled", normal)
	var hover := _menu_art("action_hover", 4)
	hover.content_margin_left = 6
	hover.content_margin_right = 5
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.icon = load("res://assets/ui/character_menu/action_" + icon_name + ".png") as Texture2D
	button.add_theme_constant_override("icon_max_width", 16)
	button.disabled = disabled
	button.pressed.connect(func():
		if caption == "Cancelar": _ui_sound("ui_cancel")
		callback.call()
	)
	action_buttons.add_child(button)

func _render_action_buttons(confirm_discard: bool) -> void:
	for child in action_buttons.get_children():
		action_buttons.remove_child(child)
		child.queue_free()
	var count := int(action_snapshot.get("quantity", 1))
	var data: Dictionary = item_db.get(str(action_snapshot.get("id", "")), {})
	var rows := 0
	if confirm_discard:
		_action_button("Apagar %d" % count, _discard_context_item, false, true, "discard")
		_action_button("Cancelar", _close_action_menu)
		rows = 2
		action_hint.text = "Esta ação é permanente."
	else:
		var has_space := false
		for stack in inventory:
			if stack.is_empty():
				has_space = true
				break
		if str(action_snapshot.get("id", "")) == FishingCollection.BOOK_ID:
			_action_button("Abrir catálogo", _open_catalog_context, false, false, "use")
			rows += 1
		var gear_kind := str(data.get("fishing_gear_kind", ""))
		if gear_kind == "bait" or gear_kind == "accessory":
			var gear_id := str(action_snapshot.get("id", ""))
			_action_button("Desequipar" if FishingGear.selected(gear_kind) == gear_id else "Equipar na vara", _select_fishing_gear, false, false, "use")
			rows += 1
		if bool(data.get("consumable", false)):
			_action_button("Usar", _use_context_item, false, false, "use")
			rows += 1
		_action_button("Dividir", _split_context_item, count < 2 or not has_space, false, "split")
		rows += 1
		_action_button("Dropar", _drop_context_item, false, false, "drop")
		_action_button("Descartar", _confirm_context_discard, false, true, "discard")
		rows += 2
		action_hint.text = "Sem espaço para dividir." if count > 1 and not has_space else ""
	action_buttons.size = Vector2(136, 0)
	action_hint.position.y = 39 + rows * 26 + 2
	_resize_action_menu()
	if action_menu.visible:
		var bounds := get_viewport_rect()
		action_menu.global_position = action_menu.global_position.clamp(bounds.position, (bounds.end - action_menu.size * action_menu.scale).max(bounds.position))

func _resize_action_menu() -> void:
	action_hint.visible = not action_hint.text.is_empty()
	action_menu.size = Vector2(158, action_hint.position.y + (44 if action_hint.visible else 8))
	if action_menu.visible:
		var bounds := get_viewport_rect()
		action_menu.global_position = action_menu.global_position.clamp(bounds.position, (bounds.end - action_menu.size * action_menu.scale).max(bounds.position))

func _confirm_context_discard() -> void:
	if not _action_valid():
		_close_action_menu()
		return
	_render_action_buttons(true)

func _drop_context_item() -> void:
	if not _action_valid():
		_close_action_menu()
		return
	if _drop_inventory_stack(action_index): _refresh_all()
	else: _close_action_menu()

func _discard_context_item() -> void:
	if not _action_valid():
		_close_action_menu()
		return
	inventory[action_index] = {}
	_ui_sound("ui_confirm")
	manager._save_inventory()
	_refresh_all()

func _split_context_item() -> void:
	if not _action_valid():
		_close_action_menu()
		return
	var before: Array = inventory.duplicate(true)
	manager._split_stack(action_index)
	if before != inventory: _ui_sound("ui_move")
	_refresh_all()

func _open_catalog_context() -> void:
	if _action_valid() and str(action_snapshot.get("id", "")) == FishingCollection.BOOK_ID:
		open_fishing_catalog()
	else:
		_close_action_menu()

func open_fishing_catalog() -> bool:
	if is_instance_valid(fishing_catalog) or get_tree().paused or dragging or is_storage_open() or is_processor_open() or is_building_panel_open() or is_animal_panel_open() or is_shipping_panel_open() or craft_station != "manual": return false
	if not fishing_has_item(FishingCollection.BOOK_ID): return false
	_close_action_menu()
	_hide_tooltip()
	fishing_catalog_from_hotbar = not inventory_visible
	if fishing_catalog_from_hotbar: _set_inventory_visible(true)
	fishing_catalog = FishingCatalog.new()
	fishing_catalog.name = "FishingCatalog"
	fishing_catalog.connect("close_requested", _close_fishing_catalog)
	add_child(fishing_catalog)
	main_panel.hide()
	_ui_sound("ui_open")
	return true

func _close_fishing_catalog() -> void:
	if not is_instance_valid(fishing_catalog): return
	var old := fishing_catalog
	fishing_catalog = null
	old.hide()
	old.queue_free()
	var from_hotbar := fishing_catalog_from_hotbar
	fishing_catalog_from_hotbar = false
	if is_instance_valid(main_panel): main_panel.visible = inventory_visible
	if from_hotbar and inventory_visible: _set_inventory_visible(false, false)
	_ui_sound("ui_close")

func _select_fishing_gear() -> void:
	if not _action_valid():
		_close_action_menu()
		return
	var id := str(action_snapshot.get("id", ""))
	var data: Dictionary = item_db.get(id, {})
	var kind := str(data.get("fishing_gear_kind", ""))
	if FishingGear.toggle(kind, id):
		_ui_sound("ui_confirm")
		status_label.text = "Pesca: " + (str(data.get("name", id)) + " equipado(a)" if FishingGear.selected(kind) == id else "equipamento removido")
		_refresh_all()
	_close_action_menu()

func _fishing_stack_equipped(stack: Dictionary) -> bool:
	if stack.is_empty() or int(stack.get("quantity", 0)) <= 0: return false
	if manager.save_blocked or manager.world_id.is_empty() or manager.world_id != str(Saves.current.get("id", "")): return false
	var id := str(stack.get("id", ""))
	if FishingGear.BAITS.has(id): return FishingGear.selected("bait") == id
	if FishingGear.ACCESSORIES.has(id): return FishingGear.selected("accessory") == id
	return false

func _build_fishing_equipped_marker(slot: Panel) -> void:
	var frame := Panel.new()
	frame.name = "FishingEquippedMarker"
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.z_index = 3
	var outline := _panel_style(Color(0.0, 0.0, 0.0, 0.0), Color("#719d50"), 2)
	outline.set_corner_radius_all(3)
	frame.add_theme_stylebox_override("panel", outline)
	slot.add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = 3.0
	frame.offset_top = 3.0
	frame.offset_right = -3.0
	frame.offset_bottom = -3.0
	var badge := Panel.new()
	badge.name = "Badge"
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := _panel_style(Color("#4c7138"), Color("#d8e8a3"), 1)
	bg.set_corner_radius_all(3)
	badge.add_theme_stylebox_override("panel", bg)
	frame.add_child(badge)
	badge.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	badge.offset_left = -23.0
	badge.offset_top = 0.0
	badge.offset_right = 0.0
	badge.offset_bottom = 17.0
	var text := Label.new()
	text.text = "EQ"
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.add_theme_font_size_override("font_size", 11)
	text.add_theme_color_override("font_color", Color("#fff5d7"))
	badge.add_child(text)
	text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.hide()

func _update_fishing_equipped_marker(slot: Panel, stack: Dictionary) -> void:
	var frame := slot.get_node_or_null("FishingEquippedMarker") as Panel
	if is_instance_valid(frame): frame.visible = _fishing_stack_equipped(stack)

func fishing_has_item(id: String) -> bool:
	if manager.save_blocked or manager.world_id != str(Saves.current.get("id", "")) or manager.world_id.is_empty(): return false
	for stack in inventory:
		if str(stack.get("id", "")) == id and int(stack.get("quantity", 0)) > 0: return true
	return false

func fishing_consume_bait(id: String) -> bool:
	if dragging or not FishingGear.BAITS.has(id) or not fishing_has_item(id): return false
	for index in range(inventory.size()):
		var stack: Dictionary = inventory[index]
		if str(stack.get("id", "")) != id or int(stack.get("quantity", 0)) <= 0: continue
		var count := int(stack["quantity"]) - 1
		if count == 0: inventory[index] = {}
		else: inventory[index]["quantity"] = count
		manager._save_inventory()
		_refresh_all()
		return true
	return false

func _use_context_item() -> void:
	if not _action_valid():
		_close_action_menu()
		return
	var data: Dictionary = item_db.get(str(action_snapshot.get("id", "")), {})
	if not bool(data.get("consumable", false)): return
	var pm := get_node_or_null("/root/PlayerManager")
	if pm == null or action_world.is_empty():
		action_hint.text = "Carregue uma partida."
		_resize_action_menu()
		return
	var stats: Dictionary = pm.snapshot()
	var effects: Dictionary = {"hp": int(data.get("health_restore", 0)), "mp": int(data.get("mana_restore", 0)), "energy": int(data.get("energy_restore", 0))}
	var useful := false
	for resource in effects:
		if int(effects[resource]) > 0 and int(stats.get(resource, 0)) < int(stats.get("max_" + str(resource), 0)):
			useful = true
	if not useful:
		_ui_sound("ui_invalid")
		action_hint.text = "Status já recuperados."
		_resize_action_menu()
		return
	_ui_sound("ui_confirm")
	var index := action_index
	var remaining := int(action_snapshot.get("quantity", 1)) - 1
	if remaining <= 0:
		inventory[index] = {}
	else:
		inventory[index]["quantity"] = remaining
	for resource in effects:
		if int(effects[resource]) > 0:
			pm.restore(str(resource), int(effects[resource]))
	manager._save_inventory()
	_refresh_all()

func _ui_sound(id: String) -> void:
	var audio := get_tree().get_first_node_in_group("world_sound_manager")
	if is_instance_valid(audio): audio.call("play_sfx", id)


# Equipment page uses the supplied transparent assets; inventory data stays in Manager.
func _equip_texture(key: String) -> Texture2D:
	return load(EQUIP_ART + key + ".png") as Texture2D

func _equip_image(parent: Control, texture: Texture2D, pos: Vector2, dims: Vector2) -> TextureRect:
	var image := TextureRect.new()
	image.texture = texture
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	parent.add_child(image)
	image.position = pos
	image.size = dims
	return image

func _icon_shadow(parent: Control, texture: Texture2D, pos: Vector2, dims: Vector2, offset: Vector2 = Vector2(2, 2), alpha: float = 0.22) -> TextureRect:
	var shadow := TextureRect.new()
	shadow.texture = texture
	shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shadow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shadow.modulate = Color(0.0, 0.0, 0.0, alpha)
	parent.add_child(shadow)
	shadow.position = pos + offset
	shadow.size = dims
	return shadow

func _equip_style(key: String) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = _equip_texture(key)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style.set_texture_margin(side, 0)
		style.set_content_margin(side, 0)
	return style

func _build_equipment_page() -> void:
	# Same logical menu dimensions as V7.5.1; no changes to the menu scale.
	var labels := ["Cabeça", "Corpo", "Calça", "Bota", "Luva", "Anel", "Colar", "Runa"]
	_equip_image(ref_equip, _equip_texture("portrait"), Vector2(73, 5), Vector2(97, 200))
	equip_portrait = _equip_image(ref_equip, null, Vector2(87, 52), Vector2(69, 108))
	equip_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for i in range(EQUIP_KEYS.size()):
		var key: String = EQUIP_KEYS[i]
		var button := Button.new()
		button.focus_mode = Control.FOCUS_NONE
		button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		button.position = Vector2(8 if i < 4 else 180, 5 + (i % 4) * 58)
		button.custom_minimum_size = Vector2(55, 55)
		button.size = Vector2(55, 55)
		for state in ["normal", "hover", "pressed", "disabled"]:
			button.add_theme_stylebox_override(state, _equip_style(key))
		button.tooltip_text = labels[i] + " — vazio"
		ref_equip.add_child(button)
		equip_buttons[key] = button
		var item_icon := _equip_image(button, null, Vector2(5, 5), Vector2(45, 45))
		item_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		equip_item_icons[key] = item_icon
		button.pressed.connect(_unequip_item.bind(key))
	var divider_texture := _status_art("divider")
	if divider_texture != null:
		var art_width := float(divider_texture.get_width())
		var art_height := float(divider_texture.get_height())
		var left_art := AtlasTexture.new()
		left_art.atlas = divider_texture
		left_art.region = Rect2(0, 0, art_width * 0.34, art_height)
		var right_art := AtlasTexture.new()
		right_art.atlas = divider_texture
		right_art.region = Rect2(art_width * 0.66, 0, art_width * 0.34, art_height)
		_equip_image(ref_equip, left_art, Vector2(10, 242), Vector2(47, 10))
		_equip_image(ref_equip, right_art, Vector2(186, 242), Vector2(47, 10))
	var heading := _ref_label(ref_equip, "EQUIPAMENTOS", Vector2(60, 236), Vector2(123, 20), 12, true)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Three 52 px slots + two 8 px gaps = 172 px; three visible rows use the space better.
	equip_scroll = ScrollContainer.new()
	equip_scroll.position = Vector2(27, 261)
	equip_scroll.size = Vector2(188, 172)
	equip_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	equip_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	equip_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	equip_scroll.clip_contents = true
	equip_scroll.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	ref_equip.add_child(equip_scroll)
	var bar := equip_scroll.get_v_scroll_bar()
	bar.custom_minimum_size.x = 8
	bar.add_theme_stylebox_override("scroll", _scroll_style(Color("#d6a16c"), Color("#b77c44")))
	bar.add_theme_stylebox_override("scroll_focus", _scroll_style(Color("#d6a16c"), Color("#b77c44")))
	bar.add_theme_stylebox_override("grabber", _scroll_style(Color("#edbd84"), Color("#ad713c")))
	bar.add_theme_stylebox_override("grabber_highlight", _scroll_style(Color("#f1c17e"), Color("#8d542c")))
	bar.add_theme_stylebox_override("grabber_pressed", _scroll_style(Color("#ae703d"), Color("#754321")))
	equip_grid = GridContainer.new()
	equip_grid.columns = 3
	equip_grid.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	equip_grid.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	equip_grid.add_theme_constant_override("h_separation", 8)
	equip_grid.add_theme_constant_override("v_separation", 8)
	equip_scroll.add_child(equip_grid)
	equip_fade_top = _craft_image(ref_equip, "list_fade_top", Vector2(27, 261), Vector2(172, 8))
	equip_fade_bottom = _craft_image(ref_equip, "list_fade_bottom", Vector2(27, 425), Vector2(172, 8))
	for fade in [equip_fade_top, equip_fade_bottom]:
		fade.stretch_mode = TextureRect.STRETCH_SCALE
		fade.hide()
	bar.value_changed.connect(_update_equipment_fades)
	bar.changed.connect(_update_equipment_fades)
	bar.visibility_changed.connect(_update_equipment_fades)
	equip_notice = _ref_label(ref_equip, "", Vector2(0, 442), Vector2(243, 16), 11)
	equip_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	equip_notice.clip_text = true

func _update_equipment_fades(_value: float = 0.0) -> void:
	if not is_instance_valid(equip_scroll) or not is_instance_valid(equip_fade_top) or not is_instance_valid(equip_fade_bottom): return
	var bar := equip_scroll.get_v_scroll_bar()
	var remaining := maxf(0.0, bar.max_value - bar.page - bar.value)
	equip_fade_top.visible = bar.visible and bar.value > 0.5
	equip_fade_bottom.visible = bar.visible and remaining > 0.5
	equip_fade_top.modulate.a = clampf(bar.value / 12.0, 0.0, 1.0)
	equip_fade_bottom.modulate.a = clampf(remaining / 12.0, 0.0, 1.0)

func _refresh_equipment_portrait() -> void:
	var path := "res://scenes/player/" + Saves.character_id(Saves.current) + "_movement.tres"
	if ResourceLoader.exists(path, "SpriteFrames"):
		var frames := load(path) as SpriteFrames
		if frames != null and frames.has_animation("idle_down") and frames.get_frame_count("idle_down") > 0:
			_set_equipment_portrait(frames.get_frame_texture("idle_down", 0))
			return
	var fallback := "res://assets/characters/portraits/%s.png" % Saves.character_id(Saves.current)
	if ResourceLoader.exists(fallback): _set_equipment_portrait(load(fallback) as Texture2D)

func _set_equipment_portrait(source: Texture2D) -> void:
	if source == null: return
	var image := source.get_image()
	if image == null or image.is_empty():
		equip_portrait.texture = source
		return
	var bounds := image.get_used_rect()
	if bounds.size.x > 0 and bounds.size.y > 0:
		equip_portrait.texture = ImageTexture.create_from_image(image.get_region(bounds))
	else:
		equip_portrait.texture = source

func _equipment_key(data: Dictionary) -> String:
	var explicit := str(data.get("equip_slot", "")).to_lower()
	if explicit in EQUIP_KEYS: return explicit
	var category := str(data.get("category", "")).to_lower()
	if category not in ["armadura", "equipamento", "acessório", "acessorio", "roupa", "runa"]: return ""
	var sub := str(data.get("subcategory", category)).to_lower()
	var mapping := {"cabeça":"head", "cabeca":"head", "capacete":"head", "corpo":"body", "peito":"body", "calça":"legs", "calca":"legs", "bota":"boots", "botas":"boots", "luva":"gloves", "luvas":"gloves", "anel":"ring", "colar":"necklace", "runa":"rune"}
	return str(mapping.get(sub, sub if sub in EQUIP_KEYS else ""))

func _refresh_equipment() -> void:
	for key in EQUIP_KEYS:
		var raw: Variant = equipped_items.get(key, {})
		var item: Dictionary = raw if raw is Dictionary else {}
		var data: Dictionary = item_db.get(str(item.get("id", "")), {})
		var button: Button = equip_buttons[key]
		var icon: TextureRect = equip_item_icons[key]
		button.add_theme_stylebox_override("normal", _equip_style(key if item.is_empty() else "slot"))
		button.add_theme_stylebox_override("hover", _equip_style(key if item.is_empty() else "slot"))
		button.add_theme_stylebox_override("pressed", _equip_style(key if item.is_empty() else "slot"))
		icon.texture = null if item.is_empty() else _item_texture(str(item.get("id", "")), data)
		ItemShadow.sync(icon)
		button.tooltip_text = "Vazio" if item.is_empty() else str(data.get("name", item.get("id", ""))) + " — clique para retirar"
	for child in equip_grid.get_children():
		equip_grid.remove_child(child)
		child.queue_free()
	var indices: Array[int] = []
	for i in range(mini(BACKPACK_COUNT, inventory.size())):
		var item: Dictionary = inventory[i]
		if item.is_empty(): continue
		var data: Dictionary = item_db.get(str(item.get("id", "")), {})
		if not _equipment_key(data).is_empty(): indices.append(i)
	for n in range(maxi(15, ceili(float(indices.size()) / 3.0) * 3)):
		var button := Button.new()
		button.custom_minimum_size = Vector2(52, 52)
		button.focus_mode = Control.FOCUS_NONE
		button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		for state in ["normal", "hover", "pressed", "disabled"]: button.add_theme_stylebox_override(state, _equip_style("slot"))
		equip_grid.add_child(button)
		if n >= indices.size():
			button.disabled = true
			continue
		var index: int = indices[n]
		var item: Dictionary = inventory[index]
		var data: Dictionary = item_db.get(str(item.get("id", "")), {})
		var tex := _item_texture(str(item.get("id", "")), data)
		_icon_shadow(button, tex, Vector2(7, 7), Vector2(36, 36), Vector2(2, 2), 0.20).texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_equip_image(button, tex, Vector2(7, 7), Vector2(36, 36)).texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		button.tooltip_text = str(data.get("name", "Equipamento")) + " — clique para equipar"
		button.pressed.connect(_equip_from_backpack.bind(index))
	equip_notice.text = "Nenhum equipamento na mochila" if indices.is_empty() else "%d equipamento(s) disponível(is)" % indices.size()
	call_deferred("_update_equipment_fades")

func _equipment_can_save() -> bool:
	return not manager.save_blocked and not manager.world_id.is_empty() and str(Saves.current.get("id", "")) == manager.world_id and manager._validate_save(inventory)

func _commit_equipment() -> void:
	Saves.current["equipment"] = equipped_items.duplicate(true)
	manager._save_inventory()
	_ui_sound("ui_confirm")
	_refresh_all()

func _equip_from_backpack(index: int) -> void:
	if not _equipment_can_save() or index < 0 or index >= BACKPACK_COUNT: return
	var item: Dictionary = inventory[index]
	if item.is_empty(): return
	var data: Dictionary = item_db.get(str(item.get("id", "")), {})
	var key := _equipment_key(data)
	if key.is_empty(): return
	var previous: Variant = equipped_items.get(key, {})
	if not previous is Dictionary: return
	var old: Dictionary = previous
	var quantity := int(item.get("quantity", 1))
	var destination := index if quantity == 1 else -1
	if quantity > 1 and not old.is_empty():
		for i in range(BACKPACK_COUNT):
			if inventory[i].is_empty():
				destination = i
				break
		if destination == -1:
			equip_notice.text = "Mochila cheia"
			return
	var single := item.duplicate(true)
	single["quantity"] = 1
	if quantity == 1: inventory[index] = old.duplicate(true)
	else:
		inventory[index]["quantity"] = quantity - 1
		if destination >= 0: inventory[destination] = old.duplicate(true)
	equipped_items[key] = single
	_commit_equipment()

func _unequip_item(key: String) -> void:
	if not _equipment_can_save(): return
	var raw: Variant = equipped_items.get(key, {})
	if not raw is Dictionary or raw.is_empty(): return
	for i in range(BACKPACK_COUNT):
		if inventory[i].is_empty():
			inventory[i] = raw.duplicate(true)
			equipped_items.erase(key)
			_commit_equipment()
			return
	equip_notice.text = "Mochila cheia"
	_ui_sound("ui_invalid")


func _status_art(key: String) -> Texture2D:
	return load(STATUS_ART + key + ".png") as Texture2D

func _build_reference_status() -> void:
	_equip_image(ref_status, _status_art("portrait"), Vector2(7, 10), Vector2(91, 125))
	status_portrait = _equip_image(ref_status, null, Vector2(20, 30), Vector2(65, 87))
	status_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	status_name = _ref_label(ref_status, "Jogador", Vector2(106, 31), Vector2(135, 48), 19, true)
	status_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_name.clip_text = true
	stat_values["status_level"] = _ref_label(ref_status, "Nível: 1", Vector2(106, 81), Vector2(135, 30), 19, true)
	var keys := ["hp", "energy", "xp"]
	var labels := ["Vida", "Energia", "Experiência"]
	for i in range(keys.size()):
		var key: String = keys[i]
		var y := 136.0 + i * 49.0
		_equip_image(ref_status, _status_art(key), Vector2(5, y + 8), Vector2(27, 27))
		_ref_label(ref_status, labels[i], Vector2(38, y), Vector2(130, 24), 18, true)
		var val := _ref_label(ref_status, "0 / 0", Vector2(150, y), Vector2(87, 24), 15)
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		stat_values["status_" + key] = val
		var track := _equip_image(ref_status, _status_art("bar_" + key + "_empty"), Vector2(38, y + 27), Vector2(199, 17))
		track.stretch_mode = TextureRect.STRETCH_SCALE
		var clip := Control.new()
		clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip.clip_contents = true
		track.add_child(clip)
		clip.size = Vector2(199, 17)
		var fill := _equip_image(clip, _status_art("bar_" + key), Vector2.ZERO, Vector2(199, 17))
		fill.stretch_mode = TextureRect.STRETCH_SCALE
		status_fills[key] = clip
	_equip_image(ref_status, _status_art("divider"), Vector2(5, 289), Vector2(233, 15))
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	ref_status.add_child(scroll)
	scroll.position = Vector2(5, 309)
	scroll.size = Vector2(233, 167)
	var bar := scroll.get_v_scroll_bar()
	bar.custom_minimum_size.x = 8
	bar.add_theme_stylebox_override("scroll", _scroll_style(Color("#d6a16c"), Color("#b77c44")))
	bar.add_theme_stylebox_override("grabber", _scroll_style(Color("#edbd84"), Color("#ad713c")))
	status_attributes = VBoxContainer.new()
	status_attributes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_attributes.add_theme_constant_override("separation", 3)
	scroll.add_child(status_attributes)
	_add_status_attribute("attack", "Ataque")
	_add_status_attribute("defense", "Defesa")
	_add_status_attribute("speed", "Velocidade")
	_add_status_attribute("luck", "Sorte")

func _add_status_attribute(key: String, title_text: String) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 35
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_attributes.add_child(row)
	var icon := TextureRect.new()
	icon.texture = _status_art(key)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(30, 30)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	var label := _ref_label(row, title_text + ":", Vector2.ZERO, Vector2.ZERO, 19)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var val := _ref_label(row, "—", Vector2.ZERO, Vector2.ZERO, 19, true)
	val.custom_minimum_size.x = 45
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	stat_values["status_attr_" + key] = val

func _refresh_reference_status(stats: Dictionary) -> void:
	if not is_instance_valid(status_name): return
	status_name.text = str(stats.get("name", Saves.current.get("name", "Jogador")))
	(stat_values["status_level"] as Label).text = "Nível: %s" % stats.get("level", 1)
	for key in ["hp", "energy", "xp"]:
		var amount := float(stats.get(key, 0))
		var maximum_value := float(stats.get("xp_required" if key == "xp" else "max_" + key, 0))
		(stat_values["status_" + key] as Label).text = "%d / %d" % [int(amount), int(maximum_value)]
		(status_fills[key] as Control).size.x = 199.0 * clampf(amount / maxf(maximum_value, 1.0), 0.0, 1.0)
	var attrs: Dictionary = stats.get("attributes", {})
	for key in ["attack", "defense", "speed", "luck"]:
		var value: Variant = stats.get(key, attrs.get(key, "—"))
		(stat_values["status_attr_" + key] as Label).text = str(value)


# Armazenamento V1.1: abertura e inspeção da instância real do baú.
func is_storage_open() -> bool:
	return not storage_id.is_empty()

func _storage_context_valid() -> bool:
	if not is_instance_valid(storage_source) or storage_source.is_queued_for_deletion(): return false
	var status: Dictionary = storage_source.call("chest_status", storage_id, self)
	if not bool(status.get("ok", false)): return false
	_refresh_storage_view(status)
	return true

func open_storage(source: Node, chest_id: String) -> String:
	if inventory_visible or dragging or get_tree().paused or not is_instance_valid(source):
		return "Não é possível abrir o baú."
	if not source.is_in_group("placed_object_manager") or not source.has_method("chest_status"):
		return "Baú inválido."
	var status: Dictionary = source.call("chest_status", chest_id, self)
	if not status.get("ok", false): return str(status.get("reason", "Baú indisponível."))
	_set_inventory_visible(true, not source.has_method("chest_set_open"))
	storage_source = source
	storage_id = chest_id
	storage_check_elapsed = 0.0
	main_panel.hide()
	_build_storage_page(status)
	_layout_inventory_panel()
	if source.has_method("chest_set_open"): source.call("chest_set_open", chest_id, true)
	return ""

func _close_storage() -> void:
	if is_instance_valid(storage_source) and storage_source.has_method("chest_set_open"):
		storage_source.call("chest_set_open", storage_id, false)
	# Não execute callbacks de edição durante a destruição da interface.
	if is_instance_valid(storage_title_edit):
		storage_title_edit.hide()
		storage_title_edit.release_focus()
	if is_instance_valid(storage_color_button): storage_color_button.get_popup().hide()
	_close_storage_menu()
	storage_hint = null
	storage_source = null
	storage_id = ""
	storage_check_elapsed = 0.0
	_hide_tooltip()
	if is_instance_valid(storage_page):
		storage_page.hide()
		remove_child(storage_page)
		storage_page.queue_free()
	storage_page = null
	storage_chest_cells.clear()
	storage_player_cells.clear()
	storage_snapshot.clear()
	storage_player_snapshot.clear()
	storage_scroll = null
	storage_fade_top = null
	storage_fade_bottom = null
	storage_title = null
	storage_kind = null
	storage_title_edit = null
	storage_color_button = null
	storage_color_swatches.clear()
	storage_chest_icon = null
	storage_chest_icon_shadow = null
	storage_chest_count = null
	storage_player_count = null
	_switch_tab(0)

# V1.3: both grids are interactive views of the real inventories.
func _storage_style(bg: Color, border: Color, width: int = 2, radius: int = 8, shadow: int = 0, shadow_alpha: float = 0.0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)
	style.anti_aliasing = true
	style.shadow_size = shadow
	style.shadow_color = Color(0, 0, 0, shadow_alpha)
	return style

func _storage_frame(parent: Control, pos: Vector2, size: Vector2, bg: Color, border: Color, width: int = 2, radius: int = 8, shadow: int = 0, shadow_alpha: float = 0.0) -> Panel:
	var panel := Panel.new()
	panel.position = pos
	panel.size = size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _storage_style(bg, border, width, radius, shadow, shadow_alpha))
	parent.add_child(panel)
	return panel

func _storage_chest_preview_texture(item_id: String, color_key: String) -> Texture2D:
	var tex := StorageChestVisual.texture(item_id, StoragePersonalization.COLORS.find(color_key))
	return tex if tex != null else _item_texture(item_id, item_db.get(item_id, {}))

func _build_storage_page(status: Dictionary) -> void:
	var root := Panel.new()
	storage_page = root
	root.name = "StoragePage"
	root.size = STORAGE_SIZE
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var frame := _storage_style(Color("#c0844a"), Color("#744020"), 4, 10, 8, 0.24)
	root.add_theme_stylebox_override("panel", frame)
	add_child(root)
	var inner := Panel.new()
	inner.position = Vector2(9, 9)
	inner.size = STORAGE_SIZE - Vector2(18, 18)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inner_style := _storage_style(Color("#f7d6a4"), Color("#e4ad68"), 2, 8)
	inner.add_theme_stylebox_override("panel", inner_style)
	root.add_child(inner)
	storage_header_band = _storage_frame(root, Vector2(14, 12), Vector2(STORAGE_SIZE.x - 28, 62), Color("#f1c88d"), Color("#c98a4d"), 2, 8)
	var item_id := str(status["item_id"])
	var tex := _storage_chest_preview_texture(item_id, str(status["state"].get("color", "original")))
	storage_chest_icon_shadow = _icon_shadow(root, tex, Vector2(22, 18), Vector2(40, 40), Vector2(2, 2), 0.22)
	storage_chest_icon = _equip_image(root, tex, Vector2(22, 18), Vector2(40, 40))
	storage_chest_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	storage_title = _ref_label(root, "", Vector2(68, 13), Vector2(238, 28), 19, true)
	storage_title.clip_text = true
	storage_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	storage_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_build_storage_personalization(root, item_id)
	storage_kind = _ref_label(root, str(item_db.get(item_id, {}).get("name", "Baú")), Vector2(68, 40), Vector2(238, 18), 11)
	storage_kind.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	storage_kind.add_theme_color_override("font_color", Color("#8c6037"))
	var close := Button.new()
	# Botão sobre o canto externo da moldura, como no inventário normal.
	close.custom_minimum_size = Vector2(26, 26)
	close.focus_mode = Control.FOCUS_NONE
	close.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close.tooltip_text = "Fechar (Esc)"
	_storage_button_style(close)
	root.add_child(close)
	root.clip_contents = false
	close.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	close.offset_left = -15.0
	close.offset_right = 11.0
	close.offset_top = -11.0
	close.offset_bottom = 15.0
	close.z_index = 4
	# Draw a small, centered X rather than stretching the old pixel texture.
	var close_mark := Control.new()
	close_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	close.add_child(close_mark)
	close_mark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	close_mark.draw.connect(func():
		var center := close_mark.size * 0.5
		var ink := Color("#855034")
		close_mark.draw_line(center + Vector2(-4, -4), center + Vector2(4, 4), ink, 2.0, true)
		close_mark.draw_line(center + Vector2(-4, 4), center + Vector2(4, -4), ink, 2.0, true)
	)
	close.pressed.connect(func(): _set_inventory_visible(false))
	_craft_image(root, "divider", Vector2(21, 76), Vector2(336, 10))
	storage_chest_section = _storage_frame(root, Vector2(18, 104), Vector2(342, 222), STORAGE_SECTION_BG, Color("#cf955a"), 2, 10)
	storage_chest_count = _ref_label(root, "", Vector2(24, 87), Vector2(330, 16), 12)
	storage_chest_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	storage_chest_count.size = Vector2(330, 16)
	storage_scroll = ScrollContainer.new()
	storage_scroll.position = Vector2(24, 110)
	storage_scroll.size = Vector2(STORAGE_GRID_WIDTH + 16, STORAGE_CHEST_HEIGHT)
	storage_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	storage_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if int(status["capacity"]) > 24 else ScrollContainer.SCROLL_MODE_DISABLED
	storage_scroll.clip_contents = true
	storage_scroll.focus_mode = Control.FOCUS_NONE
	storage_scroll.add_theme_constant_override("scrollbar_h_separation", 4)
	storage_scroll.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	root.add_child(storage_scroll)
	var bar := storage_scroll.get_v_scroll_bar()
	bar.custom_minimum_size.x = 10
	bar.focus_mode = Control.FOCUS_NONE
	bar.add_theme_stylebox_override("scroll", _scroll_style(Color("#d6a16c"), Color("#b77c44")))
	bar.add_theme_stylebox_override("scroll_focus", _scroll_style(Color("#d6a16c"), Color("#b77c44")))
	bar.add_theme_stylebox_override("grabber", _scroll_style(Color("#edbd84"), Color("#ad713c")))
	bar.add_theme_stylebox_override("grabber_highlight", _scroll_style(Color("#f1c17e"), Color("#8d542c")))
	bar.add_theme_stylebox_override("grabber_pressed", _scroll_style(Color("#ae703d"), Color("#754321")))
	var chest_grid := _storage_grid(storage_scroll, Vector2.ZERO)
	for i in range(int(status["capacity"])):
		storage_chest_cells.append(_storage_cell(chest_grid, false, i))
	storage_fade_top = _make_storage_fade(root, storage_scroll.position, false)
	storage_fade_bottom = _make_storage_fade(root, storage_scroll.position + Vector2(0, STORAGE_CHEST_HEIGHT - 8), true)
	bar.value_changed.connect(_update_storage_fades)
	bar.changed.connect(_update_storage_fades)
	bar.visibility_changed.connect(_update_storage_fades)
	_storage_frame(root, Vector2(18, 332), Vector2(342, 44), Color("#efc98f"), Color("#c7884c"), 2, 9)
	_build_storage_management(root)
	_craft_image(root, "divider", Vector2(21, 380), Vector2(336, 10))
	storage_player_section = _storage_frame(root, Vector2(18, 412), Vector2(342, 276), STORAGE_SECTION_BG, Color("#cf955a"), 2, 10)
	_ref_label(root, "MOCHILA", Vector2(24, 391), Vector2(180, 20), 15, true)
	storage_player_count = _ref_label(root, "", Vector2(213, 391), Vector2(135, 20), 12)
	storage_player_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var player_grid := _storage_grid(root, Vector2(24, 418))
	for i in range(BACKPACK_COUNT):
		storage_player_cells.append(_storage_cell(player_grid, true, i))
	# Five rows occupy 264 px; the footer is kept separate.
	storage_footer_band = _storage_frame(root, Vector2(18, 694), Vector2(342, 34), Color("#f1c88d"), Color("#cf955a"), 1, 7)
	var shortcuts := _ref_label(root, "Ctrl: dividir  •  Shift: transferir  •  Direito: quantidade", Vector2(22, 695), Vector2(334, 16), 10)
	shortcuts.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shortcuts.clip_text = true
	shortcuts.size = Vector2(334, 16)
	storage_hint = _ref_label(root, "Pronto", Vector2(22, 711), Vector2(334, 16), 10)
	storage_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	storage_hint.clip_text = true
	storage_hint.size = Vector2(334, 16)
	storage_hint.add_theme_color_override("font_color", Color("#8c6037"))
	_refresh_storage_view(status)
	_update_storage_fades.call_deferred()

func _build_storage_personalization(root: Control, item_id: String) -> void:
	storage_title.mouse_filter = Control.MOUSE_FILTER_STOP
	storage_title.mouse_default_cursor_shape = Control.CURSOR_IBEAM
	storage_title.tooltip_text = "Clique para renomear o baú (até 40 caracteres)."
	storage_title.gui_input.connect(_storage_title_input)
	storage_title_edit = LineEdit.new()
	storage_title_edit.position = storage_title.position
	storage_title_edit.size = storage_title.size
	storage_title_edit.max_length = StoragePersonalization.MAX_NAME_LENGTH
	storage_title_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	storage_title_edit.add_theme_font_size_override("font_size", 17)
	storage_title_edit.add_theme_color_override("font_color", Color("#532b16"))
	storage_title_edit.add_theme_color_override("caret_color", Color("#532b16"))
	storage_title_edit.add_theme_color_override("font_selected_color", Color("#fff4df"))
	storage_title_edit.add_theme_color_override("selection_color", Color("#a36a35"))
	var edit_style := _panel_style(Color("#ffe4b6"), Color("#a36a35"), 1)
	storage_title_edit.add_theme_stylebox_override("normal", edit_style)
	storage_title_edit.add_theme_stylebox_override("focus", edit_style)
	root.add_child(storage_title_edit)
	storage_title_edit.hide()
	storage_title_edit.text_submitted.connect(func(_value: String): _storage_finish_name(true))
	storage_title_edit.focus_exited.connect(func(): _storage_finish_name(true))
	# Pequeno seletor junto à lateral direita da moldura, abaixo do botão X.
	storage_color_button = MenuButton.new()
	storage_color_button.position = Vector2(312, 46)
	storage_color_button.size = Vector2(46, 24)
	storage_color_button.text = "▾"
	storage_color_button.focus_mode = Control.FOCUS_NONE
	storage_color_button.tooltip_text = "Cor do baú"
	storage_color_button.add_theme_font_size_override("font_size", 11)
	storage_color_button.add_theme_color_override("font_color", Color("#63351e"))
	storage_color_button.add_theme_color_override("font_hover_color", Color("#63351e"))
	storage_color_button.add_theme_color_override("font_pressed_color", Color("#63351e"))
	_storage_button_style(storage_color_button)
	storage_color_button.add_theme_constant_override("icon_max_width", 18)
	storage_color_button.add_theme_constant_override("h_separation", 3)
	root.add_child(storage_color_button)
	storage_color_button.size = Vector2(46, 24)
	var popup := storage_color_button.get_popup()
	popup.add_theme_font_size_override("font_size", 13)
	popup.add_theme_color_override("font_color", Color("#63351e"))
	popup.add_theme_color_override("font_hover_color", Color("#63351e"))
	popup.add_theme_stylebox_override("panel", _panel_style(STORAGE_BG, Color("#a36a35"), 2))
	popup.add_theme_stylebox_override("hover", _storage_style(Color("#edb775"), Color("#b77c44"), 1, 6))
	for i in range(StoragePersonalization.COLORS.size()):
		var value: String = StoragePersonalization.COLORS[i]
		var texture := _storage_chest_preview_texture(item_id, value)
		storage_color_swatches.append(texture)
		popup.add_icon_check_item(texture, STORAGE_COLOR_NAMES[i], i)
	popup.id_pressed.connect(_storage_select_color)
	storage_color_button.icon = storage_color_swatches[0]
	storage_color_button.size = Vector2(46, 24)

func _storage_title_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton or not event.pressed or event.button_index != MOUSE_BUTTON_LEFT: return
	if dragging or not is_storage_open() or not _storage_context_valid(): return
	_close_storage_menu()
	_hide_tooltip()
	storage_title_edit.text = str(storage_snapshot.get("name", storage_title.text))
	storage_title.hide()
	storage_title_edit.show()
	storage_title_edit.grab_focus()
	storage_title_edit.select_all()
	storage_title.accept_event()

func _storage_finish_name(commit: bool) -> void:
	if not is_instance_valid(storage_title_edit) or not storage_title_edit.visible: return
	var value := storage_title_edit.text
	storage_title_edit.hide()
	storage_title_edit.release_focus()
	if is_instance_valid(storage_title): storage_title.show()
	if commit and is_storage_open() and not get_tree().paused:
		_storage_customize(value, str(storage_snapshot.get("color", "original")))

func _storage_select_color(index: int) -> void:
	if index < 0 or index >= StoragePersonalization.COLORS.size(): return
	if not is_storage_open() or dragging: return
	_storage_customize(str(storage_snapshot.get("name", "")), str(StoragePersonalization.COLORS[index]))

func _storage_customize(value: String, color: String) -> void:
	if not is_storage_open() or dragging or get_tree().paused or manager.save_blocked: return
	if not _storage_context_valid(): return
	var result: Dictionary = storage_source.call("chest_customize", storage_id, self, value, color)
	_storage_feedback(result)

func _storage_button_style(button: Button) -> void:
	for state in ["normal", "hover", "pressed", "disabled"]:
		var fill := Color("#f6d39e")
		var edge := Color("#bd854c")
		if state == "hover":
			fill = Color("#ffe5b8")
			edge = Color("#a66c35")
		elif state == "pressed":
			fill = Color("#e5b77c")
			edge = Color("#9a6839")
		elif state == "disabled":
			fill = Color("#e2c59f")
		var style := _storage_style(fill, edge, 1, 5)
		style.border_width_bottom = 2
		for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
			style.set_content_margin(side, 2)
		button.add_theme_stylebox_override(state, style)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func _build_storage_management(parent: Control) -> void:
	var entries := [
		["Depositar\ntudo", "deposit", "Guarda todos os itens da mochila. Não altera a hotbar."],
		["Depositar\nsimilares", "similar", "Guarda itens cujo tipo já está no baú. Não altera a hotbar."],
		["Recolher\ntudo", "collect", "Recolhe o que couber, priorizando pilhas existentes e hotbar."],
		["Organizar", "sort", "Agrupa pilhas compatíveis e ordena o baú por categoria e nome."]
	]
	for i in range(entries.size()):
		var entry: Array = entries[i]
		var action := str(entry[1])
		var button := Button.new()
		button.focus_mode = Control.FOCUS_NONE
		button.position = Vector2(24 + i * 83, 337)
		button.custom_minimum_size = Vector2(78, 34)
		button.size = Vector2(78, 34)
		_storage_button_style(button)
		parent.add_child(button)
		button.size = Vector2(78, 34)
		var caption := _ref_label(button, str(entry[0]), Vector2(2, 1), Vector2(74, 32), 11, true)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.clip_text = true
		caption.size = Vector2(74, 32)
		button.tooltip_text = str(entry[2])
		button.pressed.connect(_storage_manage.bind(action))

func _storage_manage(action: String) -> void:
	if not is_storage_open() or dragging or get_tree().paused or manager.save_blocked: return
	_close_storage_menu()
	_hide_tooltip()
	if not _storage_context_valid():
		_set_inventory_visible(false)
		return
	var result: Dictionary = storage_source.call("chest_manage", storage_id, self, action)
	_storage_feedback(result)

func _storage_grid(parent: Control, pos: Vector2) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = 6
	grid.position = pos
	grid.mouse_filter = Control.MOUSE_FILTER_PASS
	grid.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	grid.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	grid.add_theme_constant_override("h_separation", STORAGE_GAP)
	grid.add_theme_constant_override("v_separation", STORAGE_GAP)
	parent.add_child(grid)
	return grid

func _storage_cell(grid: GridContainer, player_slot: bool, index: int) -> Panel:
	var cell := Panel.new()
	cell.custom_minimum_size = Vector2.ONE * STORAGE_SLOT
	cell.mouse_filter = Control.MOUSE_FILTER_PASS
	cell.add_theme_stylebox_override("panel", _ref_style("slot"))
	cell.set_meta("storage_player_index" if player_slot else "storage_chest_index", index)
	grid.add_child(cell)
	cell.gui_input.connect(_on_storage_slot_input.bind(player_slot, index))
	var shadow := _icon_shadow(cell, null, Vector2(4, 4), Vector2(40, 40), Vector2(2, 2), 0.24)
	shadow.name = "Shadow"
	var icon := _equip_image(cell, null, Vector2(4, 4), Vector2(40, 40))
	icon.name = "Icon"
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var amount := _ref_label(cell, "", Vector2(2, 29), Vector2(43, 17), 13, true)
	amount.name = "Amount"
	amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	amount.add_theme_color_override("font_color", Color("#fffaf0"))
	amount.add_theme_color_override("font_outline_color", Color("#472a19"))
	amount.add_theme_constant_override("outline_size", 3)
	var track := ColorRect.new()
	track.name = "WaterTrack"
	track.position = Vector2(5, 42)
	track.size = Vector2(38, 4)
	track.color = Color("#251b15")
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_child(track)
	var fill := ColorRect.new()
	fill.name = "Fill"
	fill.position = Vector2(1, 1)
	fill.size = Vector2(36, 2)
	fill.color = Color("#39a6ec")
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(fill)
	track.hide()
	if player_slot: _build_fishing_equipped_marker(cell)
	cell.mouse_entered.connect(func(): cell.add_theme_stylebox_override("panel", _ref_style("slot_hover")))
	cell.mouse_exited.connect(func(): cell.add_theme_stylebox_override("panel", _ref_style("slot")))
	return cell

func _paint_storage_cell(cell: Panel, stack: Dictionary) -> void:
	_update_fishing_equipped_marker(cell, stack)
	var icon := cell.get_node("Icon") as TextureRect
	var shadow := cell.get_node("Shadow") as TextureRect
	var amount := cell.get_node("Amount") as Label
	var track := cell.get_node("WaterTrack") as ColorRect
	var fill := track.get_node("Fill") as ColorRect
	var id := str(stack.get("id", ""))
	icon.texture = null if stack.is_empty() else _item_texture(id, item_db.get(id, {}))
	shadow.texture = icon.texture
	amount.text = str(int(stack.get("quantity", 0))) if int(stack.get("quantity", 0)) > 1 else ""
	var capacity := manager.water_capacity(id)
	track.visible = not stack.is_empty() and capacity > 0
	if track.visible:
		fill.size.x = 36.0 * clampf(float(manager.water_amount(stack)) / float(capacity), 0.0, 1.0)

func _refresh_storage_view(status: Dictionary) -> void:
	if not is_instance_valid(storage_page): return
	var state: Dictionary = status["state"]
	var slots: Array = state["slots"]
	if slots.size() != storage_chest_cells.size() or inventory.size() < BACKPACK_COUNT: return
	if storage_snapshot != state:
		storage_snapshot = state.duplicate(true)
		var display_name := str(state["name"])
		storage_title.text = display_name
		var active_color := str(state.get("color", "original"))
		if is_instance_valid(storage_kind):
			var base_name := str(item_db.get(str(status["item_id"]), {}).get("name", "Baú"))
			if display_name.to_lower() == base_name.to_lower():
				storage_kind.text = "%d slots" % int(slots.size())
			else:
				storage_kind.text = base_name
		var accent := Color("#a86d37") if active_color == "original" else Color.from_string(active_color, Color("#a86d37"))
		storage_title.add_theme_color_override("font_color", Color("#63351e"))
		storage_chest_count.add_theme_color_override("font_color", Color("#795331"))
		if is_instance_valid(storage_header_band):
			storage_header_band.add_theme_stylebox_override("panel", _storage_style(Color("#f1c88d"), Color("#a87542").lerp(accent, 0.55), 2, 8))
		var color_index := StoragePersonalization.COLORS.find(active_color)
		if color_index >= 0 and color_index < storage_color_swatches.size():
			var preview := storage_color_swatches[color_index]
			if is_instance_valid(storage_chest_icon): storage_chest_icon.texture = preview
			if is_instance_valid(storage_chest_icon_shadow): storage_chest_icon_shadow.texture = preview
			if is_instance_valid(storage_color_button):
				storage_color_button.icon = preview
				var popup := storage_color_button.get_popup()
				for i in range(popup.item_count):
					popup.set_item_checked(i, popup.get_item_id(i) == color_index)
				storage_color_button.size = Vector2(46, 24)
		var used := 0
		for i in range(slots.size()):
			_paint_storage_cell(storage_chest_cells[i], slots[i])
			if not slots[i].is_empty(): used += 1
		storage_chest_count.text = "%d / %d slots ocupados" % [used, slots.size()]
	if storage_player_snapshot != inventory:
		storage_player_snapshot = inventory.duplicate(true)
		var used := 0
		for i in range(BACKPACK_COUNT):
			_paint_storage_cell(storage_player_cells[i], inventory[i])
			if not inventory[i].is_empty(): used += 1
		storage_player_count.text = "%d / %d" % [used, BACKPACK_COUNT]

func _make_storage_fade(parent: Control, pos: Vector2, bottom: bool) -> TextureRect:
	var gradient := Gradient.new()
	var transparent := STORAGE_SECTION_BG
	transparent.a = 0.0
	gradient.colors = PackedColorArray([transparent, STORAGE_SECTION_BG] if bottom else [STORAGE_SECTION_BG, transparent])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 2
	texture.height = 32
	texture.fill_from = Vector2.ZERO
	texture.fill_to = Vector2(0, 1)
	var fade := _equip_image(parent, texture, pos, Vector2(STORAGE_GRID_WIDTH, 8))
	fade.stretch_mode = TextureRect.STRETCH_SCALE
	fade.hide()
	return fade

func _update_storage_fades(_value: float = 0.0) -> void:
	if not is_instance_valid(storage_scroll) or not is_instance_valid(storage_fade_top) or not is_instance_valid(storage_fade_bottom): return
	var bar := storage_scroll.get_v_scroll_bar()
	var remaining := maxf(0.0, bar.max_value - bar.page - bar.value)
	storage_fade_top.visible = bar.visible and bar.value > 0.5
	storage_fade_bottom.visible = bar.visible and remaining > 0.5
	storage_fade_top.modulate.a = clampf(bar.value / 8.0, 0.0, 1.0)
	storage_fade_bottom.modulate.a = clampf(remaining / 8.0, 0.0, 1.0)

func _update_storage_tooltip() -> void:
	if dragging or is_instance_valid(storage_menu):
		_hide_tooltip()
		return
	var hovered := get_viewport().gui_get_hovered_control()
	while is_instance_valid(hovered) and not hovered.has_meta("storage_player_index") and not hovered.has_meta("storage_chest_index"):
		hovered = hovered.get_parent() as Control
	var stack: Dictionary = {}
	var source_key := ""
	if is_instance_valid(hovered) and hovered.is_visible_in_tree():
		if hovered.has_meta("storage_player_index"):
			var index := int(hovered.get_meta("storage_player_index"))
			if index >= 0 and index < inventory.size():
				stack = inventory[index]
				source_key = "p%d" % index
		elif hovered.has_meta("storage_chest_index") and is_instance_valid(storage_scroll):
			var local_mouse := storage_scroll.get_global_transform().affine_inverse() * get_global_mouse_position()
			if Rect2(Vector2.ZERO, Vector2(STORAGE_GRID_WIDTH, STORAGE_CHEST_HEIGHT)).has_point(local_mouse):
				var slots: Array = storage_snapshot.get("slots", [])
				var index := int(hovered.get_meta("storage_chest_index"))
				if index >= 0 and index < slots.size():
					stack = slots[index]
					source_key = "c%d" % index
	if stack.is_empty():
		if not storage_tip_key.is_empty(): _hide_tooltip()
		return
	var id := str(stack.get("id", ""))
	var data: Dictionary = item_db.get(id, {})
	if data.is_empty():
		_hide_tooltip()
		return
	var key := source_key + "|" + str(stack)
	if storage_tip_key == key and tooltip.visible: return
	storage_tip_key = key
	_show_full_item_tooltip(stack, data, true, "%d / %d" % [int(stack.get("quantity", 1)), int(data.get("max_stack", 1))])

# V1.3: keep source snapshots until a transaction succeeds.
func _storage_stack(player_slot: bool, index: int) -> Dictionary:
	var slots: Array = inventory if player_slot else storage_snapshot.get("slots", [])
	if index < 0 or index >= slots.size(): return {}
	return slots[index].duplicate(true)

func _storage_feedback(result: Dictionary) -> void:
	var ok := bool(result.get("ok", false))
	if is_instance_valid(storage_hint):
		storage_hint.text = str(result.get("message", "%d item(ns) movimentado(s)" % int(result.get("moved", 0)))) if ok else str(result.get("reason", "Operação indisponível."))
		storage_hint.tooltip_text = storage_hint.text
		storage_hint.add_theme_color_override("font_color", Color("#397431") if ok else Color("#a43f2d"))
	_ui_sound("ui_move" if ok else "ui_invalid")
	if is_storage_open() and not _storage_context_valid(): _set_inventory_visible(false)

func _storage_source_matches(player_slot: bool, index: int, expected: Dictionary) -> bool:
	if not is_storage_open() or get_tree().paused or manager.save_blocked or not _storage_context_valid(): return false
	return not expected.is_empty() and _storage_stack(player_slot, index) == expected

func _storage_transfer(player_slot: bool, index: int, expected: Dictionary, quantity: int) -> void:
	if not _storage_source_matches(player_slot, index, expected):
		_storage_feedback({"ok": false, "reason": "O conteúdo do slot mudou."})
		return
	var result: Dictionary = storage_source.call("chest_transfer", storage_id, self, player_slot, index, quantity)
	_storage_feedback(result)

func _storage_drop(player_slot: bool, index: int, expected: Dictionary, quantity: int) -> void:
	if not _storage_source_matches(player_slot, index, expected):
		_storage_feedback({"ok": false, "reason": "O conteúdo do slot mudou."})
		return
	if player_slot:
		var ok := _drop_inventory_stack(index, quantity)
		if ok: _refresh_all()
		_storage_feedback({"ok": ok, "moved": quantity if ok else 0, "reason": "Sem espaço livre para soltar o item."})
	else:
		var result: Dictionary = storage_source.call("chest_drop", storage_id, self, index, quantity)
		_storage_feedback(result)

func _begin_storage_drag(player_slot: bool, index: int, expected: Dictionary, quantity: int) -> void:
	if not _storage_source_matches(player_slot, index, expected): return
	if quantity <= 0 or quantity > int(expected["quantity"]): return
	storage_drag_player = player_slot
	storage_drag_index = index
	storage_drag_stack = expected.duplicate(true)
	storage_drag_quantity = quantity
	dragging = true
	drag_source = -1
	_hide_tooltip()
	var preview := expected.duplicate(true)
	preview["quantity"] = quantity
	_show_drag_stack(preview)
	_ui_sound("ui_pick")

func _storage_split_half(player_slot: bool, index: int, expected: Dictionary) -> void:
	if not _storage_source_matches(player_slot, index, expected):
		_storage_feedback({"ok": false, "reason": "O conteúdo do slot mudou."})
		return
	var quantity := int(expected.get("quantity", 0))
	if quantity < 2:
		_storage_feedback({"ok": false, "reason": "A pilha é pequena demais para dividir."})
		return
	var half := int(floor(float(quantity) / 2.0))
	if player_slot:
		var before: Array = inventory.duplicate(true)
		manager._split_stack(index)
		if before != inventory:
			_ui_sound("ui_move")
			_refresh_all()
			_storage_context_valid()
		else:
			_storage_feedback({"ok": false, "reason": str(manager.message if not str(manager.message).is_empty() else "Não há espaço livre para dividir a pilha.")})
		return
	var slots: Array = storage_snapshot.get("slots", [])
	var empty_index := -1
	for i in range(slots.size()):
		if i == index:
			continue
		if (slots[i] as Dictionary).is_empty():
			empty_index = i
			break
	if empty_index == -1:
		_storage_feedback({"ok": false, "reason": "Não há espaço livre para dividir a pilha."})
		return
	var result: Dictionary = storage_source.call("chest_move", storage_id, self, false, index, false, empty_index, half)
	_storage_feedback(result)

func _on_storage_slot_input(event: InputEvent, player_slot: bool, index: int) -> void:
	if not is_storage_open() or dragging or get_tree().paused or manager.save_blocked: return
	if not event is InputEventMouseButton or not event.pressed: return
	if event.button_index != MOUSE_BUTTON_LEFT and event.button_index != MOUSE_BUTTON_RIGHT: return
	get_viewport().set_input_as_handled()
	if not _storage_context_valid(): return
	var stack := _storage_stack(player_slot, index)
	if stack.is_empty(): return
	if event.button_index == MOUSE_BUTTON_RIGHT:
		_open_storage_menu(player_slot, index, stack)
	elif event.ctrl_pressed:
		_storage_split_half(player_slot, index, stack)
	elif event.shift_pressed:
		_storage_transfer(player_slot, index, stack, int(stack["quantity"]))
	else:
		_begin_storage_drag(player_slot, index, stack, int(stack["quantity"]))

func _storage_target_at_mouse() -> Dictionary:
	for i in range(BACKPACK_COUNT, SLOT_COUNT):
		if _drop_pointer_inside(slot_panels[i]): return {"player": true, "index": i}
	for i in range(storage_player_cells.size()):
		if _drop_pointer_inside(storage_player_cells[i]): return {"player": true, "index": i}
	if _drop_pointer_inside(storage_scroll):
		var mouse := storage_scroll.get_local_mouse_position()
		if Rect2(Vector2.ZERO, Vector2(STORAGE_GRID_WIDTH, STORAGE_CHEST_HEIGHT)).has_point(mouse):
			for i in range(storage_chest_cells.size()):
				if _drop_pointer_inside(storage_chest_cells[i]): return {"player": false, "index": i}
	return {}

func _finish_storage_drag() -> void:
	var player_slot := storage_drag_player
	var index := storage_drag_index
	var expected := storage_drag_stack.duplicate(true)
	var quantity := storage_drag_quantity
	var target := _storage_target_at_mouse()
	_cancel_drag()
	if not _storage_source_matches(player_slot, index, expected):
		_storage_feedback({"ok": false, "reason": "O conteúdo do slot mudou."})
		return
	if not target.is_empty():
		if bool(target["player"]) == player_slot and int(target["index"]) == index: return
		var result: Dictionary = storage_source.call("chest_move", storage_id, self, player_slot, index, bool(target["player"]), int(target["index"]), quantity)
		_storage_feedback(result)
	elif not _drop_pointer_inside(storage_page) and _outside_inventory_at_mouse():
		_storage_drop(player_slot, index, expected, quantity)

func _storage_input(event: InputEvent) -> void:
	if is_instance_valid(storage_color_button) and storage_color_button.get_popup().visible: return
	if is_instance_valid(storage_title_edit) and storage_title_edit.visible:
		if event is InputEventKey:
			if event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
				_storage_finish_name(false)
				get_viewport().set_input_as_handled()
			# O campo precisa receber as letras, inclusive o atalho I do inventário.
			return
		if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT] and not _drop_pointer_inside(storage_title_edit):
			# Confirma antes de iniciar uma transferência, abrir a paleta ou fechar.
			_storage_finish_name(true)
			if not is_storage_open():
				get_viewport().set_input_as_handled()
				return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if is_instance_valid(storage_menu): _close_storage_menu()
			elif dragging: _cancel_drag()
			else: _set_inventory_visible(false)
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("inventory"):
			_set_inventory_visible(false)
			get_viewport().set_input_as_handled()
			return
	if not event is InputEventMouseButton: return
	if is_instance_valid(storage_menu):
		if event.pressed and (event.button_index == MOUSE_BUTTON_LEFT or event.button_index == MOUSE_BUTTON_RIGHT) and not _drop_pointer_inside(storage_menu):
			_close_storage_menu()
			get_viewport().set_input_as_handled()
		return
	if dragging:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			_cancel_drag()
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if not event.pressed: _finish_storage_drag()
			get_viewport().set_input_as_handled()

func _close_storage_menu() -> void:
	if is_instance_valid(storage_menu):
		storage_menu.hide()
		storage_menu.queue_free()
	storage_menu = null
	storage_amount = null

func _open_storage_menu(player_slot: bool, index: int, stack: Dictionary) -> void:
	_close_storage_menu()
	_hide_tooltip()
	var menu := Panel.new()
	storage_menu = menu
	menu.size = Vector2(220, 190)
	menu.z_index = 90
	menu.mouse_filter = Control.MOUSE_FILTER_STOP
	menu.add_theme_stylebox_override("panel", _panel_style(STORAGE_BG, Color("#9d632e"), 3))
	add_child(menu)
	menu.scale = Vector2.ONE * clampf(storage_page.scale.x, 0.65, 1.25)
	var dims := menu.size * menu.scale
	var mouse := get_global_mouse_position()
	var viewport_size := get_viewport_rect().size
	menu.global_position = Vector2(clampf(mouse.x + 8, 0.0, maxf(0.0, viewport_size.x - dims.x)), clampf(mouse.y + 8, 0.0, maxf(0.0, viewport_size.y - dims.y)))
	var title := _ref_label(menu, str(item_db.get(stack["id"], {}).get("name", stack["id"])), Vector2(10, 6), Vector2(200, 22), 14, true)
	title.clip_text = true
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ref_label(menu, "Quantidade", Vector2(12, 34), Vector2(94, 24), 12)
	storage_amount = SpinBox.new()
	storage_amount.min_value = 1
	storage_amount.max_value = int(stack["quantity"])
	storage_amount.step = 1
	storage_amount.value = int(stack["quantity"])
	storage_amount.position = Vector2(108, 32)
	storage_amount.size = Vector2(100, 28)
	storage_amount.add_theme_font_size_override("font_size", 12)
	menu.add_child(storage_amount)
	var transfer := _craft_control("Transferir", Vector2(10, 68), Vector2(200, 34), menu)
	transfer.pressed.connect(func(): _storage_menu_action("transfer", player_slot, index, stack))
	var split := _craft_control("Mover quantidade", Vector2(10, 107), Vector2(200, 34), menu)
	split.tooltip_text = "Escolha a quantidade e clique no slot de destino. ESC cancela."
	split.pressed.connect(func(): _storage_menu_action("move", player_slot, index, stack))
	var drop := _craft_control("Dropar no chão", Vector2(10, 146), Vector2(200, 34), menu)
	drop.pressed.connect(func(): _storage_menu_action("drop", player_slot, index, stack))

func _storage_menu_action(action: String, player_slot: bool, index: int, stack: Dictionary) -> void:
	if not is_instance_valid(storage_amount): return
	# Commit typed values before reading; focus loss normally applies the value.
	var typed := storage_amount.get_line_edit().text.strip_edges()
	var quantity := clampi(int(typed) if typed.is_valid_int() else int(storage_amount.value), 1, int(stack["quantity"]))
	_close_storage_menu()
	match action:
		"transfer": _storage_transfer(player_slot, index, stack, quantity)
		"move": _begin_storage_drag(player_slot, index, stack, quantity)
		"drop": _storage_drop(player_slot, index, stack, quantity)

# Crafting V1.3: contexto manual ou estação física, com a mesma interface.
func _craft_station_valid() -> bool:
	if craft_station == "manual": return true
	if not is_instance_valid(craft_station_manager): return false
	var context: Dictionary = craft_station_manager.call("station_context", craft_station_id, self)
	return bool(context.get("ok", false)) and str(context.get("station", "")) == craft_station and int(context.get("tier", 0)) == craft_station_tier

func open_crafting_station(source: Node, station_id: String) -> String:
	if inventory_visible or dragging or get_tree().paused or not is_instance_valid(source): return "Não é possível abrir a estação."
	if not source.is_in_group("placed_object_manager"): return "Estação inválida."
	var context: Dictionary = source.call("station_context", station_id, self)
	if not context.get("ok", false): return str(context.get("reason", "Estação indisponível."))
	if str(context["station"]) == "shipping":
		if str(Saves.current.get("id", "")).is_empty(): return "Crie ou carregue um mundo para vender."
		if _fishing_locked_slot() >= 0: return "Termine a pesca primeiro."
		_open_shipping_panel(source, station_id)
		return ""
	if str(context["station"]) == "building_management":
		_open_building_panel(source, station_id)
		return ""
	# V1.5: fabricação instantânea e processamento nas fornalhas.
	if str(context["station"]) not in ["workbench", "smith", "furnace", "carpentry", "cooking"]: return "Interface desta estação em desenvolvimento."
	_set_inventory_visible(true)
	craft_station_manager = source
	craft_station_id = station_id
	craft_station = str(context["station"])
	craft_station_tier = int(context["tier"])
	var data: Dictionary = item_db.get(str(context["item_id"]), {})
	craft_station_name = str(data.get("name", "Estação"))
	craft_recipes = crafting_core.list_recipes(craft_station, craft_station_tier)
	_reset_craft_grid()
	for tab in tab_buttons: tab.hide()
	ref_tab_marker.hide()
	_switch_tab(3)
	craft_search.release_focus()
	return ""

func _close_crafting_station() -> void:
	craft_station_manager = null
	craft_station_id = ""
	craft_station = "manual"
	craft_station_tier = 1
	craft_station_name = ""
	craft_recipes = crafting_core.list_recipes("manual")
	_reset_craft_grid()
	for tab in tab_buttons: tab.show()
	ref_tab_marker.show()

func _reset_craft_grid() -> void:
	craft_selected = -1
	craft_quantity = 1
	furnace_ui_elapsed = 0.0
	furnace_feedback_until = 0
	if is_instance_valid(furnace_panel): furnace_panel.hide()
	craft_scroll.show()
	craft_search.release_focus()
	craft_search.set_block_signals(true)
	craft_search.text = ""
	craft_search.set_block_signals(false)
	craft_filter.set_pressed_no_signal(false)
	var specialized := craft_station != "manual"
	craft_search.visible = specialized
	craft_filter.visible = specialized
	craft_list_bg.visible = specialized
	craft_list_count.visible = specialized
	craft_empty_hint.hide()
	if is_instance_valid(craft_list_fade_top): craft_list_fade_top.visible = false
	if is_instance_valid(craft_list_fade_bottom): craft_list_fade_bottom.visible = false
	craft_scroll.position = Vector2(7, 50) if specialized else Vector2(0, 3)
	craft_scroll.size = Vector2(229, 149) if specialized else Vector2(243, 201)
	_layout_craft_quantity()
	_rebuild_craft_buttons()
	craft_scroll.scroll_vertical = 0
	_update_craft_fades()

# Cooking has up to four ingredients; reserve another row without moving other stations.
func _layout_craft_quantity() -> void:
	var extra := 20.0 if craft_station == "cooking" else 0.0
	craft_materials.size = Vector2(219, 74 if craft_station == "cooking" else 50)
	craft_quantity_caption.position.y = 386.0 + extra
	craft_quantity_bg.position.y = 402.0 + extra
	craft_quantity_label.position.y = 402.0 + extra
	craft_minus.position.y = 402.0 + extra
	craft_plus.position.y = 402.0 + extra
	craft_max_button.position.y = 402.0 + extra
	craft_profession_label.position.y = 455.0 if craft_station == "cooking" else 439.0
	craft_profession_label.size.y = 13.0 if craft_station == "cooking" else 15.0

func _craft_preview(recipe_id: String, batches: int = 1) -> Dictionary:
	if not _craft_station_valid(): return {"ok": false, "reason": "Estação indisponível."}
	if craft_station == "furnace":
		return craft_station_manager.call("furnace_preview", craft_station_id, self, recipe_id, batches)
	return crafting_core.preview_instant(manager, recipe_id, batches, craft_station, craft_station_tier)

func _craft_texture(key: String) -> Texture2D:
	return load(CRAFT_ART + key + ".png") as Texture2D

func _craft_recipe_icon(index: int) -> Texture2D:
	if index < 0 or index >= craft_recipes.size(): return null
	var output_id := str(craft_recipes[index]["output"]["id"])
	if not item_db.has(output_id): return null
	return _item_texture(output_id, item_db[output_id])

func _craft_image(parent: Control, key: String, pos: Vector2, dims: Vector2) -> TextureRect:
	return _equip_image(parent, _craft_texture(key), pos, dims)

# Animate only the artwork; never scale a GridContainer child or its hit box.
func _animate_craft_selection(delta: float) -> void:
	var active := active_tab == 3 and inventory_visible and not get_tree().paused
	var phase := sin(float(Time.get_ticks_msec()) * 0.0035)
	var blend := 1.0 - exp(-14.0 * maxf(delta, 0.0))
	var specialized := craft_station != "manual"
	var base_pos := Vector2(19, 7) if specialized else Vector2(16, 8)
	for i in range(craft_buttons.size()):
		var button := craft_buttons[i]
		var icon := craft_item_images[i]
		var shadow := craft_item_shadows[i]
		var halo := craft_slot_glows[i]
		if not is_instance_valid(button) or not is_instance_valid(icon) or not is_instance_valid(shadow) or not is_instance_valid(halo):
			continue
		var visible_tile := active and button.is_visible_in_tree()
		var selected := visible_tile and i == craft_selected
		var hovered := visible_tile and button.is_hovered()
		var target_pos := base_pos + Vector2(0, -3.0 if hovered else 0.0)
		var target_scale := Vector2.ONE * (1.035 + 0.035 * phase if selected else 1.0)
		icon.pivot_offset = icon.size * 0.5
		shadow.pivot_offset = shadow.size * 0.5
		if visible_tile:
			icon.position = icon.position.lerp(target_pos, blend)
			icon.scale = icon.scale.lerp(target_scale, blend)
			shadow.position = shadow.position.lerp(target_pos + Vector2(2, 2), blend)
			shadow.scale = shadow.scale.lerp(target_scale, blend)
		else:
			icon.position = base_pos
			icon.scale = Vector2.ONE
			shadow.position = base_pos + Vector2(2, 2)
			shadow.scale = Vector2.ONE
		halo.visible = selected
		halo.modulate.a = 0.88 + 0.10 * phase if selected else 0.0

func _craft_grid_label(recipe: Dictionary) -> String:
	var name := str(recipe.get("name", ""))
	# Mantém ferramenta e material em linhas fixas, sem alterar a pesquisa pelo nome completo.
	if str(recipe.get("station", "")) == "smith":
		var separator := name.find(" de ")
		if separator >= 0:
			return name.substr(0, separator + 3) + "\n" + name.substr(separator + 4)
	match name:
		"Bancada de trabalho": return "Bancada\nde trabalho"
		"Caminho de pedra": return "Caminho\nde pedra"
		"Vaso decorativo de madeira": return "Vaso de\nmadeira"
		"Suco de carambola": return "Suco de\ncarambola"
		"Vitamina de banana": return "Vitamina\nde banana"
		"Maçã caramelizada": return "Maçã\ncarameliz."
		"Ensopado de carne": return "Ensopado\nde carne"
		"Feijão temperado": return "Feijão\ntemperado"
		_: return name

# A ordem visual muda; os índices originais das receitas e os sinais não mudam.
func _craft_has_materials(recipe_id: String) -> bool:
	var cost := crafting_core.get_cost(recipe_id, 1)
	if cost.is_empty(): return false
	for id in cost:
		if _craft_count(str(id)) < int(cost[id]): return false
	return true

func _refresh_crafting_grid() -> void:
	if not is_instance_valid(craft_grid): return
	var ready: Array[int] = []
	var missing: Array[int] = []
	var locked: Array[int] = []
	var query := craft_search.text.strip_edges().to_lower()
	var visible_count := 0
	var available_count := 0
	for i in range(craft_buttons.size()):
		var recipe: Dictionary = craft_recipes[i]
		var unlocked := crafting_core.is_unlocked(recipe)
		var available := unlocked and bool(_craft_preview(str(recipe["id"])).get("ok", false))
		var lock_label := craft_buttons[i].get_node("ProfessionLock") as Label
		lock_label.visible = not unlocked
		lock_label.text = "Nv. %d" % int(recipe["unlock"].get("level", 1)) if recipe["unlock"].get("type") == "skill" else "Bloq."

		var matches := craft_station == "manual" or query.is_empty() or str(recipe["name"]).to_lower().contains(query)
		var show_recipe := matches and (craft_station == "manual" or not craft_filter.button_pressed or available)
		craft_buttons[i].visible = show_recipe
		if show_recipe: visible_count += 1
		if matches and available: available_count += 1
		if available:
			ready.append(i)
		elif not unlocked:
			locked.append(i)
		else:
			missing.append(i)
		craft_slot_images[i].material = null if available else craft_gray_material
		craft_item_images[i].material = null if available else craft_gray_material
		craft_name_labels[i].add_theme_color_override("font_color", Color("#532b16") if available else Color("#81776a"))
		# No exported font is required; labels inherit the inventory theme.
		craft_name_labels[i].remove_theme_font_override("font")
	if craft_station != "manual":
		craft_list_count.text = "%d/%d receitas  •  %d disponíveis" % [visible_count, craft_recipes.size(), available_count]
		craft_empty_hint.visible = visible_count == 0
		if not query.is_empty():
			craft_empty_hint.text = "Nenhuma receita encontrada.\nAltere ou limpe a busca."
		elif craft_filter.button_pressed:
			craft_empty_hint.text = "Nenhuma receita disponível.\nDesative o filtro para ver todas."
		else:
			craft_empty_hint.text = "Nenhuma receita nesta estação."
	# Partição estável: preserva a ordem original dentro de cada grupo.
	ready.append_array(missing)
	ready.append_array(locked)
	for pos in range(ready.size()):
		var button := craft_buttons[ready[pos]]
		if button.get_index() != pos:
			craft_grid.move_child(button, pos)
	_update_craft_fades()

func _update_craft_fades(_value: float = 0.0) -> void:
	if not is_instance_valid(craft_list_fade_top) or not is_instance_valid(craft_list_fade_bottom) or not is_instance_valid(craft_scroll):
		return
	var bar := craft_scroll.get_v_scroll_bar()
	var remaining := maxf(0.0, bar.max_value - bar.page - bar.value)
	var specialized := craft_station != "manual"
	craft_list_fade_top.visible = specialized and bar.value > 0.5
	craft_list_fade_bottom.visible = specialized and remaining > 0.5
	craft_list_fade_top.modulate.a = clampf(bar.value / 18.0, 0.0, 0.90)
	craft_list_fade_bottom.modulate.a = clampf(remaining / 18.0, 0.0, 0.90)

func _build_crafting_page() -> void:
	ref_craft = Control.new()
	ref_craft.mouse_filter = Control.MOUSE_FILTER_IGNORE
	other_page.add_child(ref_craft)
	ref_craft.size = Vector2(243, 550)
	# Moldura discreta da lista, sem alterar os sprites originais do inventário.
	craft_list_bg = Panel.new()
	craft_list_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var craft_list_style := StyleBoxFlat.new()
	craft_list_style.bg_color = Color("#f8d49e")
	craft_list_style.border_color = Color("#c28e54")
	craft_list_style.set_border_width_all(1)
	craft_list_style.set_corner_radius_all(5)
	craft_list_style.anti_aliasing = true
	craft_list_style.anti_aliasing_size = 1.0
	craft_list_bg.add_theme_stylebox_override("panel", craft_list_style)
	ref_craft.add_child(craft_list_bg)
	craft_list_bg.position = Vector2(0, 43)
	craft_list_bg.size = Vector2(243, 161)
	craft_list_bg.hide()
	var scroll := ScrollContainer.new()
	craft_scroll = scroll
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	ref_craft.add_child(scroll)
	scroll.position = Vector2(0, 3)
	scroll.size = Vector2(243, 201)
	var bar := scroll.get_v_scroll_bar()
	bar.custom_minimum_size.x = 8
	bar.add_theme_stylebox_override("scroll", _scroll_style(Color("#d6a16c"), Color("#b77c44")))
	bar.add_theme_stylebox_override("grabber", _scroll_style(Color("#edbd84"), Color("#ad713c")))
	bar.value_changed.connect(_update_craft_fades)
	bar.changed.connect(_update_craft_fades)
	craft_list_fade_top = _craft_image(ref_craft, "list_fade_top", Vector2(7, 50), Vector2(221, 12))
	craft_list_fade_bottom = _craft_image(ref_craft, "list_fade_bottom", Vector2(7, 187), Vector2(221, 12))
	craft_list_fade_top.stretch_mode = TextureRect.STRETCH_SCALE
	craft_list_fade_bottom.stretch_mode = TextureRect.STRETCH_SCALE
	craft_list_fade_top.hide()
	craft_list_fade_bottom.hide()
	craft_grid = GridContainer.new()
	craft_grid.columns = 3
	craft_grid.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	craft_grid.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	craft_grid.add_theme_constant_override("h_separation", 4)
	craft_grid.add_theme_constant_override("v_separation", 4)
	scroll.add_child(craft_grid)
	var gray_shader := Shader.new()
	gray_shader.code = """shader_type canvas_item;
void fragment() {
    float gray = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114));
    COLOR = vec4(mix(COLOR.rgb, vec3(gray), 0.85), COLOR.a * 0.82);
}
"""
	craft_gray_material = ShaderMaterial.new()
	craft_gray_material.shader = gray_shader
	craft_search = LineEdit.new()
	craft_search.placeholder_text = "Buscar receita..."
	craft_search.clear_button_enabled = true
	craft_search.add_theme_font_size_override("font_size", 11)
	var search_style := _ref_style("crafting/quantity_well", 6).duplicate() as StyleBoxTexture
	search_style.set_content_margin(SIDE_LEFT, 6)
	search_style.set_content_margin(SIDE_RIGHT, 6)
	craft_search.add_theme_stylebox_override("normal", search_style)
	craft_search.add_theme_stylebox_override("focus", search_style)
	craft_search.add_theme_color_override("font_color", Color("#532b16"))
	craft_search.add_theme_color_override("font_placeholder_color", Color("#876848"))
	craft_search.add_theme_color_override("caret_color", Color("#532b16"))
	ref_craft.add_child(craft_search)
	craft_search.position = Vector2(2, 2)
	craft_search.size = Vector2(138, 24)
	craft_search.hide()
	craft_search.text_changed.connect(func(_value: String):
		craft_scroll.scroll_vertical = 0
		_refresh_crafting()
	)
	craft_filter = CheckButton.new()
	craft_filter.text = "Disponíveis"
	craft_filter.add_theme_font_size_override("font_size", 10)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		craft_filter.add_theme_color_override(state, Color("#532b16"))
	craft_filter.focus_mode = Control.FOCUS_NONE
	ref_craft.add_child(craft_filter)
	craft_filter.position = Vector2(143, 2)
	craft_filter.size = Vector2(100, 24)
	craft_filter.hide()
	craft_filter.toggled.connect(func(_value: bool):
		craft_scroll.scroll_vertical = 0
		_refresh_crafting()
	)
	craft_list_count = _ref_label(ref_craft, "", Vector2(3, 27), Vector2(237, 15), 10, true)
	craft_list_count.add_theme_color_override("font_color", Color("#795331"))
	craft_list_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	craft_list_count.hide()
	craft_empty_hint = _ref_label(ref_craft, "", Vector2(12, 75), Vector2(219, 94), 12)
	craft_empty_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	craft_empty_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	craft_empty_hint.add_theme_color_override("font_color", Color("#876848"))
	craft_empty_hint.hide()
	_rebuild_craft_buttons()
	_craft_image(ref_craft, "divider", Vector2(3, 207), Vector2(237, 15))
	var detail := _craft_image(ref_craft, "detail_clean", Vector2(0, 225), Vector2(243, 237))
	detail.stretch_mode = TextureRect.STRETCH_SCALE
	detail.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	craft_icon = _equip_image(ref_craft, _craft_recipe_icon(0), Vector2(12, 235), Vector2(45, 45))
	ItemShadow.sync(craft_icon)
	craft_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	craft_icon.mouse_filter = Control.MOUSE_FILTER_PASS
	craft_icon.set_meta("craft_tip_id", "")
	craft_title = _ref_label(ref_craft, "", Vector2(62, 230), Vector2(170, 48), 16, true)
	craft_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	craft_result_label = _ref_label(ref_craft, "", Vector2(12, 281), Vector2(219, 23), 13, true)
	_ref_label(ref_craft, "Materiais:", Vector2(12, 306), Vector2(219, 22), 15, true)
	craft_materials = VBoxContainer.new()
	craft_materials.position = Vector2(12, 330)
	craft_materials.size = Vector2(219, 50)
	craft_materials.add_theme_constant_override("separation", 1)
	ref_craft.add_child(craft_materials)
	craft_quantity_caption = _ref_label(ref_craft, "Quantidade", Vector2(12, 386), Vector2(219, 16), 12, true)
	craft_quantity_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	craft_quantity_bg = Panel.new()
	craft_quantity_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	craft_quantity_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	craft_quantity_bg.add_theme_stylebox_override("panel", _ref_style("crafting/quantity_well", 6))
	ref_craft.add_child(craft_quantity_bg)
	craft_quantity_bg.position = Vector2(51, 402)
	craft_quantity_bg.size = Vector2(60, 32)
	craft_minus = _craft_control("−", Vector2(12, 402), Vector2(35, 32))
	craft_minus.pressed.connect(_change_craft_quantity.bind(-1))
	craft_quantity_label = _ref_label(ref_craft, "1", Vector2(51, 402), Vector2(60, 32), 16, true)
	craft_quantity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	craft_plus = _craft_control("+", Vector2(115, 402), Vector2(35, 32))
	craft_plus.pressed.connect(_change_craft_quantity.bind(1))
	craft_max_button = _craft_control("MAX", Vector2(154, 402), Vector2(77, 32))
	craft_max_button.pressed.connect(_set_craft_max)
	craft_create = _craft_control("Fabricar", Vector2(47, 468), Vector2(149, 38))
	craft_create.pressed.connect(_craft_manual)
	craft_note = _ref_label(ref_craft, "", Vector2(8, 507), Vector2(227, 40), 12)
	craft_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	craft_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	craft_profession_label = _ref_label(ref_craft, "", Vector2(5, 439), Vector2(233, 15), 11, true)
	craft_profession_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	craft_profession_label.clip_text = true
	craft_profession_label.add_theme_color_override("font_color", Color("#397431"))
	_build_furnace_panel()
	ref_craft.hide()

func _rebuild_craft_buttons() -> void:
	for child in craft_grid.get_children():
		craft_grid.remove_child(child)
		child.queue_free()
	craft_buttons.clear()
	craft_slot_images.clear()
	craft_item_images.clear()
	craft_item_shadows.clear()
	craft_slot_glows.clear()
	craft_name_labels.clear()
	for i in range(craft_recipes.size()):
		var recipe: Dictionary = craft_recipes[i]
		var button := Button.new()
		var specialized := craft_station != "manual"
		button.custom_minimum_size = Vector2(70, 74) if specialized else Vector2(74, 96)
		button.clip_contents = true
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_filter = Control.MOUSE_FILTER_PASS
		button.set_meta("craft_tip_id", str(recipe["output"]["id"]))
		button.set_meta("craft_tip_quantity", "%d un./receita" % int(recipe["output"]["quantity"]))
		# Selection and hover are conveyed by artwork only, not a rectangular card.
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		craft_grid.add_child(button)
		craft_buttons.append(button)
		var slot_pos := Vector2(14, 2) if specialized else Vector2(10, 2)
		var slot_size := Vector2(42, 42) if specialized else Vector2(54, 54)
		var slot := _craft_image(button, "slot", slot_pos, slot_size)
		var glow := _craft_image(button, "slot_glow", slot_pos - Vector2(4, 4), slot_size + Vector2(8, 8))
		glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		glow.stretch_mode = TextureRect.STRETCH_SCALE
		glow.visible = false
		var icon_pos := Vector2(19, 7) if specialized else Vector2(16, 8)
		var icon_size := Vector2(32, 32) if specialized else Vector2(42, 42)
		var shadow := _icon_shadow(button, _craft_recipe_icon(i), icon_pos, icon_size, Vector2(2, 2), 0.20)
		var icon := _equip_image(button, _craft_recipe_icon(i), icon_pos, icon_size)
		slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		craft_slot_images.append(slot)
		craft_item_images.append(icon)
		craft_item_shadows.append(shadow)
		craft_slot_glows.append(glow)
		if icon.texture == null:
			var placeholder := _ref_label(button, "?", slot.position, slot.size, 24, true)
			placeholder.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		# Primeiro configura a quebra de linha e o tamanho da fonte, depois fixa o retângulo.
		var label_pos := Vector2(1, 46) if specialized else Vector2(1, 60)
		var label_dims := Vector2(68, 28) if specialized else Vector2(72, 34)
		var label := _ref_label(button, "", label_pos, label_dims, 10)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_constant_override("line_spacing", 0)
		label.clip_text = true
		label.max_lines_visible = 2
		label.text = _craft_grid_label(recipe)
		label.position = label_pos
		label.size = label_dims
		craft_name_labels.append(label)
		var lock_label := _ref_label(button, "", Vector2(0, 28 if specialized else 40), Vector2(70, 15), 10, true)
		lock_label.name = "ProfessionLock"
		lock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lock_label.add_theme_color_override("font_color", Color("#fff0d6"))
		lock_label.add_theme_color_override("font_outline_color", Color("#503623"))
		lock_label.add_theme_constant_override("outline_size", 4)
		lock_label.hide()
		button.pressed.connect(_select_crafting.bind(i))

func _craft_control(label: String, pos: Vector2, dims: Vector2, parent: Control = null) -> Button:
	var button := Button.new()
	button.text = label
	button.focus_mode = Control.FOCUS_NONE
	button.position = pos
	button.size = dims
	button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_font_override("font", game_bold_font)
	for state in ["normal", "hover", "pressed", "disabled"]:
		button.add_theme_stylebox_override(state, _ref_style("crafting/button_" + state, 6))
	button.add_theme_color_override("font_color", Color("#572c15"))
	button.add_theme_color_override("font_hover_color", Color("#572c15"))
	button.add_theme_color_override("font_pressed_color", Color("#572c15"))
	button.add_theme_color_override("font_disabled_color", Color("#856b50"))
	var destination: Control = ref_craft if parent == null else parent
	destination.add_child(button)
	return button

func _select_crafting(index: int) -> void:
	if index < 0 or index >= craft_recipes.size(): return
	if index != craft_selected: _ui_sound("ui_slot")
	craft_selected = index
	craft_quantity = 1
	_refresh_crafting()

func _change_craft_quantity(delta: int) -> void:
	craft_quantity = clampi(craft_quantity + delta, 1, maxi(1, craft_max))
	_refresh_crafting()

func _set_craft_max() -> void:
	craft_quantity = maxi(1, craft_max)
	_refresh_crafting()

func _craft_count(material_id: String) -> int:
	var total := 0
	for stack in inventory:
		if str(stack.get("id", "")) == material_id:
			total += int(stack.get("quantity", 0))
	return total

func _clear_craft_detail(message: String) -> void:
	craft_selected = -1
	craft_max = 0
	craft_quantity = 1
	craft_title.text = "Nenhuma receita"
	craft_icon.texture = null
	ItemShadow.sync(craft_icon)
	craft_icon.set_meta("craft_tip_id", "")
	craft_result_label.text = ""
	craft_profession_label.text = ""
	craft_quantity_label.text = "—"
	craft_note.text = message
	craft_note.add_theme_color_override("font_color", Color("#876848"))
	craft_create.tooltip_text = message
	craft_create.disabled = true
	craft_minus.disabled = true
	craft_plus.disabled = true
	craft_max_button.disabled = true
	for child in craft_materials.get_children():
		craft_materials.remove_child(child)
		child.queue_free()

func _refresh_crafting() -> void:
	if not is_instance_valid(craft_title): return
	if _refresh_furnace_panel(): return
	_refresh_crafting_grid()
	if craft_recipes.is_empty():
		_clear_craft_detail(crafting_core.last_error if not crafting_core.last_error.is_empty() else "Nenhuma receita disponível.")
		return
	if craft_selected < 0 or craft_selected >= craft_buttons.size() or not craft_buttons[craft_selected].visible:
		var first := -1
		for child in craft_grid.get_children():
			if child is Button and child.visible:
				first = craft_buttons.find(child as Button)
				if first >= 0: break
		if first < 0:
			_clear_craft_detail("Nenhuma receita corresponde ao filtro.")
			return
		craft_selected = first
		craft_quantity = 1
	var recipe: Dictionary = craft_recipes[craft_selected]
	var recipe_id := str(recipe["id"])
	if craft_station == "furnace":
		craft_max = int(_craft_preview(recipe_id).get("max", 0))
	else:
		craft_max = crafting_core.max_instant_batches(manager, recipe_id, craft_station, craft_station_tier) if _craft_station_valid() else 0
	craft_quantity = clampi(craft_quantity, 1, maxi(1, craft_max))
	var preview := _craft_preview(recipe_id, craft_quantity)
	craft_title.text = str(recipe["name"])
	craft_icon.texture = _craft_recipe_icon(craft_selected)
	ItemShadow.sync(craft_icon)
	craft_quantity_label.text = str(craft_quantity)
	var total_result := int(recipe["output"]["quantity"]) * craft_quantity
	craft_icon.set_meta("craft_tip_id", str(recipe["output"]["id"]))
	craft_icon.set_meta("craft_tip_quantity", "%d un." % total_result)
	craft_result_label.text = "Resultado: %d un." % total_result
	var profession := str(recipe["skill"])
	var progress := Professions.status(profession)
	var expected := mini(int(recipe["xp"]) * craft_quantity, Professions.MAX_XP - int(progress["total"]))
	craft_profession_label.text = "%s Nv. %d  •  +%d XP" % [Professions.NAMES[profession], int(progress["level"]), expected] if int(progress["level"]) < Professions.MAX_LEVEL else "%s Nv. 20 • MAX" % Professions.NAMES[profession]
	craft_profession_label.tooltip_text = "%d / %d XP para o próximo nível" % [int(progress["xp"]), int(progress["needed"])] if int(progress["needed"]) > 0 else "Nível máximo"
	craft_profession_label.mouse_filter = Control.MOUSE_FILTER_PASS
	craft_create.text = "Iniciar produção" if craft_station == "furnace" else "Fabricar"
	if craft_station == "furnace":
		var duration := crafting_core.duration_per_unit(recipe_id, craft_station_tier)
		craft_result_label.text = "%d barra(s)  •  %s/un." % [total_result, _furnace_format_time(duration)]
	craft_minus.disabled = craft_quantity <= 1
	craft_plus.disabled = craft_quantity >= craft_max
	craft_max_button.disabled = craft_max <= 0 or craft_quantity == craft_max
	craft_create.disabled = not preview.get("ok", false)
	craft_note.text = "Disponível para fabricação" if preview.get("ok", false) else str(preview.get("reason", "Indisponível"))
	if not preview.get("ok", false) and not crafting_core.is_unlocked(recipe):
		craft_note.text = Professions.requirement(recipe)
	craft_note.add_theme_color_override("font_color", Color("#397431") if preview.get("ok", false) else Color("#8a2c23"))
	if craft_station == "furnace" and preview.get("ok", false):
		craft_note.text = "Tempo total: %s (real)" % _furnace_format_time(crafting_core.duration_per_unit(recipe_id, craft_station_tier) * craft_quantity)
	craft_create.tooltip_text = craft_note.text
	# The selected recipe remains highlighted even if its materials are missing.
	for i in range(craft_buttons.size()):
		var is_selected := i == craft_selected
		craft_slot_glows[i].visible = is_selected and craft_buttons[i].visible
		craft_slot_glows[i].modulate.a = 0.88 if is_selected else 0.0
		if is_selected and game_bold_font != null:
			craft_name_labels[i].add_theme_font_override("font", game_bold_font)
		else:
			craft_name_labels[i].remove_theme_font_override("font")
	for child in craft_materials.get_children():
		craft_materials.remove_child(child)
		child.queue_free()
	var costs := crafting_core.get_cost(recipe_id, craft_quantity)
	for key in costs:
		var id := str(key)
		var data: Dictionary = item_db.get(id, {})
		var material := str(data.get("name", id))
		var needed := int(costs[id])
		var have := _craft_count(id)
		var row := HBoxContainer.new()
		var row_height := 17 if craft_station != "manual" else 24
		row.custom_minimum_size.y = row_height
		row.mouse_filter = Control.MOUSE_FILTER_PASS
		row.set_meta("craft_tip_id", id)
		row.set_meta("craft_tip_quantity", "%d/%d" % [have, needed])
		row.add_theme_constant_override("separation", 4)
		craft_materials.add_child(row)
		if not data.is_empty():
			var icon_dims := Vector2(17, 17) if craft_station != "manual" else Vector2(20, 20)
			var tex := _item_texture(id, data)
			var icon := _equip_image(row, tex, Vector2.ZERO, icon_dims)
			icon.custom_minimum_size = icon_dims
			icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ItemShadow.sync(icon, Vector2(1, 1), 0.18)
		var name_label := _ref_label(row, material, Vector2.ZERO, Vector2.ZERO, 11 if craft_station != "manual" else 13)
		name_label.custom_minimum_size.y = row_height
		name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var count := _ref_label(row, "%d/%d" % [have, needed], Vector2.ZERO, Vector2.ZERO, 11 if craft_station != "manual" else 14, true)
		count.custom_minimum_size = Vector2(65 if craft_station != "manual" else 75, row_height)
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		count.add_theme_color_override("font_color", Color("#397431") if have >= needed else Color("#b4382d"))

func _craft_manual() -> void:
	if not inventory_visible or active_tab != 3 or dragging or get_tree().paused or craft_recipes.is_empty(): return
	if craft_selected < 0 or craft_selected >= craft_buttons.size() or not craft_buttons[craft_selected].visible: return
	var recipe: Dictionary = craft_recipes[craft_selected]
	if not _craft_station_valid():
		_set_inventory_visible(false)
		return
	if craft_station == "furnace":
		_furnace_action("start", str(recipe["id"]))
		return
	# Captura o custo antes de fabricar: somente o sucesso dispara o efeito.
	var visual_cost: Dictionary = crafting_core.get_cost(str(recipe["id"]), craft_quantity)
	var result := crafting_core.craft_instant(manager, str(recipe["id"]), craft_quantity, craft_station, craft_station_tier)
	if not result.get("ok", false):
		_refresh_crafting()
		craft_note.text = str(result.get("reason", "Não foi possível fabricar."))
		_ui_sound("ui_invalid")
		return
	if craft_station != "manual" and is_instance_valid(craft_station_manager) and craft_station_manager.has_method("pulse_station_visual"):
		craft_station_manager.call("pulse_station_visual", craft_station_id, self, visual_cost)
	craft_quantity = 1
	_refresh_all()
	craft_note.text = "Fabricado: %d un. — %s" % [int(result["output_count"]), str(recipe["name"])]
	craft_note.add_theme_color_override("font_color", Color("#397431"))
	_ui_sound("ui_confirm")

# V1.5: painel de processamento compartilhado pelos dois níveis.
func _furnace_label(parent: Control, value: String, pos: Vector2, dims: Vector2, fs: int, bold: bool = false) -> Label:
	var label := _ref_label(parent, value, pos, dims, fs, bold)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _build_furnace_panel() -> void:
	furnace_panel = Panel.new()
	furnace_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var background := _panel_style(Color("#f8d49e"), Color("#c28e54"), 1)
	background.set_corner_radius_all(5)
	furnace_panel.add_theme_stylebox_override("panel", background)
	ref_craft.add_child(furnace_panel)
	furnace_panel.position = Vector2(0, 0)
	furnace_panel.size = Vector2(243, 548)
	_furnace_label(furnace_panel, "PROCESSAMENTO", Vector2(8, 4), Vector2(227, 22), 16, true)
	furnace_profession_label = _furnace_label(furnace_panel, "", Vector2(8, 26), Vector2(227, 14), 10, true)
	_craft_image(furnace_panel, "divider", Vector2(3, 40), Vector2(237, 15))
	var slot := _craft_image(furnace_panel, "slot", Vector2(84, 62), Vector2(75, 75))
	slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	furnace_output_icon = _equip_image(furnace_panel, null, Vector2(94, 72), Vector2(55, 55))
	furnace_output_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	furnace_output_icon.mouse_filter = Control.MOUSE_FILTER_PASS
	furnace_output_icon.set_meta("craft_tip_id", "")
	furnace_title = _furnace_label(furnace_panel, "", Vector2(8, 144), Vector2(227, 35), 17, true)
	furnace_status_label = _furnace_label(furnace_panel, "", Vector2(8, 182), Vector2(227, 27), 13, true)
	furnace_progress = ProgressBar.new()
	furnace_progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	furnace_progress.max_value = 100
	furnace_progress.show_percentage = true
	furnace_progress.add_theme_stylebox_override("background", _panel_style(Color("#d1a06a"), Color("#9b6234"), 2))
	furnace_progress.add_theme_stylebox_override("fill", _panel_style(Color("#e6a23e"), Color("#b6752b"), 1))
	furnace_progress.add_theme_color_override("font_color", Color("#532b16"))
	furnace_progress.add_theme_font_size_override("font_size", 11)
	furnace_panel.add_child(furnace_progress)
	furnace_progress.position = Vector2(14, 215)
	furnace_progress.size = Vector2(215, 22)
	furnace_time = _furnace_label(furnace_panel, "", Vector2(8, 244), Vector2(227, 42), 12)
	furnace_reserved = _furnace_label(furnace_panel, "", Vector2(8, 290), Vector2(227, 48), 11)
	_craft_image(furnace_panel, "divider", Vector2(3, 341), Vector2(237, 15))
	furnace_ready_label = _furnace_label(furnace_panel, "", Vector2(8, 362), Vector2(227, 30), 15, true)
	furnace_ready_label.add_theme_color_override("font_color", Color("#397431"))
	furnace_collect_button = _craft_control("Recolher barras", Vector2(20, 399), Vector2(203, 36), furnace_panel)
	furnace_collect_button.pressed.connect(func(): _furnace_action("collect"))
	furnace_cancel_button = _craft_control("Cancelar próximas", Vector2(20, 441), Vector2(203, 34), furnace_panel)
	furnace_cancel_button.tooltip_text = "A unidade atual termina; os ingredientes das demais são devolvidos."
	furnace_cancel_button.pressed.connect(func(): _furnace_action("cancel"))
	furnace_message = _furnace_label(furnace_panel, "", Vector2(8, 480), Vector2(227, 61), 11)
	furnace_panel.hide()

func _furnace_format_time(seconds: float) -> String:
	var total := maxi(0, ceili(seconds))
	if total < 60: return "%d s" % total
	return "%d min %02d s" % [floori(float(total) / 60.0), total % 60]

func _refresh_furnace_panel() -> bool:
	if not is_instance_valid(furnace_panel): return false
	if craft_station != "furnace" or not _craft_station_valid():
		furnace_panel.hide()
		return false
	var profession := Professions.status("metalurgia")
	furnace_profession_label.text = "Metalurgia Nv. %d • %d/%d XP" % [int(profession["level"]), int(profession["xp"]), int(profession["needed"])] if int(profession["needed"]) > 0 else "Metalurgia Nv. 20 • MAX"
	var status: Dictionary = craft_station_manager.call("furnace_status", craft_station_id, self)
	var state: Dictionary = status.get("state", {})
	if status.get("ok", false) and state.is_empty():
		furnace_panel.hide()
		craft_scroll.show()
		craft_search.show()
		craft_filter.show()
		return false
	furnace_panel.show()
	craft_scroll.hide()
	craft_search.hide()
	craft_filter.hide()
	craft_list_fade_top.hide()
	craft_list_fade_bottom.hide()
	if not status.get("ok", false):
		furnace_title.text = "Produção indisponível"
		furnace_message.text = str(status.get("reason", "Dados preservados."))
		furnace_collect_button.disabled = true
		furnace_cancel_button.disabled = true
		furnace_output_icon.texture = null
		ItemShadow.sync(furnace_output_icon)
		furnace_output_icon.set_meta("craft_tip_id", "")
		furnace_status_label.text = ""
		furnace_progress.value = 0
		furnace_time.text = ""
		furnace_ready_label.text = ""
		furnace_reserved.text = ""
		return true
	var output_id := str(state["output_id"])
	var data: Dictionary = item_db.get(output_id, {})
	furnace_output_icon.texture = _item_texture(output_id, data)
	ItemShadow.sync(furnace_output_icon)
	furnace_title.text = str(data.get("name", output_id))
	var pending := int(state["pending"])
	var remaining := float(state["remaining"])
	var completed := int(state["completed"])
	var total := int(state["total"])
	var ready := int(state["ready"])
	furnace_output_icon.set_meta("craft_tip_id", output_id)
	furnace_output_icon.set_meta("craft_tip_quantity", "%d prontas" % ready)
	var duration := int(state["duration"])
	furnace_status_label.text = "Unidade %d de %d" % [completed + 1, total] if pending > 0 else "Produção concluída"
	furnace_progress.value = 100.0 * float(duration - remaining) / float(duration) if pending > 0 else 100.0
	furnace_time.text = "Restam %s nesta unidade\n%s até concluir o pedido" % [_furnace_format_time(remaining), _furnace_format_time(remaining + maxi(0, pending - 1) * duration)] if pending > 0 else "Todas as unidades foram processadas."
	var reserved := PackedStringArray()
	for key in state["unit_cost"]:
		var material: Dictionary = item_db.get(key, {})
		reserved.append("%d × %s" % [int(state["unit_cost"][key]) * pending, str(material.get("name", key))])
	furnace_reserved.text = "Em processamento / reserva:\n" + ", ".join(reserved) if pending > 0 else "Sem materiais pendentes."
	furnace_ready_label.text = "%d barra(s) para recolher" % ready
	furnace_collect_button.disabled = ready == 0
	furnace_cancel_button.disabled = pending <= 1
	if Time.get_ticks_msec() >= furnace_feedback_until:
		furnace_message.text = "Produção em tempo real, mesmo com a janela aberta." if pending > 0 else "Recolha as barras para iniciar outro pedido."
		furnace_message.add_theme_color_override("font_color", Color("#795331"))
	return true

func _furnace_action(action: String, recipe_id: String = "") -> void:
	if not inventory_visible or active_tab != 3 or dragging or get_tree().paused or craft_station != "furnace" or not _craft_station_valid(): return
	var result: Dictionary
	match action:
		"start": result = craft_station_manager.call("furnace_start", craft_station_id, self, recipe_id, craft_quantity)
		"collect": result = craft_station_manager.call("furnace_collect", craft_station_id, self)
		"cancel": result = craft_station_manager.call("furnace_cancel", craft_station_id, self)
		_: return
	var ok := bool(result.get("ok", false))
	if ok:
		craft_quantity = 1
		_refresh_all()
	else:
		_refresh_crafting()
	furnace_feedback_until = Time.get_ticks_msec() + 2500
	var target := furnace_message if furnace_panel.visible else craft_note
	target.text = str(result.get("reason", "Operação indisponível."))
	target.add_theme_color_override("font_color", Color("#397431") if ok else Color("#8a2c23"))
	_ui_sound("ui_confirm" if ok else "ui_invalid")

# V7.9: visual skill tree only. No stat changes, unlocking or save writes.
const SKILL_CATEGORIES := ["Fazenda", "Combate", "Mineração", "Pesca"]
const SKILL_CATEGORY_ICONS := ["farm", "combat", "mining", "fishing"]
# Each row after the root has three independent branches; values are provisional.
const SKILL_TREES := [
	[["Básico", "Introdução ao cultivo.", 1, "basic"], ["Mestre da Colheita", "+15% velocidade ao regar e colher.", 3, "harvest"], ["Fertilizante", "Melhora a eficiência dos fertilizantes.", 3, "fertilizer"], ["Irrigação", "Melhora a eficiência da irrigação.", 3, "irrigation"], ["Cultivo avançado", "Melhora o rendimento das culturas.", 4, "farm"], ["Solo fértil", "Favorece colheitas de qualidade.", 4, "fertilizer"], ["Economia de água", "Reduz o consumo de água.", 4, "basic"], ["Colheita abundante", "Chance de produção adicional.", 5, "harvest"], ["Terra rica", "Aumenta o potencial do solo.", 5, "fertilizer"], ["Irrigação mestre", "Aprimora a irrigação automática.", 5, "irrigation"]],
	[["Básico", "Introdução ao combate.", 1, "combat"], ["Espadachim", "Aprimora ataques de espada.", 3, "combat"], ["Guardião", "Aprimora a defesa.", 3, "combat"], ["Agilidade", "Melhora a mobilidade.", 3, "combat"], ["Golpe forte", "Aprimora golpes pesados.", 4, "combat"], ["Resistência", "Melhora a resistência em combate.", 4, "combat"], ["Esquiva", "Melhora a capacidade de esquiva.", 4, "combat"], ["Mestre da espada", "Especialização ofensiva.", 5, "combat"], ["Fortaleza", "Especialização defensiva.", 5, "combat"], ["Reflexos", "Especialização em mobilidade.", 5, "combat"]],
	[["Básico", "Introdução à mineração.", 1, "mining"], ["Minerador", "Melhora a extração de minério.", 3, "mining"], ["Geólogo", "Favorece a descoberta de gemas.", 3, "mining"], ["Resistência", "Melhora a eficiência do trabalho.", 3, "mining"], ["Escavação", "Aprimora a quebra de rochas.", 4, "mining"], ["Prospectar", "Favorece materiais raros.", 4, "mining"], ["Economia", "Reduz o esforço de mineração.", 4, "mining"], ["Mestre mineiro", "Especialização em minério.", 5, "mining"], ["Cristais", "Especialização em gemas.", 5, "mining"], ["Explorador", "Especialização em exploração.", 5, "mining"]],
	[["Básico", "Introdução à pesca.", 1, "fishing"], ["Pescador", "Melhora a técnica de pesca.", 3, "fishing"], ["Iscas", "Melhora a eficiência das iscas.", 3, "fishing"], ["Precisão", "Melhora o controle da vara.", 3, "fishing"], ["Peixes raros", "Favorece capturas raras.", 4, "fishing"], ["Isca avançada", "Aprimora as iscas.", 4, "fishing"], ["Controle", "Aprimora a precisão.", 4, "fishing"], ["Mestre pescador", "Especialização em capturas.", 5, "fishing"], ["Atrativo", "Especialização em iscas.", 5, "fishing"], ["Paciência", "Especialização em controle.", 5, "fishing"]]
]

func _skill_texture(key: String) -> Texture2D:
	return load(SKILL_ART + key + ".png") as Texture2D

func _skill_image(parent: Control, key: String, pos: Vector2, dims: Vector2) -> TextureRect:
	return _equip_image(parent, _skill_texture(key), pos, dims)

func _build_skills_page() -> void:
	ref_skills = Control.new()
	ref_skills.mouse_filter = Control.MOUSE_FILTER_IGNORE
	other_page.add_child(ref_skills)
	ref_skills.size = Vector2(243, 550)
	for i in range(4):
		var button := Button.new()
		button.focus_mode = Control.FOCUS_NONE
		ref_skills.add_child(button)
		button.position = Vector2(-8 + i * 65, -31)
		button.size = Vector2(63, 53)
		button.tooltip_text = SKILL_CATEGORIES[i]
		for state in ["normal", "hover", "pressed", "focus"]:
			button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		var art := _skill_image(button, "tab", Vector2.ZERO, Vector2(63, 53))
		art.stretch_mode = TextureRect.STRETCH_SCALE
		button.set_meta("art", art)
		_skill_image(button, SKILL_CATEGORY_ICONS[i], Vector2(17, 3), Vector2(29, 28))
		var title := _ref_label(button, "", Vector2(1, 31), Vector2(61, 19), 9, true)
		title.clip_text = true
		title.text = SKILL_CATEGORIES[i].to_upper()
		title.size = Vector2(61, 19)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.pressed.connect(_select_skill_category.bind(i))
		skill_tabs.append(button)
	skill_scroll = ScrollContainer.new()
	skill_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	skill_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	skill_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	ref_skills.add_child(skill_scroll)
	skill_scroll.position = Vector2(0, 57)
	skill_scroll.size = Vector2(243, 311)
	var bar := skill_scroll.get_v_scroll_bar()
	bar.custom_minimum_size.x = 8
	bar.add_theme_stylebox_override("scroll", _scroll_style(Color("#d6a16c"), Color("#b77c44")))
	bar.add_theme_stylebox_override("grabber", _scroll_style(Color("#edbd84"), Color("#ad713c")))
	skill_canvas = Control.new()
	skill_canvas.mouse_filter = Control.MOUSE_FILTER_PASS
	skill_canvas.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	skill_canvas.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	skill_scroll.add_child(skill_canvas)
	_skill_image(ref_skills, "divider", Vector2(3, 373), Vector2(237, 15))
	var detail := Panel.new()
	detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detail.add_theme_stylebox_override("panel", _panel_style(Color("#ffdda7"), Color("#c58951"), 2))
	ref_skills.add_child(detail)
	detail.position = Vector2(0, 395)
	detail.size = Vector2(243, 145)
	skill_detail_icon = _skill_image(detail, "farm", Vector2(10, 10), Vector2(34, 34))
	skill_title = _ref_label(detail, "", Vector2(52, 6), Vector2(181, 42), 17, true)
	skill_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var rule := ColorRect.new()
	rule.color = Color("#d9a36b")
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detail.add_child(rule)
	rule.position = Vector2(10, 50)
	rule.size = Vector2(223, 2)
	skill_description = _ref_label(detail, "", Vector2(10, 58), Vector2(223, 49), 15)
	skill_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	skill_description.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	skill_points = _ref_label(detail, "", Vector2(10, 110), Vector2(223, 25), 15, true)
	skill_points.add_theme_color_override("font_color", Color("#a4542d"))
	fishing_skill_buy = _craft_control("Aprender (+1)", Vector2(124, 108), Vector2(109, 27), detail)
	fishing_skill_buy.add_theme_font_size_override("font_size", 12)
	fishing_skill_buy.pressed.connect(_buy_fishing_skill)
	fishing_skill_buy.hide()
	_select_skill_category(0)
	for child in ref_skills.get_children():
		if not child is Control:
			continue
		if child is Button:
			if skill_tabs.has(child as Button):
				continue
		profession_tree_parts.append(child as Control)
	_build_professions_panel()
	ref_skills.hide()

func _select_skill_category(index: int) -> void:
	if is_instance_valid(profession_panel) and profession_panel.visible: _set_professions_visible(false)
	if index != skill_category: _ui_sound("ui_slot")
	skill_category = index
	for i in range(skill_tabs.size()):
		var art := skill_tabs[i].get_meta("art") as TextureRect
		art.modulate = Color.WHITE if i == index else Color("#caa17c")
	for child in skill_canvas.get_children():
		skill_canvas.remove_child(child)
		child.queue_free()
	skill_nodes.clear()
	skill_glows.clear()
	var tree: Array = SKILL_TREES[index]
	if index == 3:
		tree = [["Pescador", "Pesque para ganhar experiência e pontos.", 1, "fishing"]]
		for skill in FishingProgress.SKILLS:
			tree.append([skill["name"], skill["desc"], skill["level"], "fishing"])
	var tiers := ceili(float(tree.size() - 1) / 3.0)
	skill_canvas.custom_minimum_size = Vector2(228, 110 + tiers * 135)
	# Original three-way connector, with matching wooden lines on deeper tiers.
	var branch := _skill_image(skill_canvas, "branch", Vector2(38, 82), Vector2(152, 59))
	branch.stretch_mode = TextureRect.STRETCH_SCALE
	for tier in range(1, tiers):
		for col in range(3):
			var x := 38.0 + col * 76.0
			var line := Line2D.new()
			line.width = 7
			line.default_color = Color("#92512b")
			line.points = PackedVector2Array([Vector2(x, 82 + tier * 135), Vector2(x, 142 + tier * 135)])
			skill_canvas.add_child(line)
			var highlight := Line2D.new()
			highlight.width = 3
			highlight.default_color = Color("#e4a34e")
			highlight.points = line.points
			skill_canvas.add_child(highlight)
	for i in range(tree.size()):
		var entry: Array = tree[i]
		var pos := Vector2(78, 8) if i == 0 else Vector2(float((i - 1) % 3) * 76, 135 + floori(float(i - 1) / 3.0) * 135)
		var button := Button.new()
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_filter = Control.MOUSE_FILTER_PASS
		button.tooltip_text = str(entry[0])
		skill_canvas.add_child(button)
		button.position = pos
		button.size = Vector2(72, 98)
		_skill_image(button, "slot", Vector2(10, 1), Vector2(52, 52))
		_skill_image(button, str(entry[3]), Vector2(18, 9), Vector2(36, 36))
		for state in ["normal", "hover", "pressed", "focus"]:
			button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		var glow := Panel.new()
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(glow)
		glow.position = Vector2(8, -1)
		glow.size = Vector2(56, 56)
		var glow_style := StyleBoxFlat.new()
		glow_style.bg_color = Color.TRANSPARENT
		glow_style.border_color = Color("#ffdf72")
		glow_style.set_border_width_all(2)
		glow_style.set_corner_radius_all(7)
		glow_style.shadow_color = Color(1.0, 0.76, 0.20, 0.85)
		glow_style.shadow_size = 8
		glow.add_theme_stylebox_override("panel", glow_style)
		glow.hide()
		skill_glows.append(glow)
		var title := _ref_label(button, "", Vector2(0, 57), Vector2(72, 40), 11, true)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title.clip_text = true
		title.text = str(entry[0])
		title.size = Vector2(72, 40)
		button.pressed.connect(_select_skill_node.bind(i))
		skill_nodes.append(button)
	if index >= 0:
		for child in skill_canvas.get_children():
			if child is Control:
				(child as Control).position.y += 45.0
			elif child is Node2D:
				(child as Node2D).position.y += 45.0
		skill_canvas.custom_minimum_size.y += 45.0
		fishing_skill_summary = _ref_label(skill_canvas, "", Vector2(5, 1), Vector2(218, 25), 13, true)
		fishing_skill_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fishing_skill_bar = ProgressBar.new()
		fishing_skill_bar.show_percentage = false
		fishing_skill_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fishing_skill_bar.add_theme_stylebox_override("background", _panel_style(Color("#c8a16d"), Color("#a46d35"), 1))
		fishing_skill_bar.add_theme_stylebox_override("fill", _panel_style(Color("#81a057"), Color("#57753b"), 1))
		skill_canvas.add_child(fishing_skill_bar)
		fishing_skill_bar.position = Vector2(10, 28)
		fishing_skill_bar.size = Vector2(208, 9)
	skill_scroll.scroll_vertical = 0
	_select_skill_node(0, false)

func _select_skill_node(index: int, play_sound: bool = true) -> void:
	if play_sound and index != skill_selected: _ui_sound("ui_slot")
	skill_selected = index
	_refresh_fishing_skills()
	for i in range(skill_glows.size()):
		skill_glows[i].visible = i == index
		skill_glows[i].modulate.a = 1.0

func _tree_entry(index: int) -> Dictionary:
	if skill_category == 3: return FishingProgress.skill_at(index)
	var entry: Array = SKILL_TREES[skill_category][index]
	return {"id":str(index), "name":str(entry[0]), "desc":str(entry[1]), "level":int(entry[2]), "req":str(index - 3) if index > 3 else "", "max":3}

func _refresh_fishing_skills() -> void:
	if not is_instance_valid(fishing_skill_summary) or not is_instance_valid(fishing_skill_bar): return
	var data := SkillProgress.snapshot(skill_category)
	var ranks: Dictionary = data["ranks"]
	var level: int = data["level"]
	var needed := SkillProgress.xp_needed(level)
	fishing_skill_summary.text = "Nv. %d • %d pts • %s" % [level, int(data["points"]), "%d/%d XP" % [int(data["xp"]), needed] if needed > 0 else "MAX"]
	fishing_skill_bar.max_value = maxi(1, needed)
	fishing_skill_bar.value = int(data["xp"]) if needed > 0 else 1
	for i in range(skill_nodes.size()):
		var button := skill_nodes[i]
		if i == 0:
			button.modulate = Color.WHITE
			continue
		var skill := _tree_entry(i)
		var value: int = ranks.get(skill["id"], 0)
		button.modulate = Color.WHITE if value > 0 or SkillProgress.can_buy(skill_category, i) else Color("#ac9e90")
		button.tooltip_text = "%s (%d/%d) • Nv. %d" % [skill["name"], value, int(skill["max"]), int(skill["level"])]
		var title := button.get_child(button.get_child_count()-1) as Label
		if title != null: title.text = "%s\n%d/%d" % [skill["name"], value, int(skill["max"])]
	skill_detail_icon.texture = _skill_texture("fishing" if skill_category == 3 else str(SKILL_TREES[skill_category][skill_selected][3]))
	skill_description.add_theme_font_size_override("font_size", 12)
	skill_points.add_theme_font_size_override("font_size", 11)
	skill_points.size = Vector2(113, 25)
	fishing_skill_buy.visible = skill_selected > 0
	if skill_selected == 0:
		skill_title.text = "Pescador" if skill_category == 3 else SKILL_CATEGORIES[skill_category]
		skill_description.text = "Capture peixes para ganhar EXP. Cada nível concede um ponto. Máximo: 20." if skill_category == 3 else "Cada nível concede um ponto. EXP e efeitos da atividade serão integrados futuramente."
		skill_points.text = "%d pontos livres" % int(data["points"])
		return
	var selected := _tree_entry(skill_selected)
	var value: int = ranks.get(selected["id"], 0)
	skill_title.text = "%s %d/%d" % [selected["name"], value, int(selected["max"])]
	skill_description.text = str(selected["desc"]) if skill_category == 3 else str(selected["desc"]) + " (efeito futuro)"
	if str(selected["id"]) == "perfect_cast":
		skill_description.text = "Zona dourada: 8/12/16%. Bônus de espera, captura, raridade e EXP ao acertar."
	var req_id := str(selected["req"])
	var missing := not req_id.is_empty() and int(ranks.get(req_id, 0)) == 0
	skill_points.text = "%d pts • Nv. %d" % [int(data["points"]), int(selected["level"])]
	fishing_skill_buy.disabled = not SkillProgress.can_buy(skill_category, skill_selected)
	fishing_skill_buy.text = "Máximo" if value >= int(selected["max"]) else ("Pré-requisito" if missing else "Aprender (+1)")

func _buy_fishing_skill() -> void:
	if not inventory_visible or active_tab != 4 or get_tree().paused: return
	if SkillProgress.buy(skill_category, skill_selected):
		_ui_sound("ui_confirm")
		_refresh_fishing_skills()
	else:
		_ui_sound("ui_invalid")

func _relationship_texture(key: String) -> Texture2D:
	return load(RELATIONSHIP_ART + key + ".png") as Texture2D

func _build_relationships_page() -> void:
	ref_relationships = Control.new()
	ref_relationships.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ref_relationships.size = Vector2(243, 550)
	other_page.add_child(ref_relationships)
	relationship_scroll = ScrollContainer.new()
	relationship_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	relationship_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	relationship_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	relationship_scroll.position = Vector2(-3, 44)
	relationship_scroll.size = Vector2(249, 411)
	var calendar_button := _craft_control("CALENDÁRIO SOCIAL", Vector2(5, 6), Vector2(233, 32), ref_relationships)
	calendar_button.pressed.connect(_open_social_calendar)
	ref_relationships.add_child(relationship_scroll)
	var bar := relationship_scroll.get_v_scroll_bar()
	bar.custom_minimum_size.x = 8
	bar.add_theme_stylebox_override("scroll", _scroll_style(Color("#d6a16c"), Color("#b77c44")))
	bar.add_theme_stylebox_override("grabber", _scroll_style(Color("#edbd84"), Color("#ad713c")))
	var padding := MarginContainer.new()
	padding.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	padding.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	padding.mouse_filter = Control.MOUSE_FILTER_PASS
	padding.add_theme_constant_override("margin_left", 5)
	padding.add_theme_constant_override("margin_right", 12)
	padding.add_theme_constant_override("margin_top", 4)
	padding.add_theme_constant_override("margin_bottom", 4)
	relationship_scroll.add_child(padding)
	relationship_list = VBoxContainer.new()
	relationship_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	relationship_list.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	relationship_list.mouse_filter = Control.MOUSE_FILTER_PASS
	relationship_list.add_theme_constant_override("separation", 8)
	padding.add_child(relationship_list)
	# Fade only the list edges, not the scrollbar or the fixed footer.
	# The RGB pixels match the original frame at these exact logical positions.
	relationship_fade_top = _equip_image(ref_relationships, _relationship_texture("fade_top"), Vector2(-3, 44), Vector2(235, 22))
	relationship_fade_bottom = _equip_image(ref_relationships, _relationship_texture("fade_bottom"), Vector2(-3, 433), Vector2(235, 22))
	for fade in [relationship_fade_top, relationship_fade_bottom]:
		fade.stretch_mode = TextureRect.STRETCH_SCALE
		fade.hide()
	bar.value_changed.connect(_update_relationship_fades)
	bar.changed.connect(_update_relationship_fades)
	_equip_image(ref_relationships, _relationship_texture("divider"), Vector2(-3, 465), Vector2(249, 18))
	# Footer starts at y=484 relative to this page, on the shared frame.
	var summary := HBoxContainer.new()
	summary.mouse_filter = Control.MOUSE_FILTER_IGNORE
	summary.alignment = BoxContainer.ALIGNMENT_CENTER
	summary.add_theme_constant_override("separation", 5)
	ref_relationships.add_child(summary)
	summary.position = Vector2(-13, 489)
	summary.size = Vector2(268, 25)
	var summary_heart := TextureRect.new()
	summary_heart.texture = _relationship_texture("heart_full")
	summary_heart.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	summary_heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	summary_heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	summary_heart.custom_minimum_size = Vector2(17, 17)
	summary_heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	summary.add_child(summary_heart)
	relationship_known = _ref_label(summary, "Aldeões conhecidos: 0 / %d" % NPCManager.ids().size(), Vector2.ZERO, Vector2.ZERO, 14, true)
	relationship_best = _ref_label(ref_relationships, "Maior Afinidade: —", Vector2(-13, 516), Vector2(268, 25), 14)
	relationship_best.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	relationship_best.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	relationship_best.clip_text = true
	relationship_detail = Control.new()
	relationship_detail.size = Vector2(243, 550)
	relationship_detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ref_relationships.add_child(relationship_detail)
	relationship_detail.hide()
	ref_relationships.hide()
	_refresh_relationships()

func _update_relationship_fades(_value: float = 0.0) -> void:
	if not is_instance_valid(relationship_fade_top) or not is_instance_valid(relationship_fade_bottom): return
	if is_instance_valid(relationship_detail) and relationship_detail.visible:
		relationship_fade_top.hide()
		relationship_fade_bottom.hide()
		return
	var bar := relationship_scroll.get_v_scroll_bar()
	var remaining := maxf(0.0, bar.max_value - bar.page - bar.value)
	relationship_fade_top.visible = bar.value > 0.5
	relationship_fade_bottom.visible = remaining > 0.5
	relationship_fade_top.modulate.a = clampf(bar.value / 22.0, 0.0, 1.0)
	relationship_fade_bottom.modulate.a = clampf(remaining / 22.0, 0.0, 1.0)

func _relationship_entries() -> Array:
	return NPCManager.relationship_entries()

# A ficha usa os mesmos dados da lista; campos desconhecidos não são inventados.
func _relationship_portrait(parent: Control, entry: Dictionary, pos: Vector2, dims: Vector2) -> void:
	# A arte da moldura tem centro opaco e ornamentos largos. A imagem fica
	# dentro da abertura (não sobre a borda), tanto na lista quanto na ficha.
	_equip_image(parent, _relationship_texture("portrait"), pos, dims)
	var inset := ceilf(minf(dims.x, dims.y) * 0.17)
	var well := Control.new()
	well.name = "RelationshipPortraitWell"
	well.mouse_filter = Control.MOUSE_FILTER_IGNORE
	well.clip_contents = true
	parent.add_child(well)
	well.position = pos + Vector2.ONE * inset
	well.size = dims - Vector2.ONE * inset * 2.0
	var path := str(entry.get("portrait", ""))
	var texture: Texture2D = null
	if not path.is_empty() and ResourceLoader.exists(path, "Texture2D"):
		texture = load(path) as Texture2D
	if texture != null:
		var image := _equip_image(well, texture, Vector2.ZERO, well.size)
		image.name = "RelationshipPortraitImage"
		image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	else:
		var initial := _ref_label(well, str(entry.get("name", "?")).left(1).to_upper(), Vector2.ZERO, well.size, 28, true)
		initial.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		initial.add_theme_color_override("font_color", Color("#b06d34"))

func _make_relationship_row(entry: Dictionary) -> Panel:
	var card := Panel.new()
	card.custom_minimum_size = Vector2(211, 102)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var card_style := StyleBoxTexture.new()
	card_style.texture = _relationship_texture("card")
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		card_style.set_content_margin(side, 0)
	card.add_theme_stylebox_override("panel", card_style)
	var portrait := Panel.new()
	portrait.position = Vector2(10, 19)
	portrait.size = Vector2(60, 60)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	card.add_child(portrait)
	_relationship_portrait(portrait, entry, Vector2.ZERO, Vector2(60, 60))
	var name_label := _ref_label(card, str(entry.get("name", "Aldeão")), Vector2(79, 13), Vector2(124, 23), 16, true)
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.clip_text = true
	var capacity := int(entry.get("max_hearts", 10))
	var filled := clampi(int(entry.get("hearts", 0)), 0, capacity)
	var step := 12.4 if capacity == 10 else 8.8
	for i in range(capacity):
		var heart := _equip_image(card, _relationship_texture("heart_full" if i < filled else "heart_empty"), Vector2(79 + i * step, 39), Vector2(step - 0.4, step - 0.4))
		if i >= 10: heart.modulate = Color(1.0, 0.78, 0.92)
	var points_label := _ref_label(card, "%d/%d pontos" % [int(entry.get("friendship", 0)), int(entry.get("max_points", NPC_FRIENDSHIP.MAX_POINTS))], Vector2(79, 55), Vector2(132, 21), 12, true)
	points_label.clip_text = true
	var rank := _ref_label(card, str(entry.get("relationship_level", "Conhecido")), Vector2(79, 76), Vector2(132, 17), 11)
	rank.clip_text = true
	card.gui_input.connect(_on_relationship_row_input.bind(entry))
	card.mouse_entered.connect(func(): card.self_modulate = Color(1.08, 1.05, 1.0))
	card.mouse_exited.connect(func(): card.self_modulate = Color.WHITE)
	return card

func _on_relationship_row_input(event: InputEvent, entry: Dictionary) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not inventory_visible or active_tab != 5 or dragging: return
		_show_relationship_detail(entry)
		get_viewport().set_input_as_handled()

func _open_social_calendar() -> void:
	if not inventory_visible or active_tab != 5 or not is_instance_valid(relationship_detail): return
	_ui_sound("ui_slot")
	_hide_tooltip()
	relationship_list_offset = relationship_scroll.scroll_vertical
	var date := NPCManager.social_date()
	social_season_index = maxi(0, SOCIAL_CALENDAR.SCHEDULE.SEASONS.find(str(date.get("season", "Primavera"))))
	_show_social_calendar()

func _shift_social_calendar(direction: int) -> void:
	social_season_index = posmod(social_season_index + direction, 4)
	_show_social_calendar()

func _show_social_calendar() -> void:
	for child in ref_relationships.get_children():
		if child is Control and child != relationship_detail: (child as Control).hide()
	for child in relationship_detail.get_children():
		relationship_detail.remove_child(child)
		child.queue_free()
	var season: String = SOCIAL_CALENDAR.SCHEDULE.SEASONS[social_season_index]
	var today := NPCManager.social_date()
	var entries := NPCManager.social_calendar(season)
	var heading := _relationship_detail_label(relationship_detail, "CALENDÁRIO SOCIAL", Vector2(0, 6), Vector2(243, 25), 16, true)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var previous := _craft_control("<", Vector2(8, 38), Vector2(32, 29), relationship_detail)
	previous.pressed.connect(_shift_social_calendar.bind(-1))
	var next := _craft_control(">", Vector2(203, 38), Vector2(32, 29), relationship_detail)
	next.pressed.connect(_shift_social_calendar.bind(1))
	var season_label := _relationship_detail_label(relationship_detail, season, Vector2(42, 40), Vector2(159, 26), 18, true)
	season_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var date_label := _relationship_detail_label(relationship_detail, "Hoje: %d de %s • Ano %d" % [int(today.get("day", 1)), str(today.get("season", "Primavera")), int(today.get("year", 1))], Vector2(4, 78), Vector2(235, 20), 12)
	date_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for i in range(7):
		var weekday := _relationship_detail_label(relationship_detail, ["S", "T", "Q", "Q", "S", "S", "D"][i], Vector2(7 + i * 33, 110), Vector2(31, 18), 12, true)
		weekday.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for day in range(1, 29):
		var index := day - 1
		var birthday_names: Array[String] = []
		for entry in entries:
			if int(entry["day"]) == day: birthday_names.append(str(entry["name"]))
		var cell := Panel.new()
		cell.position = Vector2(7 + (index % 7) * 33, 130 + floori(float(index) / 7.0) * 35)
		cell.size = Vector2(30, 31)
		var is_today := str(today.get("season", "")) == season and int(today.get("day", 0)) == day
		var bg := Color("#f6d89d") if birthday_names.is_empty() else Color("#ecc28b")
		var border := Color("#527644") if is_today else Color("#ad8051")
		cell.add_theme_stylebox_override("panel", _panel_style(bg, border, 2 if is_today else 1))
		cell.mouse_filter = Control.MOUSE_FILTER_PASS
		cell.tooltip_text = "%d de %s%s" % [day, season, "\nAniversário: " + ", ".join(birthday_names) if not birthday_names.is_empty() else ""]
		relationship_detail.add_child(cell)
		var number := _relationship_detail_label(cell, str(day) + ("*" if not birthday_names.is_empty() else ""), Vector2.ZERO, Vector2(30, 31), 13, is_today or not birthday_names.is_empty())
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var legend := _relationship_detail_label(relationship_detail, "* Aniversário   |   Borda verde: hoje", Vector2(4, 276), Vector2(235, 20), 11)
	legend.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var subtitle := _relationship_detail_label(relationship_detail, "ANIVERSÁRIOS CONHECIDOS", Vector2(5, 306), Vector2(233, 20), 13, true)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(8, 335)
	scroll.size = Vector2(227, 156)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	relationship_detail.add_child(scroll)
	var items := VBoxContainer.new()
	items.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	items.add_theme_constant_override("separation", 5)
	scroll.add_child(items)
	if entries.is_empty():
		var empty := Label.new()
		empty.text = "Nenhum aniversário conhecido nesta estação."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.add_theme_color_override("font_color", Color("#795331"))
		items.add_child(empty)
	for entry in entries:
		var label := Label.new()
		label.text = "%02d • %s" % [int(entry["day"]), str(entry["name"])]
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_color_override("font_color", Color("#795331"))
		label.add_theme_font_size_override("font_size", 13)
		items.add_child(label)
	var back := _craft_control("VOLTAR", Vector2(56, 504), Vector2(131, 34), relationship_detail)
	back.pressed.connect(func(): _close_relationship_detail())
	relationship_detail.show()
	_update_relationship_fades()

func _relationship_field(entry: Dictionary, key: String) -> String:
	var value := str(entry.get(key, "")).strip_edges()
	return "Não informado" if value.is_empty() else value

func _relationship_detail_label(parent: Control, value: String, pos: Vector2, dims: Vector2, font_size: int, bold: bool = false) -> Label:
	var label := _ref_label(parent, value, pos, dims, font_size, bold)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.clip_text = true
	label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	label.position = pos
	label.size = dims
	return label

func _show_relationship_detail(entry: Dictionary) -> void:
	if not is_instance_valid(relationship_detail): return
	_ui_sound("ui_slot")
	_hide_tooltip()
	relationship_list_offset = relationship_scroll.scroll_vertical
	for child in ref_relationships.get_children():
		if child is Control and child != relationship_detail:
			(child as Control).hide()
	for child in relationship_detail.get_children():
		relationship_detail.remove_child(child)
		child.queue_free()
	# Cartão fixo: margens internas livres e retrato sem deformação.
	var card := Panel.new()
	card.position = Vector2(0, 8)
	card.size = Vector2(243, 166)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var style := StyleBoxTexture.new()
	style.texture = _relationship_texture("card")
	# A textura já contém a moldura completa. Não recortar seus ornamentos.
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style.set_texture_margin(side, 0)
		style.set_content_margin(side, 0)
	card.add_theme_stylebox_override("panel", style)
	relationship_detail.add_child(card)
	_relationship_portrait(card, entry, Vector2(12, 17), Vector2(85, 85))
	var name_label := _relationship_detail_label(card, str(entry.get("name", "Aldeão")), Vector2(105, 13), Vector2(125, 24), 19, true)
	name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.size = Vector2(125, 24)
	for field in [["Relacionamento", "relationship_level", 39], ["Aniversário", "birthday", 69]]:
		var field_y := float(field[2])
		var caption := _relationship_detail_label(card, str(field[0]), Vector2(105, field_y), Vector2(125, 14), 10, true)
		caption.add_theme_color_override("font_color", Color("#956336"))
		var value := _relationship_detail_label(card, _relationship_field(entry, str(field[1])), Vector2(105, field_y + 13), Vector2(125, 16), 12)
		value.autowrap_mode = TextServer.AUTOWRAP_OFF
		value.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		value.size = Vector2(125, 16)
	var capacity := int(entry.get("max_hearts", 10))
	var filled := clampi(int(entry.get("hearts", 0)), 0, capacity)
	var affinity := _ref_label(card, "%d / %d" % [filled, capacity], Vector2(12, 104), Vector2(85, 16), 11, true)
	affinity.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	affinity.add_theme_color_override("font_color", Color("#956336"))
	var step := 12.2 if capacity == 10 else 8.7
	for i in range(capacity):
		var heart := _equip_image(card, _relationship_texture("heart_full" if i < filled else "heart_empty"), Vector2(105 + i * step, 107), Vector2(step - 0.2, step - 0.2))
		if i >= 10: heart.modulate = Color(1.0, 0.78, 0.92)
	# Faixa de presentes: texto em uma única linha, sem tocar a moldura.
	var gift_band := Panel.new()
	gift_band.position = Vector2(12, 128)
	gift_band.size = Vector2(219, 25)
	gift_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var band_style := StyleBoxFlat.new()
	band_style.bg_color = Color("#f5d39d")
	band_style.border_color = Color("#d6a66d")
	band_style.set_border_width_all(1)
	band_style.set_corner_radius_all(4)
	gift_band.add_theme_stylebox_override("panel", band_style)
	card.add_child(gift_band)
	_equip_image(gift_band, _relationship_texture("heart_full"), Vector2(7, 6), Vector2(14, 14))
	var gift_text := _ref_label(gift_band, "Amizade: %d / %d" % [int(entry.get("friendship", 0)), int(entry.get("max_points", NPC_FRIENDSHIP.MAX_POINTS))], Vector2(29, 0), Vector2(183, 25), 12, true)
	gift_text.clip_text = true
	gift_text.size = Vector2(183, 25)
	_equip_image(relationship_detail, _relationship_texture("divider"), Vector2(4, 182), Vector2(235, 15))
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(4, 204)
	scroll.size = Vector2(235, 273)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.clip_contents = true
	scroll.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	relationship_detail.add_child(scroll)
	var bar := scroll.get_v_scroll_bar()
	bar.custom_minimum_size.x = 8
	bar.add_theme_stylebox_override("scroll", _scroll_style(Color("#d6a16c"), Color("#b77c44")))
	bar.add_theme_stylebox_override("grabber", _scroll_style(Color("#edbd84"), Color("#ad713c")))
	bar.add_theme_stylebox_override("grabber_highlight", _scroll_style(Color("#f1c17e"), Color("#8d542c")))
	bar.add_theme_stylebox_override("grabber_pressed", _scroll_style(Color("#ae703d"), Color("#754321")))
	var content := Control.new()
	content.custom_minimum_size.x = 221
	content.mouse_filter = Control.MOUSE_FILTER_PASS
	scroll.add_child(content)
	var y := _relationship_gift_section(content, "Presentes favoritos", entry.get("favorite_gifts", []), 0.0)
	y = _relationship_gift_section(content, "Gosta", entry.get("liked_gifts", []), y + 9.0)
	y = _relationship_gift_section(content, "Neutro", entry.get("neutral_gifts", []), y + 9.0)
	y = _relationship_gift_section(content, "Não gosta", entry.get("disliked_gifts", []), y + 9.0)
	y = _relationship_gift_section(content, "Detesta", entry.get("hated_gifts", []), y + 9.0)
	_equip_image(content, _relationship_texture("divider"), Vector2(3, y + 3), Vector2(215, 13))
	var quote := str(entry.get("quote", "")).strip_edges()
	var quote_panel := Panel.new()
	quote_panel.position = Vector2(3, y + 22)
	quote_panel.size = Vector2(215, 54)
	quote_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var quote_style := StyleBoxFlat.new()
	quote_style.bg_color = Color("#ffdfa9")
	quote_style.border_color = Color("#d6a66d")
	quote_style.set_border_width_all(1)
	quote_style.set_corner_radius_all(5)
	quote_panel.add_theme_stylebox_override("panel", quote_style)
	content.add_child(quote_panel)
	var quote_title := _relationship_detail_label(quote_panel, "FRASE", Vector2(9, 5), Vector2(197, 14), 10, true)
	quote_title.add_theme_color_override("font_color", Color("#956336"))
	var quote_label := _relationship_detail_label(quote_panel, "Nenhuma frase registrada." if quote.is_empty() else "“%s”" % quote, Vector2(9, 21), Vector2(197, 0), 12)
	quote_label.clip_text = false
	quote_label.add_theme_color_override("font_color", Color("#795331"))
	quote_label.size.y = maxf(20.0, quote_label.get_minimum_size().y)
	quote_panel.size.y = maxf(54.0, 29.0 + quote_label.size.y)
	content.custom_minimum_size.y = maxf(273.0, quote_panel.position.y + quote_panel.size.y + 5.0)
	# Rodapé fixo, alinhado ao divisor da moldura externa.
	_equip_image(relationship_detail, _relationship_texture("divider"), Vector2(4, 483), Vector2(235, 15))
	var back := _craft_control("VOLTAR", Vector2(56, 504), Vector2(131, 34), relationship_detail)
	back.pressed.connect(func(): _close_relationship_detail())
	relationship_detail.show()
	_update_relationship_fades()

func _relationship_gift_section(parent: Control, title: String, raw: Variant, y: float) -> float:
	_relationship_detail_label(parent, title + ":", Vector2(3, y), Vector2(215, 20), 14, true)
	var ids: Array = []
	if raw is Array:
		for value in raw:
			var id := str(value)
			if not id.is_empty() and not ids.has(id): ids.append(id)
	var count := 3 if ids.is_empty() else ids.size()
	for i in range(count):
		var slot := Panel.new()
		slot.position = Vector2(3 + (i % 5) * 44, y + 23 + floori(float(i) / 5.0) * 45)
		slot.size = Vector2(40, 40)
		slot.add_theme_stylebox_override("panel", _ref_style("slot"))
		slot.mouse_filter = Control.MOUSE_FILTER_PASS
		parent.add_child(slot)
		if i >= ids.size():
			var empty := _ref_label(slot, "?", Vector2.ZERO, slot.size, 17, true)
			empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			empty.add_theme_color_override("font_color", Color("#c7975c"))
			slot.tooltip_text = "Preferência não registrada"
			continue
		var id := str(ids[i])
		var data: Dictionary = item_db.get(id, {})
		if data.is_empty():
			var unknown := _ref_label(slot, "?", Vector2.ZERO, slot.size, 19, true)
			unknown.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			slot.tooltip_text = "Item ainda não cadastrado: " + id
			continue
		var texture := _item_texture(id, data)
		_icon_shadow(slot, texture, Vector2(4, 4), Vector2(32, 32), Vector2(1, 2), 0.20)
		_equip_image(slot, texture, Vector2(4, 4), Vector2(32, 32)).texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		slot.tooltip_text = str(data.get("name", id))
	var bottom := y + 23.0 + ceili(float(count) / 5.0) * 45.0
	if ids.is_empty():
		var hint := _relationship_detail_label(parent, "Preferências ainda não registradas", Vector2(3, bottom), Vector2(215, 16), 11)
		hint.add_theme_color_override("font_color", Color("#956336"))
		bottom += 16.0
	return bottom

func _close_relationship_detail(play_sound: bool = true) -> void:
	if not is_instance_valid(relationship_detail) or not relationship_detail.visible: return
	if play_sound: _ui_sound("ui_slot")
	_hide_tooltip()
	relationship_detail.hide()
	for child in ref_relationships.get_children():
		if child is Control and child != relationship_detail:
			(child as Control).show()
	relationship_scroll.set_deferred("scroll_vertical", relationship_list_offset)
	_update_relationship_fades.call_deferred()

func _refresh_relationships() -> void:
	if not is_instance_valid(relationship_list):
		return
	_close_relationship_detail(false)
	for child in relationship_list.get_children():
		relationship_list.remove_child(child)
		child.queue_free()
	var entries := _relationship_entries()
	if entries.is_empty():
		var empty := Label.new()
		empty.text = "Nenhum aldeão conhecido.\nConverse com os moradores!"
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.add_theme_color_override("font_color", Color("#795331"))
		relationship_list.add_child(empty)
	var known := 0
	var best_name := "—"
	var best_value := -1
	for entry in entries:
		if not entry is Dictionary: continue
		known += 1
		var card := _make_relationship_row(entry)
		relationship_list.add_child(card)
		var points := int(entry.get("friendship", 0))
		if points > best_value:
			best_value = points
			best_name = str(entry.get("name", "—"))
	if is_instance_valid(relationship_known):
		relationship_known.text = "Aldeões conhecidos: %d / %d" % [known, NPCManager.ids().size()]
	if is_instance_valid(relationship_best):
		relationship_best.text = "Maior Afinidade: %s" % best_name
	if is_instance_valid(relationship_scroll):
		relationship_scroll.set_deferred("scroll_vertical", 0)
		_update_relationship_fades.call_deferred()


# V1.9 — cartões compactos, lista rolável e detalhes próprios de profissão.
func _profession_style(bg: Color, border: Color, width: int = 1) -> StyleBoxFlat:
	var style := _panel_style(bg, border, width)
	style.set_corner_radius_all(4)
	return style

func _build_professions_panel() -> void:
	profession_toggle = _craft_control("Profissões", Vector2(0, 27), Vector2(243, 26), ref_skills)
	profession_toggle.pressed.connect(func(): _set_professions_visible(not profession_panel.visible))
	profession_panel = Control.new()
	profession_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ref_skills.add_child(profession_panel)
	profession_panel.position = Vector2(0, 57)
	profession_panel.size = Vector2(243, 483)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	profession_panel.add_child(scroll)
	scroll.size = Vector2(243, 344)
	var scrollbar := scroll.get_v_scroll_bar()
	scrollbar.custom_minimum_size.x = 7
	scrollbar.add_theme_stylebox_override("scroll", _scroll_style(Color("#d6a16c"), Color("#b77c44")))
	scrollbar.add_theme_stylebox_override("grabber", _scroll_style(Color("#edbd84"), Color("#ad713c")))
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 4)
	scroll.add_child(rows)
	for raw in Professions.NAMES:
		var key := str(raw)
		var row := Button.new()
		row.focus_mode = Control.FOCUS_NONE
		row.custom_minimum_size = Vector2(0, 52)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rows.add_child(row)
		row.add_theme_stylebox_override("normal", _profession_style(Color("#f8d9a4"), Color("#c58951")))
		row.add_theme_stylebox_override("hover", _profession_style(Color("#ffebc4"), Color("#b17a3c"), 2))
		row.add_theme_stylebox_override("pressed", _profession_style(Color("#eec58d"), Color("#a06532"), 2))
		var accent := ColorRect.new()
		accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
		accent.color = Color("#9b713d")
		row.add_child(accent)
		accent.position = Vector2(2, 7)
		accent.size = Vector2(3, 38)
		var icon_bg := Panel.new()
		icon_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon_bg.add_theme_stylebox_override("panel", _profession_style(Color("#eac28b"), Color("#c7955c")))
		row.add_child(icon_bg)
		icon_bg.position = Vector2(9, 7)
		icon_bg.size = Vector2(38, 38)
		var texture := load(Professions.icon_path(key)) as Texture2D
		var icon := _equip_image(icon_bg, texture, Vector2(3, 3), Vector2(32, 32))
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var name_label := _ref_label(row, str(Professions.NAMES[key]), Vector2(54, 4), Vector2(127, 18), 12, true)
		name_label.clip_text = true
		var level := _ref_label(row, "", Vector2(180, 4), Vector2(48, 18), 11, true)
		level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var level_bg := _profession_style(Color("#ebc58e"), Color("#c7955c"))
		level.add_theme_stylebox_override("normal", level_bg)
		var progress := ProgressBar.new()
		progress.show_percentage = false
		progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
		progress.add_theme_stylebox_override("background", _profession_style(Color("#c9a471"), Color("#b1834e")))
		progress.add_theme_stylebox_override("fill", _profession_style(Color("#82a65d"), Color("#57753b")))
		row.add_child(progress)
		progress.position = Vector2(54, 24)
		progress.size = Vector2(174, 8)
		var xp := _ref_label(row, "", Vector2(54, 33), Vector2(174, 16), 10)
		xp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		profession_rows[key] = {"level": level, "bar": progress, "xp": xp, "button": row, "accent": accent}
		row.pressed.connect(_select_profession.bind(key))
	var detail := Panel.new()
	detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detail.add_theme_stylebox_override("panel", _profession_style(Color("#ffe8be"), Color("#c58951"), 2))
	profession_panel.add_child(detail)
	detail.position = Vector2(0, 351)
	detail.size = Vector2(243, 132)
	profession_detail_title = _ref_label(detail, "", Vector2(9, 4), Vector2(225, 21), 14, true)
	profession_detail_title.clip_text = true
	profession_detail_meta = _ref_label(detail, "", Vector2(9, 26), Vector2(225, 18), 11)
	profession_detail_meta.add_theme_color_override("font_color", Color("#835d38"))
	var divider := ColorRect.new()
	divider.color = Color("#d9b784")
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detail.add_child(divider)
	divider.position = Vector2(9, 46)
	divider.size = Vector2(225, 1)
	profession_detail = _ref_label(detail, "", Vector2(9, 51), Vector2(225, 74), 11)
	profession_detail.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	profession_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	profession_detail.clip_text = true
	profession_detail.mouse_filter = Control.MOUSE_FILTER_PASS
	profession_panel.hide()

func _set_professions_visible(show_professions: bool) -> void:
	profession_panel.visible = show_professions
	profession_toggle.text = "Voltar às árvores" if show_professions else "Profissões"
	for child in profession_tree_parts: child.visible = not show_professions
	if show_professions: _refresh_professions()

func _select_profession(key: String) -> void:
	profession_selected = key
	_ui_sound("ui_slot")
	_refresh_professions()

func _profession_recipes(key: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for station in CraftingCore.STATIONS:
		for recipe in crafting_core.list_recipes(station, 2):
			if recipe["skill"] == key: result.append(recipe)
	return result

func _refresh_professions() -> void:
	for raw in profession_rows:
		var key := str(raw)
		var entry: Dictionary = profession_rows[key]
		var current := Professions.status(key)
		var at_max := int(current["level"]) == Professions.MAX_LEVEL
		var level: Label = entry["level"]
		var progress: ProgressBar = entry["bar"]
		var xp: Label = entry["xp"]
		var row: Button = entry["button"]
		level.text = "Nv. %d" % int(current["level"])
		progress.max_value = maxi(1, int(current["needed"]))
		progress.value = progress.max_value if at_max else int(current["xp"])
		xp.text = "NÍVEL MÁXIMO" if at_max else "%d / %d XP" % [int(current["xp"]), int(current["needed"])]
		row.add_theme_stylebox_override("normal", _profession_style(Color("#fff0cd") if key == profession_selected else Color("#f8d9a4"), Color("#94602d") if key == profession_selected else Color("#c58951"), 2 if key == profession_selected else 1))
		var accent: ColorRect = entry["accent"]
		accent.color = Color("#648449") if key == profession_selected else Color("#c99a60")
	var current_level := Professions.level_for(profession_selected)
	profession_detail_title.text = "%s • Nv. %d" % [Professions.NAMES[profession_selected], current_level]
	if profession_selected == "criacao_animais":
		profession_detail_meta.text = "Cuidados e produção • Máx. Nv. 20"
		profession_detail.text = "Carinho: +5 XP | Alimentar: +3 XP\nColetar ovo ou leite: +10 XP\nNível aumenta com os cuidados. Bônus futuros."
		profession_detail.tooltip_text = profession_detail.text
		return
	var all_recipes := _profession_recipes(profession_selected)
	var unlocked := 0
	var next_level := Professions.MAX_LEVEL + 1
	for recipe in all_recipes:
		if crafting_core.is_unlocked(recipe): unlocked += 1
		elif recipe["unlock"].get("type") == "skill": next_level = mini(next_level, int(recipe["unlock"]["level"]))
	var names := PackedStringArray()
	for recipe in all_recipes:
		if recipe["unlock"].get("type") == "skill" and int(recipe["unlock"]["level"]) == next_level: names.append(str(recipe["name"]))
	profession_detail_meta.text = "%d/%d receitas desbloqueadas" % [unlocked, all_recipes.size()]
	var heading := profession_detail_title.text + "\n" + profession_detail_meta.text + "\n"
	var summary := "Sem novos requisitos de nível no catálogo atual."
	if not names.is_empty():
		var first := PackedStringArray()
		for i in range(mini(names.size(), 3)): first.append(names[i])
		summary = "Próximo desbloqueio — Nv. %d\n%s" % [next_level, "\n".join(first)]
		if names.size() > 3: summary += "\n+%d receita(s)" % (names.size() - 3)
	profession_detail.text = summary
	profession_detail.tooltip_text = heading + ("Nv. %d: %s" % [next_level, ", ".join(names)] if not names.is_empty() else summary)

func _build_profession_toast() -> void:
	profession_toast = Panel.new()
	profession_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	profession_toast.z_index = 95
	var style := _panel_style(Color("#49351f"), Color("#b9924a"), 2)
	style.set_corner_radius_all(4)
	profession_toast.add_theme_stylebox_override("panel", style)
	add_child(profession_toast)
	profession_toast.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	profession_toast.size = Vector2(190, 28)
	profession_toast_label = _menu_label(profession_toast, "", Vector2(5, 3), Vector2(180, 22), 11)
	profession_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	profession_toast_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	profession_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	profession_toast_label.clip_text = true
	profession_toast.hide()

func _layout_profession_toast() -> void:
	if not is_instance_valid(profession_toast) or not profession_toast.visible: return
	var viewport_size := get_viewport_rect().size
	var factor := clampf(minf(viewport_size.x / 1100.0, viewport_size.y / 756.0), 0.25, 1.0)
	profession_toast.scale = Vector2.ONE * factor
	var height := maxf(28.0, profession_toast_label.get_minimum_size().y + 6.0)
	profession_toast.size = Vector2(190, height)
	profession_toast_label.size = Vector2(180, height - 6.0)
	profession_toast.position = Vector2(maxf(0.0, viewport_size.x - 10.0 - 190.0 * factor), maxf(0.0, viewport_size.y - 10.0 - height * factor))

func _on_profession_progressed(key: String, xp: int, old_level: int, new_level: int) -> void:
	if not is_instance_valid(profession_toast): return
	if Time.get_ticks_msec() >= profession_toast_until: profession_toast_events.clear()
	if key == "metalurgia": profession_toast_events.erase(key)
	var previous: Dictionary = profession_toast_events.get(key, {"xp": 0, "old": old_level, "new": new_level})
	profession_toast_events[key] = {"xp": int(previous["xp"]) + xp, "old": int(previous["old"]), "new": new_level}
	var lines := PackedStringArray()
	for raw in profession_toast_events:
		var skill := str(raw)
		var event: Dictionary = profession_toast_events[skill]
		var line := "+%d XP %s" % [int(event["xp"]), Professions.NAMES[skill]]
		if int(event["new"]) > int(event["old"]):
			line += " • NÍVEL %d!" % int(event["new"])
			var names := PackedStringArray()
			for recipe in _profession_recipes(skill):
				var unlock: Dictionary = recipe["unlock"]
				if unlock.get("type") == "skill" and int(unlock["level"]) > int(event["old"]) and int(unlock["level"]) <= int(event["new"]): names.append(str(recipe["name"]))
			if not names.is_empty(): line += "\n" + (names[0] if names.size() == 1 else "%d novas receitas desbloqueadas" % names.size())
		lines.append(line)
	profession_toast_label.text = "\n".join(lines)
	profession_toast_until = maxi(profession_toast_until, Time.get_ticks_msec() + (4500 if new_level > old_level else 2600))
	profession_toast.show()
	_layout_profession_toast()
	if new_level > old_level: _ui_sound("ui_confirm")
	if is_instance_valid(profession_panel) and profession_panel.visible and active_tab == 4: _refresh_professions()
	if key == "metalurgia" and inventory_visible and active_tab == 3 and craft_station == "furnace" and not furnace_panel.visible:
		_refresh_crafting.call_deferred()

# Consumo exclusivo do trigo selecionado, não procura outro slot.
func animal_consume_feed(amount: int) -> bool:
	if amount <= 0 or dragging or inventory_visible or manager.save_blocked or manager.world_id.is_empty() or manager.world_id != str(Saves.current.get("id", "")): return false
	var index := hotbar_inventory_index()
	if index == _fishing_locked_slot() or index < 0 or index >= inventory.size(): return false
	var stack: Dictionary = inventory[index]
	if str(stack.get("id", "")) != "trigo" or int(stack.get("quantity", 0)) < amount: return false
	var left := int(stack["quantity"]) - amount
	if left == 0: inventory[index] = {}
	else: inventory[index]["quantity"] = left
	manager._save_inventory()
	_refresh_all()
	return true


## V1.9 — usa a hotbar real, sem consumir ferramentas ou o slot bloqueado da pesca.
func npc_gift_offer(id: String, ctx: Dictionary) -> Dictionary:
	var index := hotbar_inventory_index()
	if dragging or inventory_visible or index == _fishing_locked_slot(): return {"ok": false, "message": "Hotbar indisponível."}
	return NPCManager.gift_offer(id, ctx, manager, index)

func npc_give_selected_gift(id: String, ctx: Dictionary, offer: Dictionary) -> Dictionary:
	var current := npc_gift_offer(id, ctx)
	if not bool(current.get("ok", false)): return current
	if current.get("index") != offer.get("index") or current.get("item") != offer.get("item"): return {"ok": false, "message": "O item selecionado mudou."}
	var result := NPCManager.give_gift(id, ctx, manager, int(current["index"]), current["item"])
	if bool(result.get("ok", false)):
		_refresh_all()
		_refresh_relationships()
	return result
