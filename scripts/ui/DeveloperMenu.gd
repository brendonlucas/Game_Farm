extends CanvasLayer
const SkillProgress = preload("res://scripts/skills/SkillProgress.gd")
const Professions = preload("res://scripts/crafting/ProfessionProgress.gd")
const ANIMALS = preload("res://scripts/animals/AnimalManager.gd")
const ANIMAL_DB = preload("res://scripts/animals/AnimalDatabase.gd")
const COMPANION_DATA = preload("res://scripts/animals/CompanionProgress.gd")
var _companion_summary: Label
var _animal_species: OptionButton
var _animal_name: LineEdit
var _animal_adult: CheckButton
const CONSTRUCTIONS = preload("res://scripts/buildings/BuildingManager.gd")
const BUILDING_DB = preload("res://scripts/buildings/BuildingDatabase.gd")
var _building_choice: OptionButton
var _building_x: SpinBox
var _building_y: SpinBox
var _building_summary: Label
var _building_contract: Button
var _building_start: Button
var _building_upgrade: Button
var _animal_list: ItemList
var _animal_summary: Label
var _animal_details: Label
var _animal_remove_confirm: CheckButton
var _tree_choice: OptionButton
var _profession_choice: OptionButton
var _progress_info: Label
## Ferramentas de desenvolvimento. Instância local ao mapa, somente builds debug.
var _clock: Node
var _audio_list: ItemList
var _audio_variation: CheckButton
var _audio_details: Label
var _root: Control
var _panel: PanelContainer
var _status: Label
var _tabs: TabContainer
var _search: LineEdit
var _category: OptionButton
var _items: ItemList
var _quantity: SpinBox
var _selected: Label
var _grant: Button
var _date_label: Label
var _weather_label: Label
var _stats: Label
var _hour: OptionButton
var _minute: OptionButton
var _day: SpinBox
var _season: OptionButton
var _year: SpinBox
var _freeze: CheckButton
var _ignore_seasons: CheckButton
var _protect_crops: CheckButton
var _sapling_stats: Label
var _tree_stats: Label
var _ore_stats: Label
var _vegetation_stats: Label
var _farm_stats: Label
var _farm_save_status: Label
var _farm_confirm_clear: CheckButton
var _owns_pause: bool = false
var _layout_pending: bool = false
var _economy_item: OptionButton
var _economy_grade: OptionButton
var _economy_amount: SpinBox
var _economy_gold: SpinBox
var _economy_info: Label
const SHOP_PANEL = preload("res://scripts/economy/ShopPanel.gd")
var _shop_panel: Control
const FINANCE_PANEL = preload("res://scripts/economy/FinancePanel.gd")
var _finance_panel: Control
var _shop_choice: OptionButton
var _shop_buy_item: OptionButton
var _shop_sell_item: OptionButton
var _shop_amount: SpinBox
var _shop_info: Label
const NPC_FRIENDSHIP = preload("res://scripts/npcs/NPCFriendship.gd")
const NPC_PERSONALITY = preload("res://scripts/npcs/NPCPersonality.gd")
const NPC_DIALOGUES = preload("res://scripts/npcs/NPCDialogueDatabase.gd")
const NPC_DIALOGUE_SELECTOR = preload("res://scripts/npcs/NPCPlayerDialogueSelector.gd")
const NPC_AFFINITY = preload("res://scripts/npcs/NPCSocialAffinity.gd")
const NPC_SHOP = preload("res://scripts/npcs/NPCShopService.gd")
const NPC_SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
var _npc_choice: OptionButton
var _npc_info: Label
var _npc_travel_map: LineEdit
var _npc_travel_point: LineEdit
var _npc_refresh_pending := false
const NPC_DEBUG = preload("res://scripts/npcs/NPCDebugOverlay.gd")
const NPC_EVENT_DIAGNOSTICS = preload("res://scripts/npcs/events/NPCEventDiagnostics.gd")
var _npc_debug: Node2D
var _npc_diagnostics: Label
var _npc_event_diagnostics: Label
var _npc_history: Label
var _npc_roster: Label
var _db: Dictionary = {}
var _ids: Array[String] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 90
	_clock = get_parent()
	_build()
	_root.hide()
	_npc_debug = NPC_DEBUG.new()
	add_child(_npc_debug)
	_npc_debug.set("selected_id", _npc_id())
	get_viewport().size_changed.connect(_queue_layout)
	_clock.connect("time_changed", _refresh_clock)
	_clock.connect("day_changed", _on_animal_day_changed)

func _input(event: InputEvent) -> void:
	if get_tree().get_first_node_in_group("map_transition_active") != null: return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_F9:
		get_viewport().set_input_as_handled()
		if _root.visible:
			_close()
		else:
			_open()
	elif event.keycode == KEY_ESCAPE and _root.visible:
		get_viewport().set_input_as_handled()
		if is_instance_valid(_finance_panel):
			_finance_panel.call("close")
		elif is_instance_valid(_shop_panel):
			_shop_panel.call("close")
		else:
			_close()

func _ui() -> Node:
	return get_tree().get_first_node_in_group("player_inventory_ui")

func _open() -> void:
	if get_tree().get_first_node_in_group("npc_interaction_active") != null: return
	if get_tree().get_first_node_in_group("building_placement_active") != null: return
	if get_tree().paused:
		return
	var ui: Node = _ui()
	if not is_instance_valid(ui) or bool(ui.get("inventory_visible")) or bool(ui.get("dragging")):
		return
	var controller: Node = _clock.get_parent()
	if controller.has_method("is_busy") and bool(controller.call("is_busy")):
		return
	_db = ui.get("item_db")
	_build_categories()
	_filter_items()
	_sync_editors()
	_refresh_clock()
	_refresh_stats()
	_refresh_progress_info()
	_refresh_farm_stats()
	_refresh_tree_stats()
	_refresh_audio()
	_refresh_animals()
	_refresh_companions()
	_refresh_buildings()
	_refresh_economy()
	_refresh_shop_catalog()
	_animal_remove_confirm.set_pressed_no_signal(false)
	_farm_confirm_clear.set_pressed_no_signal(false)
	_status.text = "Modo de teste • jogo pausado enquanto o painel está aberto."
	_owns_pause = true
	get_tree().paused = true
	_root.show()
	_npc_debug.set("tracking_enabled", true)
	_npc_debug.set("panel_open", true)
	_npc_debug.queue_redraw()
	_refresh_npcs()
	_layout()

func _close() -> void:
	if is_instance_valid(_finance_panel): _finance_panel.call("close")
	if is_instance_valid(_shop_panel): _shop_panel.call("close")
	_stop_audio_preview()
	_root.hide()
	if is_instance_valid(_npc_debug):
		_npc_debug.set("panel_open", false)
		_npc_debug.queue_redraw()
	if _owns_pause:
		_owns_pause = false
		get_tree().paused = false

func _exit_tree() -> void:
	if _owns_pause and is_instance_valid(get_tree()):
		get_tree().paused = false
		_owns_pause = false

func _style(bg: String, border: String, width: int = 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(bg)
	s.border_color = Color(border)
	s.set_border_width_all(width)
	s.set_corner_radius_all(5)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s

func _build() -> void:
	_root = Control.new()
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	var theme := Theme.new()
	theme.default_font_size = 16
	for type in ["Label", "Button", "OptionButton", "CheckButton", "LineEdit", "ItemList", "TabContainer"]:
		theme.set_color("font_color", type, Color("#f9e4bf"))
	for state in ["normal", "hover", "pressed", "disabled"]:
		var bg: String = "#61402b" if state == "normal" else ("#805530" if state == "hover" else ("#97633c" if state == "pressed" else "#45362e"))
		for type in ["Button", "OptionButton"]:
			theme.set_stylebox(state, type, _style(bg, "#aa8050"))
	theme.set_stylebox("panel", "TabContainer", _style("#30251f", "#83613d"))
	theme.set_stylebox("panel", "ItemList", _style("#251c18", "#83613d"))
	theme.set_stylebox("normal", "LineEdit", _style("#251c18", "#83613d"))
	_root.theme = theme
	var shade := ColorRect.new()
	shade.color = Color(0.04, 0.025, 0.02, 0.68)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", _style("#3e2b20", "#d6a45d", 3))
	_root.add_child(_panel)
	_panel.minimum_size_changed.connect(_queue_layout)
	_panel.resized.connect(_queue_layout)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 12)
	_panel.add_child(margin)
	var main := VBoxContainer.new()
	main.add_theme_constant_override("separation", 8)
	margin.add_child(main)
	var header := HBoxContainer.new()
	main.add_child(header)
	var heading := _label(header, "MENU DE DESENVOLVEDOR", 22)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_button(header, "Fechar [F9]", _close)
	_tabs = TabContainer.new()
	_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_child(_tabs)
	_build_items()
	_build_player()
	_build_time()
	_build_world()
	_build_seasons()
	_build_farm()
	_build_trees()
	_build_audio()
	_build_animals()
	_build_companions()
	_build_constructions()
	_build_economy()
	_build_npcs()
	_tabs.tab_changed.connect(func(_index: int): _refresh_economy())
	_status = _label(main, "", 14)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.add_theme_color_override("font_color", Color("#e6bc83"))
	_layout()

func _queue_layout() -> void:
	if _layout_pending:
		return
	_layout_pending = true
	_layout.call_deferred()

func _layout() -> void:
	_layout_pending = false
	if not is_instance_valid(_panel):
		return
	var available: Vector2 = get_viewport().get_visible_rect().size
	# Containers podem impor um tamanho mínimo maior que a referência.
	# Ajustar a escala e centralizar pelo tamanho efetivo, não pelo nominal.
	var base := Vector2(820.0, 580.0)
	var minimum := _panel.get_combined_minimum_size()
	_panel.size = Vector2(maxf(base.x, minimum.x), maxf(base.y, minimum.y))
	var actual: Vector2 = _panel.size
	var usable := Vector2(maxf(1.0, available.x - 24.0), maxf(1.0, available.y - 24.0))
	var factor: float = minf(1.0, minf(usable.x / maxf(1.0, actual.x), usable.y / maxf(1.0, actual.y)))
	_panel.pivot_offset = Vector2.ZERO
	_panel.scale = Vector2.ONE * factor
	_panel.position = (available - actual * factor) / 2.0

func _label(parent: Node, value: String, font_size: int = 16) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	parent.add_child(label)
	return label

func _button(parent: Node, value: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = value
	button.pressed.connect(action)
	parent.add_child(button)
	return button

func _row(parent: Node) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)
	return row

func _tab(title: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = title
	# Não deixar o tamanho mínimo do conteúdo expandir o painel inteiro.
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.clip_contents = true
	_tabs.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 10)
	scroll.add_child(content)
	return content

func _spin(parent: Node, low: int, high: int, start: int) -> SpinBox:
	var spin := SpinBox.new()
	spin.min_value = low
	spin.max_value = high
	spin.step = 1
	spin.value = start
	spin.custom_minimum_size.x = 100
	parent.add_child(spin)
	return spin

func _build_items() -> void:
	var tab := _tab("Itens")
	_label(tab, "Adicionar diretamente ao inventário", 19)
	var filters := _row(tab)
	_search = LineEdit.new()
	_search.placeholder_text = "Buscar por nome ou ID..."
	_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filters.add_child(_search)
	_category = OptionButton.new()
	_category.custom_minimum_size.x = 160
	filters.add_child(_category)
	_search.text_changed.connect(func(_value: String): _filter_items())
	_category.item_selected.connect(func(_index: int): _filter_items())
	_items = ItemList.new()
	_items.custom_minimum_size.y = 245
	_items.fixed_icon_size = Vector2i(30, 30)
	_items.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_items.add_theme_constant_override("v_separation", 5)
	tab.add_child(_items)
	_items.item_selected.connect(_select_item)
	_selected = _label(tab, "Selecione um item.", 14)
	var controls := _row(tab)
	_label(controls, "Quantidade:")
	_quantity = _spin(controls, 1, 9999, 1)
	for amount in [1, 10, 99]:
		_button(controls, str(amount), _set_quantity.bind(amount))
	_grant = _button(controls, "Adicionar ao inventário", _give_item)
	_grant.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grant.disabled = true
	_items.item_activated.connect(func(_index: int): _give_item())

func _set_quantity(value: int) -> void:
	_quantity.value = value

func _build_categories() -> void:
	_category.clear()
	_category.add_item("Todas as categorias")
	var cats: Array[String] = []
	for id in _db:
		var data: Dictionary = _db[id]
		var category: String = str(data.get("category", "Outros"))
		if not cats.has(category):
			cats.append(category)
	cats.sort()
	for category in cats:
		_category.add_item(category)
	_category.select(0)

func _normalize(value: String) -> String:
	var result: String = value.to_lower()
	for pair in [["á", "a"], ["à", "a"], ["ã", "a"], ["â", "a"], ["é", "e"], ["ê", "e"], ["í", "i"], ["ó", "o"], ["ô", "o"], ["õ", "o"], ["ú", "u"], ["ç", "c"]]:
		result = result.replace(str(pair[0]), str(pair[1]))
	return result

func _filter_items() -> void:
	if not is_instance_valid(_items):
		return
	_items.clear()
	_ids.clear()
	_grant.disabled = true
	_selected.text = "Selecione um item."
	var query: String = _normalize(_search.text.strip_edges())
	var cat: String = _category.get_item_text(_category.selected) if _category.selected > 0 else ""
	var sorted: Array = _db.keys()
	sorted.sort_custom(func(a, b): return str(_db[a].get("name", a)).naturalnocasecmp_to(str(_db[b].get("name", b))) < 0)
	var ui: Node = _ui()
	for raw_id in sorted:
		var id: String = str(raw_id)
		var data: Dictionary = _db[id]
		var item_name: String = str(data.get("name", id))
		var category: String = str(data.get("category", "Outros"))
		if not cat.is_empty() and cat != category:
			continue
		if not query.is_empty() and not (_normalize(item_name).contains(query) or _normalize(id).contains(query)):
			continue
		var tex: Texture2D = null
		if is_instance_valid(ui) and ui.has_method("_item_texture"):
			tex = ui.call("_item_texture", id, data) as Texture2D
		_items.add_item("%s  •  %s" % [item_name, category], tex)
		_ids.append(id)
		_items.set_item_tooltip(_ids.size() - 1, id)
	_selected.text = "%d item(ns) encontrado(s)." % _ids.size()

func _select_item(index: int) -> void:
	if index < 0 or index >= _ids.size():
		return
	_selected.text = "Selecionado: %s | ID: %s" % [str(_db[_ids[index]].get("name", _ids[index])), _ids[index]]
	_grant.disabled = false

func _give_item() -> void:
	var selected: PackedInt32Array = _items.get_selected_items()
	if selected.is_empty() or selected[0] >= _ids.size():
		return
	var ui: Node = _ui()
	if not is_instance_valid(ui):
		_status.text = "Inventário indisponível."
		return
	var id: String = _ids[selected[0]]
	var amount: int = int(_quantity.value)
	var remaining: int = int(ui.call("add_item", id, amount))
	_status.text = "%s: %d/%d adicionado(s)." % [str(_db[id].get("name", id)), amount - remaining, amount]
	if remaining > 0:
		_status.text += " Sem espaço ou inventário bloqueado."

func _build_player() -> void:
	var tab := _tab("Jogador")
	_label(tab, "Status e recursos", 19)
	_stats = _label(tab, "", 16)
	var row := _row(tab)
	_button(row, "Restaurar tudo", _restore_all)
	for resource in ["hp", "mp", "energy"]:
		var names := {"hp": "Vida", "mp": "Mana", "energy": "Energia"}
		_button(row, "Restaurar " + str(names[resource]), _restore_one.bind(resource))
	row = _row(tab)
	_label(row, "Ouro:")
	var gold := _spin(row, 1, 1000000, 1000)
	_button(row, "Adicionar ouro", _add_gold.bind(gold))
	row = _row(tab)
	_label(row, "Experiência:")
	var xp := _spin(row, 1, 1000000, 100)
	_button(row, "Adicionar XP", _add_xp.bind(xp))
	_button(tab, "Subir 1 nível", _level_up)
	_label(tab, "As alterações usam o PlayerManager e seguem o salvamento normal.", 14)
	_label(tab, "EXP de habilidades e profissões", 19)
	var tree_row := _row(tab)
	_tree_choice = OptionButton.new()
	for label in SkillProgress.NAMES: _tree_choice.add_item(label)
	tree_row.add_child(_tree_choice)
	var tree_xp := _spin(tree_row, 1, 1000000, 100)
	_button(tree_row, "Adicionar EXP à árvore", _grant_tree_xp.bind(tree_xp))
	var reset_row := _row(tab)
	_button(reset_row, "Redistribuir pontos", _reset_tree.bind(true))
	_button(reset_row, "Zerar árvore (Nv. 1)", _reset_tree.bind(false))
	_label(tab, "Reset afeta somente a árvore selecionada; não altera a profissão.", 14)
	var prof_row := _row(tab)
	_profession_choice = OptionButton.new()
	for key in Professions.NAMES:
		_profession_choice.add_item(str(Professions.NAMES[key]))
		_profession_choice.set_item_metadata(_profession_choice.item_count - 1, str(key))
	prof_row.add_child(_profession_choice)
	var prof_xp := _spin(prof_row, 1, 1000000, 100)
	_button(prof_row, "Adicionar EXP à profissão", _grant_profession_xp.bind(prof_xp))
	_progress_info = _label(tab, "", 14)
	_progress_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tree_choice.item_selected.connect(func(_index: int): _refresh_progress_info())
	_profession_choice.item_selected.connect(func(_index: int): _refresh_progress_info())
	_refresh_progress_info()

func _refresh_progress_info() -> void:
	if not is_instance_valid(_progress_info): return
	var data := SkillProgress.snapshot(_tree_choice.selected)
	var needed := SkillProgress.xp_needed(int(data["level"]))
	var key := str(_profession_choice.get_item_metadata(_profession_choice.selected))
	var prof := Professions.status(key)
	_progress_info.text = "Árvore: Nv. %d | %d pontos | %s\nProfissão: Nv. %d | %s" % [int(data["level"]), int(data["points"]), "%d/%d EXP" % [int(data["xp"]), needed] if needed > 0 else "MAX", int(prof["level"]), "%d/%d EXP" % [int(prof["xp"]), int(prof["needed"])] if int(prof["needed"]) > 0 else "MAX"]

func _grant_tree_xp(amount: SpinBox) -> void:
	var result := SkillProgress.add_xp(_tree_choice.selected, int(amount.value))
	_refresh_progress_info()
	_status.text = "+%d EXP | Nível %d | +%d ponto(s)" % [int(result["gained"]), int(result["level"]), int(result["levels"])]

func _reset_tree(refund_only: bool) -> void:
	var category := _tree_choice.selected
	if not SkillProgress.reset(category, refund_only): return
	_refresh_progress_info()
	_status.text = "%s: %s" % [SkillProgress.NAMES[category], "pontos devolvidos" if refund_only else "árvore reiniciada no nível 1"]

func _grant_profession_xp(amount: SpinBox) -> void:
	var key := str(_profession_choice.get_item_metadata(_profession_choice.selected))
	var before: int = Professions.total_for(key)
	Professions.award(key, int(amount.value))
	_refresh_progress_info()
	_status.text = "%s: +%d EXP | Nível %d" % [Professions.NAMES[key], Professions.total_for(key) - before, Professions.level_for(key)]


func _add_gold(amount: SpinBox) -> void:
	var ok := Economy.credit(int(amount.value), "Teste Dev")
	_refresh_stats()
	_refresh_economy()
	_refresh_shop_quote()
	_status.text = "Ouro de teste registrado." if ok else "Ouro não adicionado: mundo indisponível ou limite atingido."

func _add_xp(amount: SpinBox) -> void:
	PlayerManager.add_xp(int(amount.value))
	_refresh_stats()
	_status.text = "Experiência adicionada."

func _refresh_stats() -> void:
	var d: Dictionary = PlayerManager.snapshot()
	_stats.text = "Nível %d   |   XP %d/%d   |   Ouro %d\nVida %d/%d   |   Mana %d/%d   |   Energia %d/%d" % [int(d.get("level", 1)), int(d.get("xp", 0)), int(d.get("xp_required", 0)), int(d.get("gold", 0)), int(d.get("hp", 0)), int(d.get("max_hp", 0)), int(d.get("mp", 0)), int(d.get("max_mp", 0)), int(d.get("energy", 0)), int(d.get("max_energy", 0))]

func _restore_one(resource: String) -> void:
	PlayerManager.restore(resource, PlayerManager.maximum(resource))
	_refresh_stats()
	_status.text = "Recurso restaurado."

func _restore_all() -> void:
	for resource in ["hp", "mp", "energy"]:
		PlayerManager.restore(resource, PlayerManager.maximum(resource))
	_refresh_stats()
	_status.text = "Vida, mana e energia restauradas."

func _level_up() -> void:
	var d: Dictionary = PlayerManager.snapshot()
	PlayerManager.add_xp(maxi(1, int(d.get("xp_required", 1)) - int(d.get("xp", 0))))
	_refresh_stats()
	_status.text = "Nível aumentado."

func _build_time() -> void:
	var tab := _tab("Tempo")
	_date_label = _label(tab, "", 19)
	var row := _row(tab)
	for amount in [10, 60, 360]:
		_button(row, "+%d min" % amount if amount == 10 else "+%d h" % floori(float(amount) / 60.0), _advance_minutes.bind(amount))
	_button(row, "+1 dia", _advance_day)
	row = _row(tab)
	_button(row, "Dormir agora (teste)", _test_sleep.bind(false))
	_button(row, "Simular desmaio às 02:00", _test_sleep.bind(true))
	_freeze = CheckButton.new()
	_freeze.text = "Congelar relógio mesmo após fechar o menu"
	_freeze.toggled.connect(_set_freeze)
	tab.add_child(_freeze)
	_label(tab, "Definir horário (sem avançar o dia)", 18)
	row = _row(tab)
	_hour = OptionButton.new()
	for i in range(6, 26):
		_hour.add_item("%02d h" % posmod(i, 24), posmod(i, 24))
	row.add_child(_hour)
	_minute = OptionButton.new()
	for i in range(0, 60, 10):
		_minute.add_item("%02d min" % i, i)
	row.add_child(_minute)
	_button(row, "Aplicar horário", _apply_time)
	row = _row(tab)
	for hour in [6, 12, 18, 23]:
		_button(row, "%02d:00" % hour, _preset_time.bind(hour))
	_label(tab, "Definir data (sem crescimento das plantas)", 18)
	row = _row(tab)
	_label(row, "Dia:")
	_day = _spin(row, 1, 28, 1)
	_season = OptionButton.new()
	for season in ["Primavera", "Verão", "Outono", "Inverno"]:
		_season.add_item(season)
	row.add_child(_season)
	_label(row, "Ano:")
	_year = _spin(row, 1, 9999, 1)
	_button(row, "Aplicar data", _apply_date)
	var hint := _label(tab, "Avançar dias simula a virada real: cultivos irrigados crescem e cocos renovam. Alterar data apenas reposiciona o calendário.", 14)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _sync_editors() -> void:
	var minute: int = int(_clock.get("minute_of_day"))
	_hour.select(clampi(floori(float(minute) / 60.0) - 6, 0, 19))
	_minute.select(floori(float(posmod(minute, 60)) / 10.0))
	_day.value = int(_clock.get("day"))
	_season.select(int(_clock.get("season_index")))
	_year.value = int(_clock.get("year"))
	_freeze.set_pressed_no_signal(bool(_clock.get("debug_time_frozen")))
	_ignore_seasons.set_pressed_no_signal(bool(_clock.get("debug_ignore_seasons")))
	_protect_crops.set_pressed_no_signal(bool(_clock.get("debug_protect_crops")))

func _refresh_clock() -> void:
	if not is_instance_valid(_date_label):
		return
	_date_label.text = "%s | Dia %d de %s | Ano %d | %s" % [str(_clock.call("weekday_name")), int(_clock.get("day")), str(_clock.call("season_name")), int(_clock.get("year")), str(_clock.call("formatted_time"))]
	if is_instance_valid(_weather_label):
		_weather_label.text = "Clima atual: " + str(_clock.get("weather"))
	if is_instance_valid(_farm_stats) and is_instance_valid(_root) and _root.visible:
		_refresh_farm_stats()

func _set_freeze(value: bool) -> void:
	_clock.set("debug_time_frozen", value)
	_status.text = "Relógio congelado." if value else "Relógio liberado."

func _advance_minutes(amount: int) -> void:
	_clock.call("debug_advance_minutes", amount)
	_sync_editors()
	_status.text = "Tempo avançado."

func _advance_day() -> void:
	_clock.call("advance_day")
	_sync_editors()
	_status.text = "Dia avançado pelo calendário real."

func _test_sleep(forced: bool) -> void:
	_close()
	if not bool(_clock.call("debug_sleep", forced)):
		_open()
		_status.text = "Não foi possível iniciar o sono."

func _apply_time() -> void:
	_clock.call("debug_set_time", _hour.get_selected_id(), _minute.get_selected_id())
	_sync_editors()
	_status.text = "Horário alterado."

func _preset_time(hour: int) -> void:
	_clock.call("debug_set_time", hour, 0)
	_sync_editors()
	_status.text = "Horário alterado."

func _apply_date() -> void:
	_clock.call("debug_set_date", int(_day.value), _season.selected, int(_year.value))
	_sync_editors()
	_status.text = "Data alterada, sem simular crescimento."

func _build_seasons() -> void:
	var tab := _tab("Estações")
	_label(tab, "Controle sazonal", 19)
	var row := _row(tab)
	var names: Array[String] = ["Primavera", "Verão", "Outono", "Inverno"]
	for i in range(names.size()):
		_button(row, names[i], _set_season.bind(i))
	_ignore_seasons = CheckButton.new()
	_ignore_seasons.text = "Ignorar restrições sazonais (plantio, crescimento e colheita)"
	_ignore_seasons.toggled.connect(_set_season_flag.bind("debug_ignore_seasons"))
	tab.add_child(_ignore_seasons)
	_protect_crops = CheckButton.new()
	_protect_crops.text = "Proteger plantas da morte sazonal"
	_protect_crops.toggled.connect(_set_season_flag.bind("debug_protect_crops"))
	tab.add_child(_protect_crops)
	var note := _label(tab, "Alterar estação aqui não avança dias nem mata plantas imediatamente. A próxima virada aplica as regras. Plantas protegidas ficam sem crescer fora da estação; ignorar restrições permite cultivá-las. A troca visual dos assets virá depois.", 14)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label(tab, "Tomate: verão | Cenoura: primavera/outono | Trigo: verão/outono", 14)

func _set_season(index: int) -> void:
	_clock.call("debug_set_date", int(_clock.get("day")), index, int(_clock.get("year")))
	_sync_editors()
	_status.text = "Estação alterada sem avançar dias."

func _set_season_flag(value: bool, flag: String) -> void:
	_clock.set(flag, value)
	_status.text = "Regra de teste atualizada; não será salva."

func _build_world() -> void:
	var tab := _tab("Mundo / Clima")
	_label(tab, "Agricultura", 19)
	_button(tab, "Encher todos os regadores do inventário", _refill_all)
	_label(tab, "Clima", 19)
	_weather_label = _label(tab, "Clima atual: " + str(_clock.get("weather")))
	var row := _row(tab)
	for weather in ["Ensolarado", "Chuva", "Tempestade", "Neve"]:
		_button(row, weather, _set_weather.bind(weather))
	_button(tab, "Testar relâmpago (fecha o menu)", _test_lightning)
	var lightning_note := _label(tab, "Selecione Tempestade antes de testar. O raio é visual e não causa dano.", 14)
	lightning_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var note := _label(tab, "Chuva e tempestade irrigam todo o solo arado. Neve é visual. O próximo dia sorteia um novo clima; estes botões não avançam o calendário.", 14)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _refill_all() -> void:
	var ui: Node = _ui()
	if not is_instance_valid(ui):
		_status.text = "Inventário indisponível."
		return
	var manager: Object = ui.get("manager")
	if not is_instance_valid(manager):
		return
	var inventory: Array = manager.get("inventory")
	var count: int = 0
	for i in range(inventory.size()):
		var item: Dictionary = inventory[i]
		var id: String = str(item.get("id", ""))
		var capacity: int = int(manager.call("water_capacity", id))
		if capacity > 0 and int(manager.call("water_amount", item)) < capacity:
			if bool(manager.call("set_water", i, id, capacity)):
				count += 1
	ui.call("_refresh_all")
	_status.text = "%d regador(es) reabastecido(s)." % count


func _set_weather(value: String) -> void:
	_clock.call("debug_set_weather", value)
	_refresh_clock()
	_status.text = "Clima alterado para %s." % value


func _test_lightning() -> void:
	if str(_clock.get("weather")) != "Tempestade":
		_status.text = "Selecione Tempestade antes de testar um raio."
		return
	if bool(_clock.call("debug_trigger_lightning")):
		_close()
	else:
		_status.text = "Aguarde o clarão anterior terminar e tente novamente."


func _build_farm() -> void:
	var tab := _tab("Agricultura")
	_label(tab, "Solo e cultivos do mapa atual", 19)
	_farm_stats = _label(tab, "", 16)
	_farm_save_status = _label(tab, "", 14)
	_farm_save_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_button(tab, "Irrigar todo o solo arado", _farm_action.bind("water"))
	var row := _row(tab)
	_button(row, "Amadurecer todas", _farm_action.bind("mature"))
	_button(row, "Avançar um estágio", _farm_action.bind("stage"))
	_button(tab, "Reviver plantas mortas", _farm_action.bind("revive"))
	var hint := _label(tab, "Crescimento de teste não avança o calendário. Reviver não altera a estação; as regras normais voltam a valer na próxima virada.", 14)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_farm_confirm_clear = CheckButton.new()
	_farm_confirm_clear.text = "Confirmar próxima ação destrutiva"
	tab.add_child(_farm_confirm_clear)
	row = _row(tab)
	_button(row, "Limpar plantações", _farm_action.bind("clear_crops"))
	_button(row, "Restaurar solo original", _farm_action.bind("clear_soil"))
	_button(tab, "Salvar mundo agora (inclui agricultura)", _force_farm_save)

func _active_farm() -> Node:
	var controller: Node = _clock.get_parent()
	controller.call("_ensure_farm")
	return controller.get("_farm") as Node

func _refresh_farm_stats() -> void:
	var farm: Node = _active_farm()
	if not is_instance_valid(farm):
		_farm_stats.text = "Agricultura indisponível neste mapa."
		_farm_save_status.text = "Sem camada Ground compatível."
		return
	var stats: Dictionary = farm.call("debug_farm_stats")
	_farm_stats.text = "Arados: %d | Irrigados: %d | Plantados: %d\nMaduros: %d | Mortos: %d" % [int(stats["soil"]), int(stats["wet"]), int(stats["planted"]), int(stats["mature"]), int(stats["dead"])]
	var reason: String = str(farm.call("persistence_status"))
	_farm_save_status.text = "Persistência disponível. Grave pelo menu de pausa ou pelo botão abaixo." if reason.is_empty() else reason

func _farm_action(action: String) -> void:
	var farm: Node = _active_farm()
	if not is_instance_valid(farm):
		_status.text = "Agricultura indisponível."
		return
	if action in ["clear_crops", "clear_soil"]:
		if not _farm_confirm_clear.button_pressed:
			_status.text = "Marque a confirmação antes de limpar. Não há devolução de sementes."
			return
		_farm_confirm_clear.set_pressed_no_signal(false)
	var count: int = int(farm.call("debug_farm_action", action))
	_refresh_farm_stats()
	_status.text = "%d terreno(s)/plantação(ões) alterado(s)." % count if count >= 0 else "Ação indisponível."

func _force_farm_save() -> void:
	var farm: Node = _active_farm()
	if not is_instance_valid(farm):
		_status.text = "Agricultura indisponível."
		return
	if not bool(farm.call("commit_farm_snapshot")):
		_status.text = "Não foi possível salvar: " + str(farm.call("persistence_status"))
		return
	# Reutiliza o salvamento normal, incluindo posição do personagem.
	var world: Node = _clock.get_parent().get_parent().get_parent()
	for child in world.get_children():
		if child.has_method("save_game"):
			var result: int = int(child.call("save_game"))
			_status.text = "Mundo e agricultura salvos." if result == OK else "Erro ao salvar: " + error_string(result)
			return
	_status.text = "Gerenciador de pausa não localizado. Use o salvamento normal."


func _build_trees() -> void:
	var tab := _tab("Recursos")
	_label(tab, "Árvores e tocos", 19)
	_tree_stats = _label(tab, "")
	_tree_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sapling_stats = _label(tab, "Mudas: 0")
	_button(tab, "Amadurecer mudas do mapa", _mature_saplings)
	_label(tab, "Mineração", 19)
	_ore_stats = _label(tab, "")
	_ore_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label(tab, "Vegetação", 19)
	_vegetation_stats = _label(tab, "")
	_vegetation_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_button(tab, "Atualizar contagem", _refresh_tree_stats)
	_button(tab, "Renovar cocos do mapa", _renew_all_cocos)
	_button(tab, "Salvar mundo agora", _save_tree_world)
	var note := _label(tab, "Apenas recursos carregados. Árvores, tocos, minérios, arbustos e grama alta são persistidos. Regeneração por dias ainda não está ativa.", 14)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _refresh_tree_stats() -> void:
	var trees: int = 0
	var stumps: int = 0
	var damaged: int = 0
	var palms: int = 0
	var empty_palms: int = 0
	var unsavable: int = 0
	for resource in get_tree().get_nodes_in_group("tool_resources"):
		if not is_instance_valid(resource) or resource.is_queued_for_deletion():
			continue
		if not resource.has_method("tree_persistence_available"):
			continue
		var kind: int = int(resource.get("visual_kind"))
		if kind != 1 and kind != 2:
			continue
		if kind == 1:
			trees += 1
		else:
			stumps += 1
		if int(resource.get("_hp")) < int(resource.get("resistance")):
			damaged += 1
		if resource.has_method("renew_daily_fruit"):
			palms += 1
			if not bool(resource.get("_fruit_ready")):
				empty_palms += 1
		if not bool(resource.call("tree_persistence_available")):
			unsavable += 1
	_tree_stats.text = "Árvores: %d  |  Tocos: %d  |  Danificados: %d\nCoqueiros: %d  |  Sem cocos: %d\nSem persistência disponível: %d" % [trees, stumps, damaged, palms, empty_palms, unsavable]
	_refresh_saplings()
	_refresh_ore_stats()
	_refresh_vegetation_stats()

func _refresh_ore_stats() -> void:
	if not is_instance_valid(_ore_stats):
		return
	var available: int = 0
	var damaged: int = 0
	var destroyed: int = 0
	var unsavable: int = 0
	for resource in get_tree().get_nodes_in_group("persistent_ore_nodes"):
		if not is_instance_valid(resource) or resource.is_queued_for_deletion() or not resource.has_method("ore_persistence_available"):
			continue
		if bool(resource.get("_broken")):
			destroyed += 1
		else:
			available += 1
			if int(resource.get("_hp")) < int(resource.get("resistance")):
				damaged += 1
		if not bool(resource.call("ore_persistence_available")):
			unsavable += 1
	_ore_stats.text = "Disponíveis: %d | Danificados: %d | Destruídos: %d\nSem persistência disponível: %d" % [available, damaged, destroyed, unsavable]

func _renew_all_cocos() -> void:
	var count: int = 0
	for resource in get_tree().get_nodes_in_group("tool_resources"):
		if is_instance_valid(resource) and not resource.is_queued_for_deletion() and resource.has_method("renew_daily_fruit") and not bool(resource.get("_falling")) and not bool(resource.get("_fruit_ready")):
			resource.call("renew_daily_fruit")
			count += 1
	_refresh_tree_stats()
	_status.text = "%d coqueiro(s) renovado(s)." % count

func _save_tree_world() -> void:
	if str(Saves.current.get("id", "")).is_empty():
		_status.text = "Sessão de teste sem mundo salvo."
		return
	var world: Node = _clock.get_parent().get_parent().get_parent()
	for child in world.get_children():
		if child.has_method("save_game"):
			var result: int = int(child.call("save_game"))
			_status.text = "Mundo salvo." if result == OK else "Erro ao salvar: " + error_string(result)
			return
	_status.text = "Gerenciador de pausa não localizado. Use o salvamento normal."


func _refresh_vegetation_stats() -> void:
	if not is_instance_valid(_vegetation_stats):
		return
	var bushes: int = 0
	var grass: int = 0
	var cut_bushes: int = 0
	var cut_grass: int = 0
	var damaged: int = 0
	var unsavable: int = 0
	for resource in get_tree().get_nodes_in_group("persistent_vegetation_nodes"):
		if not is_instance_valid(resource) or resource.is_queued_for_deletion() or not resource.has_method("vegetation_persistence_available"):
			continue
		var is_grass: bool = bool(resource.get("walk_through"))
		if bool(resource.get("_broken")):
			if is_grass:
				cut_grass += 1
			else:
				cut_bushes += 1
		else:
			if is_grass:
				grass += 1
			else:
				bushes += 1
			if int(resource.get("_hp")) < int(resource.get("resistance")):
				damaged += 1
		if not bool(resource.call("vegetation_persistence_available")):
			unsavable += 1
	_vegetation_stats.text = "Arbustos: %d | Cortados: %d\nGrama alta: %d | Cortada: %d\nDanificados: %d | Sem persistência: %d" % [bushes, cut_bushes, grass, cut_grass, damaged, unsavable]

func _refresh_saplings() -> void:
	var farm: Node = _active_farm()
	var planting: Node = farm.get("tree_planting") as Node if is_instance_valid(farm) else null
	if is_instance_valid(_sapling_stats):
		_sapling_stats.text = "Mudas em crescimento: %d" % int(planting.call("young_count")) if is_instance_valid(planting) else "Mudas indisponíveis."

func _mature_saplings() -> void:
	var farm: Node = _active_farm()
	var planting: Node = farm.get("tree_planting") as Node if is_instance_valid(farm) else null
	if not is_instance_valid(planting):
		_status.text = "Sistema de mudas indisponível."
		return
	var count: int = int(planting.call("debug_mature"))
	_refresh_tree_stats()
	_status.text = "%d muda(s) amadurecida(s). Locais ocupados aguardam." % count


func _sound_manager() -> Node:
	return get_tree().get_first_node_in_group("world_sound_manager")

func _build_audio() -> void:
	var tab := _tab("Áudio")
	_label(tab, "Teste individual de efeitos sonoros", 19)
	_label(tab, "Os sons respeitam os volumes de Configurações > Áudio.", 14)
	_audio_list = ItemList.new()
	_audio_list.custom_minimum_size.y = 200
	tab.add_child(_audio_list)
	_audio_list.item_selected.connect(_audio_selection)
	_audio_list.item_activated.connect(func(_index: int): _play_audio_preview())
	_audio_details = _label(tab, "Selecione um som.", 14)
	_audio_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_audio_variation = CheckButton.new()
	_audio_variation.text = "Aplicar variação de tom e volume"
	tab.add_child(_audio_variation)
	var controls := _row(tab)
	_button(controls, "Reproduzir", _play_audio_preview)
	_button(controls, "Parar", _stop_audio_preview)
	_button(controls, "Atualizar lista", _refresh_audio)
	_label(tab, "Novas categorias serão adicionadas conforme os efeitos forem integrados.", 14)
	_tabs.tab_changed.connect(_audio_tab_changed)
	_refresh_audio()

func _refresh_audio() -> void:
	if not is_instance_valid(_audio_list):
		return
	_audio_list.clear()
	_audio_details.text = "Selecione um som."
	var manager: Node = _sound_manager()
	if not is_instance_valid(manager):
		_audio_details.text = "Gerenciador de áudio indisponível."
		return
	var entries: Dictionary = manager.call("catalog")
	var ids: Array = entries.keys()
	ids.sort()
	for key in ids:
		var entry: Dictionary = entries[key]
		var paths: Array = entry.get("paths", [])
		for index in range(paths.size()):
			var suffix: String = " (%d/%d)" % [index + 1, paths.size()] if paths.size() > 1 else ""
			var caption: String = "%s • %s%s" % [entry.get("category", "Outros"), entry.get("label", key), suffix]
			var item_index: int = _audio_list.add_item(caption)
			_audio_list.set_item_metadata(item_index, {"id": str(key), "variant": index, "bus": str(entry.get("bus", "SFX")), "path": str(paths[index])})
	if _audio_list.item_count > 0:
		_audio_list.select(0)
		_audio_selection(0)

func _audio_selection(index: int) -> void:
	var info: Dictionary = _audio_list.get_item_metadata(index)
	_audio_details.text = "Canal: %s | Arquivo: %s" % [info["bus"], str(info["path"]).get_file()]

func _play_audio_preview() -> void:
	var selected_indices: PackedInt32Array = _audio_list.get_selected_items()
	var manager: Node = _sound_manager()
	if selected_indices.is_empty() or not is_instance_valid(manager):
		_status.text = "Selecione um som disponível."
		return
	var info: Dictionary = _audio_list.get_item_metadata(selected_indices[0])
	if bool(manager.call("preview_sound", info["id"], info["variant"], _audio_variation.button_pressed)):
		_status.text = "Reproduzindo: %s (canal %s)." % [_audio_list.get_item_text(selected_indices[0]), info["bus"]]
	else:
		_status.text = "Som indisponível. Confira o arquivo e o canal de áudio."

func _stop_audio_preview() -> void:
	var manager: Node = _sound_manager()
	if is_instance_valid(manager):
		manager.call("stop_preview")

func _audio_tab_changed(index: int) -> void:
	if _tabs.get_tab_title(index) != "Áudio":
		_stop_audio_preview()

# Animais V1.1: os registros são exibidos também no mapa de testes.
func _build_animals() -> void:
	var tab := _tab("Animais")
	_label(tab, "Criação de animais • testes V1.5", 19)
	var hint := _label(tab, "Registros persistentes. Animais usam as instalações concluídas e seus interiores.", 14)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_animal_summary = _label(tab, "", 15)
	_label(tab, "Contrate e conclua as instalações na aba Construções antes de cadastrar novos animais.", 14).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var create := _row(tab)
	_animal_species = OptionButton.new()
	_animal_species.add_item("Galinha")
	_animal_species.set_item_metadata(0, "chicken")
	_animal_species.add_item("Vaca")
	_animal_species.set_item_metadata(1, "cow")
	create.add_child(_animal_species)
	_animal_name = LineEdit.new()
	_animal_name.placeholder_text = "Nome (opcional)"
	_animal_name.max_length = 24
	_animal_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	create.add_child(_animal_name)
	_animal_adult = CheckButton.new()
	_animal_adult.text = "Adulto"
	create.add_child(_animal_adult)
	_button(create, "Cadastrar", _create_test_animal)
	_animal_list = ItemList.new()
	_animal_list.custom_minimum_size.y = 130
	_animal_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tab.add_child(_animal_list)
	_animal_list.item_selected.connect(func(_index: int): _refresh_animal_details())
	_animal_details = _label(tab, "Selecione um animal.", 14)
	_animal_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var actions := _row(tab)
	_animal_remove_confirm = CheckButton.new()
	_animal_remove_confirm.text = "Confirmar remoção"
	actions.add_child(_animal_remove_confirm)
	_button(actions, "Remover selecionado", _remove_test_animal)
	_button(actions, "+1 dia", _advance_day)
	_button(actions, "Salvar mundo", _save_tree_world)
	_button(tab, "Dar carinho ao selecionado (teste)", func(): _animal_action(ANIMALS.pet_animal(_selected_animal_id())))
	_button(tab, "Avançar fase do selecionado (teste)", func(): _animal_action(ANIMALS.advance_life_stage_for_test(_selected_animal_id())))

func _selected_animal_id() -> String:
	var selected := _animal_list.get_selected_items()
	return "" if selected.is_empty() else str(_animal_list.get_item_metadata(selected[0]))

func _refresh_animals() -> void:
	if not is_instance_valid(_animal_list): return
	var previous := _selected_animal_id()
	_animal_list.clear()
	var state := ANIMALS.snapshot()
	if state.is_empty():
		_animal_summary.text = "Registro indisponível. Nenhum dado será sobrescrito."
		_animal_details.text = "Sem mundo ativo ou dados inválidos."
		return
	var coop_level := int(state["buildings"]["coop"]["level"])
	var barn_level := int(state["buildings"]["barn"]["level"])
	_animal_summary.text = "Galinheiro: Nv. %d (%d/%d)  |  Estábulo: Nv. %d (%d/%d)" % [coop_level, ANIMALS.occupancy("coop"), ANIMAL_DB.capacity(coop_level), barn_level, ANIMALS.occupancy("barn"), ANIMAL_DB.capacity(barn_level)]
	for home in ["coop", "barn"]:
		var supply := ANIMALS.supply_info(home)
		_animal_summary.text += "\n%s: trigo %d/%d | água %d/%d" % [ANIMAL_DB.BUILDINGS[home], supply["food"], supply["capacity"], supply["water"], supply["capacity"]]
	for id in state["animals"]:
		var animal: Dictionary = state["animals"][id]
		var info := ANIMAL_DB.species_info(str(animal["species"]))
		_animal_list.add_item("%s • %s • %s • %d dias" % [animal["name"], info["name"], ANIMAL_DB.life_stage(str(animal["species"]), animal), animal["age_days"]])
		var index := _animal_list.item_count - 1
		_animal_list.set_item_metadata(index, id)
		if str(id) == previous: _animal_list.select(index)
	_refresh_animal_details()

func _refresh_animal_details() -> void:
	var id := _selected_animal_id()
	var state := ANIMALS.snapshot()
	if state.is_empty() or not state["animals"].has(id):
		_animal_details.text = "Selecione um animal."
		return
	var a: Dictionary = state["animals"][id]
	var growth := ANIMAL_DB.growth_info(str(a["species"]), a)
	var stage := str(growth["stage"])
	_animal_details.text = "%s | %s | %s | %s\nIdade: %d dias • Saciedade: %d • Água: %d • Felicidade: %d • Saúde: %d • Amizade: %d" % [id, a["name"], stage, ANIMAL_DB.BUILDINGS[a["building"]], a["age_days"], a["satiety"], a["hydration"], a["happiness"], a["health"], a["friendship"]]

	if not bool(growth["adult"]):
		_animal_details.text += "\nDesenvolvimento: %d/%d dias com comida e água" % [growth["days"], growth["goal"]]
	_animal_details.text += "\nAlimentado hoje: %s | Carinho hoje: %s | Estado: %s" % ["Sim" if bool(a.get("fed_today", false)) else "Não", "Sim" if bool(a.get("petted_today", false)) else "Não", ANIMALS.health_status(int(a["health"]))]

	_animal_details.text += "\nProdução: " + ANIMALS.product_status(a)

func _animal_action(result: Dictionary) -> void:
	_status.text = str(result.get("message", "Ação indisponível."))
	_refresh_animals()

func _create_test_animal() -> void:
	var result := ANIMALS.create_animal(str(_animal_species.get_item_metadata(_animal_species.selected)), _animal_name.text, _animal_adult.button_pressed)
	if bool(result.get("ok", false)): _animal_name.clear()
	_animal_action(result)

func _remove_test_animal() -> void:
	if not _animal_remove_confirm.button_pressed:
		_status.text = "Marque a confirmação para remover um animal."
		return
	_animal_action(ANIMALS.remove_animal(_selected_animal_id()))
	_animal_remove_confirm.set_pressed_no_signal(false)

func _on_animal_day_changed(_day_index: int) -> void:
	if is_instance_valid(_root) and _root.visible:
		_refresh_animals()
		_refresh_buildings()

# Construções V1.2.0: substitui temporariamente NPC e bancada.
func _build_constructions() -> void:
	var tab := _tab("Construções")
	_label(tab, "Construções da fazenda • testes V1.2.7", 19)
	var hint := _label(tab, "Simulação sem cobrança. Use a bancada para posicionar no mapa. Melhorias exigem uma instalação física concluída.", 14)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_building_choice = OptionButton.new()
	for id in BUILDING_DB.DEFINITIONS:
		_building_choice.add_item(str(BUILDING_DB.DEFINITIONS[id]["name"]))
		_building_choice.set_item_metadata(_building_choice.item_count - 1, id)
	tab.add_child(_building_choice)
	_building_choice.select(0)
	_building_choice.item_selected.connect(func(_index: int): _refresh_buildings())
	_building_contract = _button(tab, "Simular contratação (gratuita)", func(): _building_action(CONSTRUCTIONS.register_contract(_selected_building())))
	var coords := _row(tab)
	_label(coords, "Célula X:", 14)
	_building_x = _spin(coords, -1000, 1000, 10)
	_label(coords, "Y:", 14)
	_building_y = _spin(coords, -1000, 1000, 10)
	_building_start = _button(tab, "Simular posicionamento e iniciar obra", _start_test_building)
	_building_upgrade = _button(tab, "Contratar melhoria (teste gratuito)", func(): _building_action(CONSTRUCTIONS.register_upgrade(_selected_building())))
	_building_summary = _label(tab, "", 16)
	_building_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var actions := _row(tab)
	_button(actions, "+1 dia", _advance_day)
	_button(actions, "Salvar mundo", _save_tree_world)

func _selected_building() -> String:
	return str(_building_choice.get_item_metadata(_building_choice.selected))

func _start_test_building() -> void:
	_building_action(CONSTRUCTIONS.begin_construction(_selected_building(), Vector2i(int(_building_x.value), int(_building_y.value))))

func _building_action(result: Dictionary) -> void:
	_status.text = str(result.get("message", "Ação indisponível."))
	_refresh_buildings()
	_refresh_animals()

func _refresh_buildings() -> void:
	if not is_instance_valid(_building_summary): return
	var state := CONSTRUCTIONS.snapshot()
	if state.is_empty():
		_building_summary.text = "Mundo indisponível ou dados inválidos."
		_building_contract.disabled = true
		_building_start.disabled = true
		_building_upgrade.disabled = true
		return
	var selected: Dictionary = state[_selected_building()]
	_building_contract.disabled = selected["status"] != "unowned"
	_building_start.disabled = selected["status"] != "purchased"
	_building_upgrade.disabled = selected["status"] != "ready" or int(selected["level"]) >= 3 or bool(selected["site"].get("provisional", true)) or bool(selected.get("upgrading", false))
	var lines := PackedStringArray()
	for id in state:
		var record: Dictionary = state[id]
		var line := "%s — %s" % [record["name"], record["status_name"]]
		match str(record["status"]):
			"purchased": line += "\n  Prazo: %d dias após posicionar." % record["days_total"]
			"building": line += "\n  %s • %d%% • %d dia(s) restante(s)" % [record["stage_name"], record["progress"], record["days_remaining"]]
			"ready": line += "\n  Nível %d • 100%%" % record["level"]
			"legacy_ready": line += "\n  Nível %d • sem posição física (save anterior)" % record["level"]
		if bool(record.get("upgrading", false)):
			line += "\n  Melhoria Nv. %d: %d%% • %d dia(s) restante(s)" % [record["upgrade_target"], record["upgrade_progress"], record["upgrade_remaining"]]
		var site: Dictionary = record["site"]
		if not site.is_empty(): line += "\n  Âncora de teste: (%d, %d)" % [int(site["x"]), int(site["y"])]
		lines.append(line)
	_building_summary.text = "\n\n".join(lines)

func _build_companions() -> void:
	var tab := _tab("Companhia")
	_label(tab, "Animais de estimação e montaria", 19)
	_label(tab, "Aquisição provisória e gratuita para testes. Não ocupa vagas de produção.", 14).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_companion_summary = _label(tab, "", 16)
	_button(tab, "Adotar cachorro", func(): _adopt_companion("dog"))
	_button(tab, "Adquirir cavalo", func(): _adopt_companion("horse"))
	_label(tab, "Use a tecla de interação perto do animal. Shift + interação alterna seguir/esperar do cachorro.", 14).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_button(tab, "Salvar mundo", _save_tree_world)

func _adopt_companion(kind: String) -> void:
	_status.text = "Companheiro adquirido." if COMPANION_DATA.adopt(kind) else "Já adquirido ou mundo indisponível."
	_refresh_companions()

func _refresh_companions() -> void:
	if not is_instance_valid(_companion_summary): return
	var dog := COMPANION_DATA.record("dog")
	var horse := COMPANION_DATA.record("horse")
	_companion_summary.text = "Cachorro: %s\nCavalo: %s" % ["Amizade %d/100" % int(dog.get("friendship", 0)) if not dog.is_empty() else "Não adotado", "Adquirido" if not horse.is_empty() else "Não adquirido"]


func _build_economy() -> void:
	var tab := _tab("Economia")
	_label(tab, "Preços de referência e saldo", 19)
	_economy_item = OptionButton.new()
	_economy_item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab.add_child(_economy_item)
	var ids := Economy.item_ids()
	ids.sort_custom(func(a, b): return Economy.item_name(str(a)).naturalnocasecmp_to(Economy.item_name(str(b))) < 0)
	for raw_id in ids:
		var id := str(raw_id)
		_economy_item.add_item(Economy.item_name(id))
		_economy_item.set_item_metadata(_economy_item.item_count - 1, id)
	var row := _row(tab)
	_label(row, "Qualidade:")
	_economy_grade = OptionButton.new()
	for grade in ["Normal", "Superior", "Excelente"]: _economy_grade.add_item(grade)
	row.add_child(_economy_grade)
	_label(row, "Quantidade:")
	_economy_amount = _spin(row, 1, 9999, 1)
	_economy_info = _label(tab, "", 16)
	_economy_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_economy_item.item_selected.connect(func(_index: int): _refresh_economy())
	_economy_grade.item_selected.connect(func(_index: int): _refresh_economy())
	_economy_amount.value_changed.connect(func(_value: float): _refresh_economy())
	_label(tab, "Teste de movimentação de ouro (não movimenta itens)", 19)
	row = _row(tab)
	_economy_gold = _spin(row, 1, 1000000, 100)
	_button(row, "Creditar teste", _economy_test.bind(true))
	_button(row, "Debitar teste", _economy_test.bind(false))
	var note := _label(tab, "As movimentações de teste alteram o saldo e os totais do mundo. Preços de compra são referências, não disponibilidade em lojas.", 14)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_button(tab, "Histórico financeiro", _open_finance_panel)
	_build_shop_controls(tab)
	_refresh_economy()

func _refresh_economy() -> void:
	if not is_instance_valid(_economy_info) or _economy_item.selected < 0: return
	var id := str(_economy_item.get_item_metadata(_economy_item.selected))
	var stack := {"id": id, "animal_quality": _economy_grade.get_item_text(_economy_grade.selected)}
	var quantity := int(_economy_amount.value)
	var unit := Economy.sell_price(stack)
	var buy := Economy.buy_price(id)
	var totals := Economy.snapshot()
	var purchase := "%d G/un. | Total %d G" % [buy, Economy.quote_purchase(id, quantity)] if buy > 0 else "Sem preço de compra padrão"
	_economy_info.text = "Qualidade aplicada: %s\nVenda: %d G/un. | Total %d G\nCompra: %s\nSaldo: %d G | Entradas: %d G | Saídas: %d G" % [Economy.quality(stack), unit, Economy.quote_sale(stack, quantity), purchase, Economy.balance(), int(totals["earned"]), int(totals["spent"])]

func _economy_test(income: bool) -> void:
	var amount := int(_economy_gold.value)
	var ok := Economy.credit(amount, "Teste Dev") if income else Economy.debit(amount, "Teste Dev")
	_status.text = "Movimentação de teste registrada." if ok else "Movimentação recusada: saldo ou valor inválido."
	_refresh_economy()
	_refresh_stats()
	_refresh_shop_quote()


func _build_shop_controls(tab: VBoxContainer) -> void:
	_label(tab, "Lojas — transações de teste", 19)
	_shop_choice = OptionButton.new()
	tab.add_child(_shop_choice)
	for raw_id in Economy.shop_ids():
		var id := str(raw_id)
		_shop_choice.add_item(str(Economy.shop_catalog(id).get("name", id)))
		_shop_choice.set_item_metadata(_shop_choice.item_count - 1, id)
	_button(tab, "Abrir interface da loja", _open_shop_panel)
	_label(tab, "Comprar da loja:")
	_shop_buy_item = OptionButton.new()
	tab.add_child(_shop_buy_item)
	_label(tab, "Vender do inventário (pilha específica):")
	_shop_sell_item = OptionButton.new()
	tab.add_child(_shop_sell_item)
	var row := _row(tab)
	_label(row, "Quantidade:")
	_shop_amount = _spin(row, 1, 9999, 1)
	_button(row, "Comprar", _shop_trade.bind(false))
	_button(row, "Vender", _shop_trade.bind(true))
	_button(row, "Atualizar lista", _refresh_shop_catalog)
	_shop_info = _label(tab, "", 14)
	_shop_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_shop_choice.item_selected.connect(func(_index: int): _refresh_shop_catalog())
	_shop_buy_item.item_selected.connect(func(_index: int): _refresh_shop_quote())
	_shop_sell_item.item_selected.connect(func(_index: int): _refresh_shop_quote())
	_shop_amount.value_changed.connect(func(_value: float): _refresh_shop_quote())
	var note := _label(tab, "As compras e vendas são reais. Reposição diária; pagamento imediato. A caixa de vendas é independente.", 14)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_refresh_shop_catalog()

func _shop_id() -> String:
	if not is_instance_valid(_shop_choice) or _shop_choice.selected < 0: return ""
	return str(_shop_choice.get_item_metadata(_shop_choice.selected))

func _refresh_shop_catalog() -> void:
	if not is_instance_valid(_shop_info): return
	var id := _shop_id()
	var catalog := Economy.shop_catalog(id)
	_shop_buy_item.clear()
	_shop_sell_item.clear()
	for raw_item in catalog.get("buy", []):
		var item_id := str(raw_item)
		var available := Economy.shop_stock(id, item_id)
		var status := "Estoque %d" % available if Economy.shop_in_season(item_id) else "Fora de estação"
		if not Economy.shop_unlocked(id, item_id): status = "Requer %d corações" % Economy.shop_required_hearts(id, item_id)
		_shop_buy_item.add_item("%s • %d G • %s" % [Economy.item_name(item_id), Economy.shop_unit_price(id, item_id), status])
		_shop_buy_item.set_item_metadata(_shop_buy_item.item_count - 1, item_id)
	var ui := _ui()
	if is_instance_valid(ui):
		var inv: Object = ui.get("manager")
		if is_instance_valid(inv):
			var slots: Array = inv.get("inventory")
			for i in range(slots.size()):
				var stack: Dictionary = slots[i]
				var price := Economy.shop_quote_sell(id, stack)
				if price <= 0: continue
				_shop_sell_item.add_item("%d: %s ×%d (%s) • %d G" % [i + 1, Economy.item_name(str(stack["id"])), int(stack["quantity"]), Economy.quality(stack), price])
				_shop_sell_item.set_item_metadata(_shop_sell_item.item_count - 1, {"index": i, "stack": stack.duplicate(true)})
	if _shop_buy_item.item_count > 0: _shop_buy_item.select(0)
	if _shop_sell_item.item_count > 0: _shop_sell_item.select(0)
	_shop_buy_item.disabled = _shop_buy_item.item_count == 0
	_shop_sell_item.disabled = _shop_sell_item.item_count == 0
	_refresh_shop_quote()

func _refresh_shop_quote() -> void:
	if not is_instance_valid(_shop_info): return
	var amount := int(_shop_amount.value)
	var id := _shop_id()
	var buy := 0
	var sale := 0
	if _shop_buy_item.selected >= 0:
		buy = Economy.shop_quote_buy(id, str(_shop_buy_item.get_item_metadata(_shop_buy_item.selected)), amount)
	if _shop_sell_item.selected >= 0:
		var entry: Dictionary = _shop_sell_item.get_item_metadata(_shop_sell_item.selected)
		var stack: Dictionary = entry["stack"]
		if amount <= int(stack.get("quantity", 0)): sale = Economy.shop_quote_sell(id, stack, amount)
	_shop_info.text = "Compra: %s | Venda: %s | Saldo: %d G" % ["%d G" % buy if buy > 0 else "—", "%d G" % sale if sale > 0 else "—", Economy.balance()]

func _shop_trade(selling: bool) -> void:
	var ui := _ui()
	if not is_instance_valid(ui) or bool(ui.get("dragging")): return
	var inv = ui.get("manager")
	if not is_instance_valid(inv): return
	var amount := int(_shop_amount.value)
	var error := "Selecione um produto."
	if selling and _shop_sell_item.selected >= 0:
		var entry: Dictionary = _shop_sell_item.get_item_metadata(_shop_sell_item.selected)
		error = Economy.shop_sell(inv, _shop_id(), int(entry["index"]), entry["stack"], amount)
	elif not selling and _shop_buy_item.selected >= 0:
		error = Economy.shop_buy(inv, _shop_id(), str(_shop_buy_item.get_item_metadata(_shop_buy_item.selected)), amount)
	_status.text = "Transação concluída." if error.is_empty() else error
	if error.is_empty(): ui.call("_refresh_all")
	_refresh_shop_catalog()
	_refresh_economy()
	_refresh_stats()

func _open_shop_panel() -> void:
	if is_instance_valid(_shop_panel): return
	var ui := _ui()
	if not is_instance_valid(ui) or bool(ui.get("dragging")) or _shop_id().is_empty(): return
	var panel := SHOP_PANEL.new()
	_shop_panel = panel
	_root.add_child(panel)
	panel.closed.connect(_on_shop_panel_closed)
	panel.setup(ui, _shop_id())
	_panel.hide()

func _on_shop_panel_closed() -> void:
	_shop_panel = null
	_panel.show()
	_refresh_shop_catalog()
	_refresh_economy()
	_refresh_stats()
	_refresh_animals()
	_refresh_companions()

func _open_finance_panel() -> void:
	if is_instance_valid(_finance_panel) or is_instance_valid(_shop_panel): return
	var panel := FINANCE_PANEL.new()
	_finance_panel = panel
	_root.add_child(panel)
	panel.closed.connect(_on_finance_panel_closed)
	panel.setup()
	_panel.hide()

func _on_finance_panel_closed() -> void:
	_finance_panel = null
	_panel.show()
	_refresh_economy()


func _build_npcs() -> void:
	var tab := _tab("NPCs")
	_label(tab, "NPCs • Gerenciador V2.2.4", 20)
	var help := _label(tab, "O F9 pausa a partida. Ative a visualização ao vivo e feche o painel para acompanhar o movimento. Os dados de diagnóstico não alteram o save.", 14)
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label(tab, "Infraestrutura de eventos de coração", 18)
	var event_row := _row(tab)
	_button(event_row, "Diagnosticar eventos", _refresh_event_diagnostics)
	_npc_event_diagnostics = _label(tab, "Nenhuma verificação executada.", 14)
	_npc_event_diagnostics.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_npc_event_diagnostics.custom_minimum_size.y = 150
	_npc_choice = OptionButton.new()
	for id in NPCManager.ids():
		_npc_choice.add_item(str(NPCManager.definition(id).get("name", id)))
		_npc_choice.set_item_metadata(_npc_choice.item_count - 1, id)
	tab.add_child(_npc_choice)
	_label(tab, "Acompanhamento do personagem", 18)
	_npc_diagnostics = _label(tab, "", 15)
	_npc_diagnostics.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for spec in [["Exibir rota", "show_route"], ["Exibir colisão do NPC", "show_collision"], ["Exibir marcadores do mapa", "show_points"], ["Exibir estado ao vivo (fora do F9)", "show_live"]]:
		var option := CheckButton.new()
		option.text = str(spec[0])
		option.toggled.connect(_npc_debug_option.bind(str(spec[1])))
		tab.add_child(option)
	var social_toggle := CheckButton.new()
	social_toggle.text = "Conversas espontâneas entre NPCs"
	social_toggle.button_pressed = NPCManager.social_encounters_enabled
	social_toggle.toggled.connect(NPCManager.set_social_encounters_enabled)
	tab.add_child(social_toggle)
	var group_toggle := CheckButton.new()
	group_toggle.text = "Conversas em grupo e atividades compartilhadas"
	group_toggle.button_pressed = NPCManager.social_groups_enabled()
	group_toggle.toggled.connect(NPCManager.set_social_groups_enabled)
	tab.add_child(group_toggle)
	_label(tab, "Comandos de teste", 18)
	_npc_info = _label(tab, "", 15)
	_npc_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var row := _row(tab)
	_button(row, "Marcar conhecido", _npc_mark_met)
	_button(row, "Caminhar à praça", _npc_walk_square)
	_button(tab, "Enviar à praça (lógico)", _npc_test_location)
	_label(tab, "Teste de transição (Map ID / Point ID)", 15)
	var travel_row := _row(tab)
	_npc_travel_map = LineEdit.new()
	_npc_travel_map.text = "cece_house"
	_npc_travel_map.placeholder_text = "Map ID"
	_npc_travel_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	travel_row.add_child(_npc_travel_map)
	_npc_travel_point = LineEdit.new()
	_npc_travel_point.text = "cece_home"
	_npc_travel_point.placeholder_text = "Point ID"
	_npc_travel_point.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	travel_row.add_child(_npc_travel_point)
	_button(tab, "Caminhar até destino (entre mapas)", _npc_request_travel)
	_button(tab, "Retornar à rotina normal", _npc_clear_travel)
	_button(row, "Resetar NPC de teste", _npc_reset)
	_button(tab, "Ativar / pausar rotinas", _npc_toggle_schedules)
	_label(tab, "Amizade do personagem selecionado (somente teste)", 15)
	var friendship_row := _row(tab)
	_button(friendship_row, "+250", _npc_add_friendship.bind(250))
	_button(friendship_row, "+500", _npc_add_friendship.bind(500))
	_button(friendship_row, "+1000", _npc_add_friendship.bind(1000))
	_button(friendship_row, "-250", _npc_add_friendship.bind(-250))
	_button(tab, "Atualizar informações", _refresh_npcs)
	_button(tab, "Solicitar caminhada ao ponto mais próximo do jogador", _npc_near_player)
	_label(tab, "Localização dos NPCs", 18)
	_npc_roster = _label(tab, "", 14)
	_npc_roster.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label(tab, "Histórico de estados (sessão atual)", 18)
	_npc_history = _label(tab, "", 14)
	_npc_history.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_button(tab, "Limpar histórico de diagnóstico", _npc_clear_history)
	_label(tab, "Integração, agenda e relacionamentos", 18)
	tab.move_child(_npc_info, tab.get_child_count() - 1)
	_npc_choice.item_selected.connect(func(_index: int): _refresh_npcs())
	NPCManager.npc_changed.connect(func(_id: String): _queue_npc_refresh())
	NPCManager.routine_changed.connect(func(_id: String): _queue_npc_refresh())
	NPCManager.roster_changed.connect(_queue_npc_refresh)
	_refresh_npcs()

func _npc_id() -> String:
	if not is_instance_valid(_npc_choice) or _npc_choice.selected < 0: return ""
	return str(_npc_choice.get_item_metadata(_npc_choice.selected))

func _npc_add_friendship(delta: int) -> void:
	var id := _npc_id()
	if id.is_empty():
		_status.text = "Selecione um personagem antes de alterar a amizade."
		return
	if NPCManager.debug_adjust_friendship(id, delta):
		var record: Dictionary = NPCManager.state(id)
		var max_points := int(NPC_FRIENDSHIP.max_points(record))
		var hearts := NPC_FRIENDSHIP.hearts(int(record.get("friendship", 0)), NPC_FRIENDSHIP.max_hearts(record))
		_status.text = "%s: amizade %d/%d (%d corações)." % [NPCManager.definition(id).get("name", id), int(record.get("friendship", 0)), max_points, hearts]
		_refresh_npcs()
	else:
		_status.text = "Não foi possível alterar a amizade deste personagem."

func _queue_npc_refresh() -> void:
	if not is_instance_valid(_root) or not _root.visible or _npc_refresh_pending: return
	_npc_refresh_pending = true
	_refresh_npcs.call_deferred()

func _refresh_npcs() -> void:
	_npc_refresh_pending = false
	if not is_instance_valid(_npc_info) or not is_instance_valid(_root) or not _root.visible: return
	var id := _npc_id()
	_refresh_event_diagnostics()
	_refresh_npc_debug(id)
	var data := NPCManager.definition(id)
	var record := NPCManager.state(id)
	if record.is_empty():
		_npc_info.text = "Sem mundo ativo ou registro inválido. Dados existentes preservados."
		return
	var lines := PackedStringArray([
		"ID: " + id,
		"Mapa: " + str(record["map"]),
		"Destino: " + str(record["point"]),
		"Última atividade alcançada: " + NPC_SCHEDULE.activity_label(str(record["activity"])),
		"Conhecido: " + ("Sim" if record["met"] else "Não"),
		"Amizade: %d/%d • %d corações" % [int(record["friendship"]), NPC_FRIENDSHIP.max_points(record), NPC_FRIENDSHIP.hearts(int(record["friendship"]), NPC_FRIENDSHIP.max_hearts(record))],
		"Romance: " + str({"dating": "Namorando", "engaged": "Noivos", "married": "Casados"}.get(record.get("romance_status", "single"), "Disponível para romance" if bool(data.get("romanceable", false)) else "Não disponível")),
		"Último dia pontuado: " + str(record.get("friendship_dialogue_day", "—")),
		"Último diálogo: " + str(record.get("last_dialogue_id", "—")),
		"Dia da conversa: " + str(record.get("last_dialogue_day", "—")),
		"Marcadores carregados: %d" % NPCManager.point_count(),
		"Destino no mapa: " + ("Encontrado" if NPCManager.find_point(str(record["map"]), str(record["point"])) != null else "Não carregado ou ambíguo"),
		"Navegação: " + NPCManager.navigation_status(id),
		"Rotinas: " + ("Ativas" if NPCManager.schedules_enabled else "Pausadas"),
		"Personalidade: " + str(data.get("personality", "—"))
	])
	if str(record.get("romance_status", "single")) == "engaged": lines.append("Cerimônia: dia absoluto %d" % int(record.get("wedding_day", -1)))
	if str(record.get("romance_status", "single")) == "married": lines.append("Residência conjugal: " + ("Configurada" if NPCManager.spouse_residence_ready(id) else "Aguardando marcadores da fazenda"))
	var completed := NPCManager.completed_relationship_events(id)
	lines.append("Eventos concluídos: %d/%d" % [completed.size(), data.get("events", []).size()])
	for title in completed: lines.append("  " + title)
	var event := NPCManager.relationship_event_offer(id, NPC_SCHEDULE.context_from_clock(_clock))
	if not event.is_empty(): lines.append("Evento disponível: " + str(event["title"]))
	var profile := NPC_PERSONALITY.profile(data)
	if not profile.is_empty():
		var traits: Dictionary = profile.get("traits", {})
		lines.append("Sociabilidade: %d/100 • Paciência: %d/100" % [int(traits.get("sociability", 50)), int(traits.get("patience", 50))])
		var topics: Dictionary = profile.get("topics", {})
		if not NPC_DIALOGUES.has_individual_topics(id):
			for topic in NPC_PERSONALITY.topic_ids(data):
				lines.append("  %s: %s" % [NPC_PERSONALITY.topic_label(topic), NPC_PERSONALITY.affinity_label(int(topics[topic]["affinity"]))])
	if NPC_DIALOGUES.has_individual_topics(id):
		var dialogue_ctx := NPC_SCHEDULE.context_from_clock(_clock)
		lines.append("\nDiálogos com o jogador (prévia, sem alterar amizade):")
		if NPC_SCHEDULE.valid_context(dialogue_ctx):
			var preview := NPC_DIALOGUES.select(id, record, dialogue_ctx)
			lines.append("Próxima fala: " + str(preview.get("id", "—")))
			var preview_lines: Array = preview.get("lines", [])
			if not preview_lines.is_empty(): lines.append("  " + str(preview_lines[0]))
			var expressions: Array = preview.get("expressions", [])
			if not expressions.is_empty(): lines.append("Expressão: " + str(expressions[0]))
			lines.append("Assuntos disponíveis:")
			var available_topics := NPC_DIALOGUES.topics(id, record)
			if available_topics.is_empty(): lines.append("  Aguardando apresentação.")
			for topic in available_topics:
				var topic_preview := NPC_DIALOGUES.select_topic(id, record, dialogue_ctx, topic)
				var points := NPC_FRIENDSHIP.dialogue_points(topic_preview) if NPC_FRIENDSHIP.eligible(record, int(dialogue_ctx["absolute_day"])) else 0
				lines.append("  %s: %+d pontos (antes do limite de amizade)" % [NPC_DIALOGUES.topic_label(topic), points])
		else: lines.append("Relógio indisponível para prévia.")
		lines.append("Histórico: " + ", ".join(NPC_DIALOGUE_SELECTOR.recent(record)))
	if id in NPC_AFFINITY.NPC_IDS:
		lines.append("\nAfinidades sociais (públicas):")
		for other_id in NPC_AFFINITY.NPC_IDS:
			if other_id == id: continue
			lines.append("  %s: %s" % [str(NPCManager.definition(other_id).get("name", other_id)), NPC_AFFINITY.label(id, other_id)])
	var catalog := str(data.get("shop", ""))
	if not catalog.is_empty():
		var service := NPC_SHOP.status(catalog, NPC_SCHEDULE.context_from_clock(_clock))
		lines.append("Comércio: " + str(service["message"]))
	var routine := NPCManager.routine_info(id)
	if not routine.is_empty():
		lines.append("Agenda ativa: %s • %s" % [routine["agenda"], routine["status"]])
		lines.append("Meta: %s / %s" % [routine["map"], routine["point"]])
	var ctx := NPC_SCHEDULE.context_from_clock(_clock)
	var selected := NPC_SCHEDULE.agenda(data, ctx)
	var slots: Array = selected.get("schedule", [])
	lines.append("Agenda do dia (%s): %s" % [str(ctx.get("weather", "—")), str(selected.get("id", "—"))])
	var planned := NPC_SCHEDULE.goal(data, ctx)
	var upcoming := NPC_SCHEDULE.next_slot(data, ctx)
	if not upcoming.is_empty():
		var next_minute := int(upcoming["minute"])
		lines.append("Próxima atividade prevista: %02d:%02d • %s" % [floori(float(next_minute) / 60.0), next_minute % 60, NPC_SCHEDULE.activity_label(str(upcoming["activity"]))])
	if slots.is_empty(): lines.append("Sem agenda individual definitiva.")
	for slot in slots:
		var minute := int(slot["minute"])
		var prefix := "▶ " if minute == int(planned.get("minute", -1)) else "  "
		lines.append("%s%02d:%02d • %s — %s / %s" % [prefix, floori(float(minute) / 60.0), minute % 60, NPC_SCHEDULE.activity_label(str(slot["activity"])), slot["map"], slot["point"]])
	lines.append("\nDiagnóstico de integração:")
	for issue in NPCManager.integration_report(id): lines.append("  " + issue)
	_npc_info.text = "\n".join(lines)

func _refresh_event_diagnostics() -> void:
	if not is_instance_valid(_npc_event_diagnostics) or not is_instance_valid(_root) or not _root.visible: return
	_npc_event_diagnostics.text = NPC_EVENT_DIAGNOSTICS.format_report(get_tree(), _npc_id())

func _npc_mark_met() -> void:
	if NPCManager.mark_met(_npc_id()): _status.text = "NPC de teste marcado como conhecido."

func _npc_test_location() -> void:
	NPCManager.set_schedules_enabled(false)
	if NPCManager.set_location(_npc_id(), "village", "town_square", "leisure"): _status.text = "Destino lógico alterado; sem teleporte do jogador."

func _npc_reset() -> void:
	NPCManager.set_schedules_enabled(false)
	if NPCManager.reset_test(_npc_id()): _status.text = "Estado do NPC provisório restaurado."

func _npc_walk_square() -> void:
	NPCManager.set_schedules_enabled(false)
	if NPCManager.request_walk(_npc_id(), "village", "town_square", "leisure"):
		_status.text = "Caminhada solicitada. Feche o F9 para continuar."
	else:
		_status.text = "NPC, área de navegação ou destino não disponível neste mapa."
	_refresh_npcs()


func _npc_toggle_schedules() -> void:
	NPCManager.set_schedules_enabled(not NPCManager.schedules_enabled)
	_status.text = "Rotinas ativadas." if NPCManager.schedules_enabled else "Rotinas pausadas."
	_refresh_npcs()


func _npc_request_travel() -> void:
	if NPCManager.request_travel(_npc_id(), _npc_travel_map.text.strip_edges(), _npc_travel_point.text.strip_edges()):
		_status.text = "Destino solicitado. Feche o F9 para continuar."
	else: _status.text = "Destino inválido, sem conexão ou não cadastrado."
	_refresh_npcs()

func _npc_clear_travel() -> void:
	NPCManager.clear_travel_override(_npc_id())
	NPCManager.set_schedules_enabled(true)
	_status.text = "Rotina normal reativada."
	_refresh_npcs()


func _npc_debug_option(enabled: bool, key: String) -> void:
	if not is_instance_valid(_npc_debug): return
	_npc_debug.set(key, enabled)
	_npc_debug.queue_redraw()

func _refresh_npc_debug(id: String) -> void:
	if not is_instance_valid(_npc_debug): return
	_npc_debug.set("selected_id", id)
	_npc_debug.queue_redraw()
	var data: Dictionary = _npc_debug.call("read_status", id)
	if data.is_empty():
		_npc_diagnostics.text = "Sem registro de NPC neste mundo."
		_npc_roster.text = "—"
		_npc_history.text = "—"
		return
	var distance := float(data["distance"])
	var speed := float(data["speed"])
	var remaining := "Sem percurso calculado"
	if distance >= 0.0 and speed > 0.0:
		remaining = "%.0f px • %.1f s de caminhada%s" % [distance, distance / speed, " (rota estimada)" if bool(data["estimated"]) else " (trecho atual)"]
	_npc_diagnostics.text = "Modo: %s\nMapa: %s • ponto alcançado: %s\nPosição: %s\nAtividade: %s\nEstado: %s • %s\nPróximo ponto: %s\nMeta: %s / %s\nRestante: %s" % [data["mode"], data["map"], data["point"], data["position"], NPC_SCHEDULE.activity_label(str(data["activity"])), data["nav"], data["routine"], data["pending"], data["goal_map"], data["goal_point"], remaining]
	var social: Dictionary = NPCManager.social_session_info(id)
	if not social.is_empty():
		var names := PackedStringArray()
		for member in social["ids"]:
			names.append(str(NPCManager.definition(str(member)).get("name", member)))
		_npc_diagnostics.text += "\nEncontro: %s • %s\nAssunto: %s • %.1f s restantes" % [social["label"], ", ".join(names), social.get("topic", "Cotidiano"), float(social.get("remaining", 0.0))]
	var social_debug: Dictionary = NPCManager.social_diagnostics(id)
	_npc_diagnostics.text += "\nSocial: %s • intervalo %.1f s\nSessão: %d concluídas / %d interrompidas" % [social_debug["last"], float(social_debug["cooldown"]), int(social_debug["completed"]), int(social_debug["interrupted"])]
	var roster := PackedStringArray()
	for other in NPCManager.ids():
		if other.begins_with("test_"): continue
		var info: Dictionary = _npc_debug.call("read_status", other)
		if info.is_empty(): continue
		roster.append("%s — %s • %s" % [NPCManager.definition(other).get("name", other), info["map"], info["nav"]])
	_npc_roster.text = "\n".join(roster)
	var history: Dictionary = _npc_debug.get("history")
	var entries: Array = history.get(id, [])
	_npc_history.text = "\n".join(PackedStringArray(entries)) if not entries.is_empty() else "Nenhuma mudança observada ainda."

func _npc_clear_history() -> void:
	if is_instance_valid(_npc_debug): _npc_debug.call("clear_history")
	_refresh_npcs()

func _npc_near_player() -> void:
	var maps := get_tree().get_first_node_in_group("map_manager")
	var player := get_tree().get_first_node_in_group("npc_navigation_player") as Node2D
	if not is_instance_valid(maps) or not is_instance_valid(player):
		_status.text = "Mapa ou jogador indisponível."
		return
	var map_id := str(maps.call("current_map_id")).trim_prefix("village_")
	var candidates: Array[Marker2D] = []
	for node in get_tree().get_nodes_in_group("npc_location_points"):
		if node is Marker2D and not node.is_queued_for_deletion() and node.is_visible_in_tree() and str(node.get("map_id")) == map_id and str(node.get("marker_kind")) != "transition":
			candidates.append(node)
	candidates.sort_custom(func(a: Marker2D, b: Marker2D) -> bool: return a.global_position.distance_squared_to(player.global_position) < b.global_position.distance_squared_to(player.global_position))
	for marker in candidates:
		var point := str(marker.get("point_id"))
		if NPCManager.request_travel(_npc_id(), map_id, point):
			_npc_travel_map.text = map_id
			_npc_travel_point.text = point
			_status.text = "Destino solicitado: %s. Feche o F9 para acompanhar." % point
			_refresh_npcs()
			return
	_status.text = "Nenhum destino válido e conectado neste mapa."
