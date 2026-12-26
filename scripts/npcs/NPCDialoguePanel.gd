extends CanvasLayer
## Modal reutilizável. O pai é dono do ciclo de vida; a janela é dona apenas da pausa que adquiriu.
const MARRIAGE = preload("res://scripts/npcs/NPCMarriage.gd")
const EVENTS = preload("res://scripts/npcs/NPCRelationshipEvents.gd")
const SCENE_DIRECTOR = preload("res://scripts/npcs/events/NPCEventDirector.gd")
const CALENDAR = preload("res://scripts/npcs/NPCSocialCalendar.gd")
const DIALOGUES = preload("res://scripts/npcs/NPCDialogueDatabase.gd")
const INTERACTION = preload("res://scripts/npcs/NPCDialogueInteraction.gd")
const PERSONALITY = preload("res://scripts/npcs/NPCPersonality.gd")
const DB = preload("res://scripts/npcs/NPCDatabase.gd")
const SCHEDULE = preload("res://scripts/npcs/NPCSchedule.gd")
const CHAR_RATE := 45.0
const PORTRAIT_FADE_SECONDS := 0.16
const VOICE = preload("res://assets/audio/interface/npc_dialogue_tick.wav")
const ACTIVE_GROUP := "npc_interaction_active"
var _menu: ScrollContainer
var _actions: GridContainer
var _dialogue: VBoxContainer
var _conversation_button: Button
var _shop_button: Button
var _shop_action: Callable
var _menu_open := false
var _portrait_placeholder: Label
var _voice: AudioStreamPlayer
var _auto_wait := 0.0
var _last_tick := 0
var _click_ready := false
var _opening: Tween
var _header: Label
# V2.1.3: o menu de ações pode ficar junto ao NPC, sem abrir a caixa de fala.
var _floating_mode := false
var _shade: ColorRect
var _floating: PanelContainer
var _floating_title: Label
var _floating_buttons: Dictionary = {}
var _floating_hint: Label
signal finished(completed: bool)
var _owns_pause := false
var _closed := false
var _id := ""
var _world_id := ""
var _day := -1
var _entry := {}
var _lines: Array = []
var _expressions: Array = []
var _index := 0
var _characters := 0.0
var _root: Control
var _line: RichTextLabel
var _counter: Label
var _next: Button
var _portrait: TextureRect
var _portrait_previous: TextureRect
var _portrait_tween: Tween
var _speaker: Label
var _frame: PanelContainer
var _topic_button: Button
var _topic_ids: Array[String] = []
var _topic_index := 0
var _topic_locked := false
var _topic_picker_open := false
var _topic_choices: Array[Button] = []
var _topic_picker_visibility: Dictionary = {}
var _normal_entry := {}
var _context := {}
var _record := {}
var _dialogue_actor: Node2D
var _actor_physics_before := false
var _actor_suspended_by_panel := false
var _has_dialogue_actor := false
var _actor_process_before := false
var _gift_source: Node
var _gift_button: Button
var _gift_offer := {}
var _gift_confirm := false
var _gift_delivered := false
var _romance_button: Button
var _romance_offer := {}
var _romance_confirm := false
var _romance_completed := false
var _marriage_button: Button
var _cancel_engagement_button: Button
var _marriage_offer := {}
var _marriage_confirm := ""
var _marriage_completed := false
var _ceremony_active := false
var _event_button: Button
var _event_choices: VBoxContainer
var _choice_buttons: Array[Button] = []
var _event := {}
var _event_active := false
var _event_waiting := false
var _event_choice := ""
var _event_trigger := "dialogue"
var _event_director: SCENE_DIRECTOR
var _event_directing := false
var _event_finishing := false
var _event_outro_done := false
var _event_line_steps: Dictionary = {}
var _cinematic := false
var _portrait_card: PanelContainer
var _portrait_well: Control
var _opening_forced := false
var _cinematic_layout_queued := false

static func context(clock: Node) -> Dictionary:
	return SCHEDULE.context_from_clock(clock)

func _ready() -> void:
	layer = 88
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)
	set_process_input(false)
	_build()
	_root.hide()

func open_dialogue(id: String, ctx: Dictionary, gift_source: Node = null, shop_action: Callable = Callable(), actor: Node2D = null, forced_event_id: String = "", trigger: String = "dialogue") -> bool:
	if _closed or _owns_pause or not is_instance_valid(_root) or get_tree().paused or get_tree().get_first_node_in_group(ACTIVE_GROUP) != null: return false
	var record := NPCManager.state(id)
	# Contexto congelado para que o mesmo ID seja validado ao concluir a fala.
	ctx = ctx.duplicate(true)
	if DIALOGUES.has_individual_topics(id) and not SCHEDULE.valid_context(ctx): return false
	if is_instance_valid(actor) and actor.has_method("interaction_map_id"):
		var physical_map := INTERACTION.logical_map(str(actor.call("interaction_map_id")))
		if not physical_map.is_empty(): ctx["dialogue_map"] = physical_map
	var entry := DIALOGUES.select(id, record, ctx)
	if entry.is_empty(): return false
	_id = id
	_dialogue_actor = actor
	_has_dialogue_actor = is_instance_valid(actor)
	_world_id = str(Saves.current.get("id", ""))
	_day = int(ctx.get("absolute_day", -1)) if SCHEDULE.valid_context(ctx) else -1
	_normal_entry = entry.duplicate(true)
	_context = ctx.duplicate(true)
	_record = record.duplicate(true)
	_gift_source = gift_source if is_instance_valid(gift_source) else get_tree().get_first_node_in_group("player_inventory_ui")
	_update_gift_button()
	_update_romance_button()
	_update_marriage_buttons()
	_event_trigger = trigger
	_event = NPCManager.relationship_event_by_id(id, ctx, forced_event_id, trigger) if not forced_event_id.is_empty() else NPCManager.relationship_event_offer(id, ctx)
	if not forced_event_id.is_empty() and _event.is_empty(): return false
	_event_button.visible = not _event.is_empty()
	if _event_button.visible: _event_button.text = "Evento: " + str(_event["title"])
	_topic_ids = DIALOGUES.topics(id, record)
	_topic_ids.push_front("") # Conversa normal; nenhuma mudança nas regras V1.5.
	_topic_index = 0
	_topic_locked = false
	_topic_button.visible = _topic_ids.size() > 1
	_topic_button.disabled = false
	_topic_button.text = "Assuntos  ›  •  Q" if DIALOGUES.has_individual_topics(id) else "Assunto: conversa normal  •  Q"
	_topic_button.tooltip_text = "Escolha um assunto. Família: 2 corações; sonhos: 4; vida pessoal: 6; nós dois: namoro ou posterior." if DIALOGUES.has_individual_topics(id) else "Q alterna o assunto."
	_entry = entry
	_lines = entry["lines"].duplicate()
	_expressions = entry.get("expressions", []).duplicate()
	var info := DB.info(id)
	_speaker.text = str(info.get("name", id)) + (" • Aniversário!" if CALENDAR.is_birthday(info, ctx) else "")
	_index = 0
	_shop_action = shop_action
	_shop_button.visible = shop_action.is_valid()
	# Chamadas sem ator (ex.: testes antigos) continuam usando a apresentação clássica.
	_floating_mode = int(Settings.values.get("npc_interaction_style", 0)) == 0 and is_instance_valid(actor)
	# No novo modo, inclusive o primeiro encontro começa pelo menu.
	_menu_open = _floating_mode or _topic_button.visible or _gift_button.visible or _romance_button.visible or _marriage_button.visible or _event_button.visible or _shop_button.visible
	_menu.visible = _menu_open
	_dialogue.visible = not _menu_open
	_show_line()
	_root.modulate.a = 0.0
	_root.show()
	_opening = create_tween()
	_opening.tween_property(_root, "modulate:a", 1.0, 0.15)
	_click_ready = false
	_enable_click.call_deferred()
	_layout.call_deferred()
	_acquire_soft_pause()
	set_process(true)
	set_process_input(true)
	if not forced_event_id.is_empty():
		_opening_forced = true
		# Não pisca o menu cotidiano antes da cinematografia.
		if bool(_event.get("cinematic", false)): _root.hide()
		_start_event.call_deferred()
	return true

func _acquire_soft_pause() -> void:
	_owns_pause = true
	add_to_group(ACTIVE_GROUP)
	NPCManager.stop_social_for(_id)
	if is_instance_valid(_dialogue_actor):
		_actor_physics_before = _dialogue_actor.is_physics_processing()
		_actor_process_before = _dialogue_actor.is_processing()
		if _dialogue_actor.has_method("suspend_walk_for_interaction") and _dialogue_actor.has_method("resume_walk_after_interaction"):
			_dialogue_actor.call("suspend_walk_for_interaction")
			_actor_suspended_by_panel = true
			return
		elif _dialogue_actor is CharacterBody2D:
			(_dialogue_actor as CharacterBody2D).velocity = Vector2.ZERO
			if _dialogue_actor.has_method("set_motion"):
				_dialogue_actor.call("set_motion", Vector2.ZERO)
		_dialogue_actor.set_physics_process(false)
		_dialogue_actor.set_process(_actor_process_before)

func _make_inventory_like_pause() -> void:
	# Mantido apenas para legibilidade futura; a pausa leve é adquirida em _acquire_soft_pause().
	pass

func _style(fill: Color, edge: Color, margin: int = 12, radius: int = 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(3)
	s.set_corner_radius_all(radius)
	if margin >= 12:
		s.shadow_color = Color(0.22, 0.12, 0.05, 0.16)
		s.shadow_size = 3
		s.shadow_offset = Vector2(0, 3)
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: s.set_content_margin(side, margin)
	return s

func _button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 40)
	b.add_theme_font_size_override("font_size", 15)
	b.add_theme_stylebox_override("normal", _style(Color("#755038"), Color("#4a3024"), 7, 5))
	b.add_theme_stylebox_override("hover", _style(Color("#956943"), Color("#59402b"), 7, 5))
	b.add_theme_stylebox_override("pressed", _style(Color("#5a412d"), Color("#402d20"), 7, 5))
	b.add_theme_stylebox_override("disabled", _style(Color("#c3ae92"), Color("#b29a7d"), 7, 5))
	b.add_theme_color_override("font_disabled_color", Color("#725b46"))
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for key in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(key, Color("#fff2d4"))
	return b

func _build() -> void:
	_root = Control.new()
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shade = ColorRect.new()
	_shade.color = Color(0.10, 0.07, 0.04, 0.14)
	_root.add_child(_shade)
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shade.gui_input.connect(_on_text_input)
	_frame = PanelContainer.new()
	_frame.add_theme_stylebox_override("panel", _style(Color("#89603d"), Color("#503224"), 7, 12))
	_root.add_child(_frame)
	var inset := PanelContainer.new()
	inset.add_theme_stylebox_override("panel", _style(Color("#f4dfb6"), Color("#987044"), 15, 6))
	_frame.add_child(inset)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 16)
	inset.add_child(columns)
	var portrait_column := VBoxContainer.new()
	portrait_column.add_theme_constant_override("separation", 7)
	portrait_column.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	columns.add_child(portrait_column)
	var portrait_card := PanelContainer.new()
	_portrait_card = portrait_card
	portrait_card.add_theme_stylebox_override("panel", _style(Color("#c7a16e"), Color("#91683f"), 8, 6))
	portrait_card.custom_minimum_size = Vector2(176, 176)
	portrait_card.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	portrait_column.add_child(portrait_card)
	# Recorte interno independente do quadro. Duas camadas no mesmo espaço
	# permitem mudar de expressão sem apagar o retrato entre as falas.
	var portrait_well := Control.new()
	_portrait_well = portrait_well
	portrait_well.name = "DialoguePortraitWell"
	portrait_well.custom_minimum_size = Vector2(160, 160)
	portrait_well.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_well.clip_contents = true
	portrait_card.add_child(portrait_well)
	_portrait_previous = _portrait_layer(portrait_well)
	_portrait_previous.hide()
	_portrait = _portrait_layer(portrait_well)
	_portrait_placeholder = Label.new()
	_portrait_placeholder.text = "Sem retrato"
	_portrait_placeholder.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_portrait_placeholder.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_portrait_placeholder.add_theme_color_override("font_color", Color("#795638"))
	_portrait_placeholder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_well.add_child(_portrait_placeholder)
	_portrait_placeholder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 8)
	columns.add_child(content)
	_speaker = Label.new()
	_speaker.add_theme_font_size_override("font_size", 18)
	_speaker.add_theme_color_override("font_color", Color("#fff2d4"))
	_speaker.add_theme_stylebox_override("normal", _style(Color("#785137"), Color("#503224"), 6, 6))
	_speaker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speaker.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_speaker.custom_minimum_size.x = 166
	portrait_column.add_child(_speaker)
	_header = Label.new()
	_header.text = "CONVERSA"
	_header.add_theme_font_size_override("font_size", 15)
	_header.add_theme_color_override("font_color", Color("#8b6747"))
	content.add_child(_header)
	_menu = ScrollContainer.new()
	_menu.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_menu.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_menu.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(_menu)
	_actions = GridContainer.new()
	_actions.columns = 2
	_actions.add_theme_constant_override("h_separation", 8)
	_actions.add_theme_constant_override("v_separation", 6)
	_actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_actions.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_menu.add_child(_actions)
	_conversation_button = _button("Conversar  ›")
	_conversation_button.pressed.connect(_begin_conversation)
	_actions.add_child(_conversation_button)
	_topic_button = _button("Assunto: conversa normal  •  Q")
	_topic_button.add_theme_font_size_override("font_size", 14)
	_topic_button.custom_minimum_size.y = 30
	_topic_button.pressed.connect(_topic_pressed)
	_topic_button.hide()
	_actions.add_child(_topic_button)
	_gift_button = _button("Presentear")
	_gift_button.add_theme_font_size_override("font_size", 14)
	_gift_button.custom_minimum_size.y = 30
	_gift_button.pressed.connect(_gift_pressed)
	_gift_button.hide()
	_actions.add_child(_gift_button)
	_romance_button = _button("Declarar sentimentos")
	_romance_button.add_theme_font_size_override("font_size", 14)
	_romance_button.custom_minimum_size.y = 30
	_romance_button.pressed.connect(_romance_pressed)
	_romance_button.hide()
	_actions.add_child(_romance_button)
	_marriage_button = _button("Pedir em casamento")
	_marriage_button.add_theme_font_size_override("font_size", 14)
	_marriage_button.custom_minimum_size.y = 30
	_marriage_button.pressed.connect(_marriage_pressed.bind(false))
	_actions.add_child(_marriage_button)
	_marriage_button.hide()
	_cancel_engagement_button = _button("Cancelar noivado")
	_cancel_engagement_button.add_theme_font_size_override("font_size", 14)
	_cancel_engagement_button.custom_minimum_size.y = 30
	_cancel_engagement_button.pressed.connect(_marriage_pressed.bind(true))
	_actions.add_child(_cancel_engagement_button)
	_cancel_engagement_button.hide()
	_event_button = _button("Evento especial")
	_event_button.add_theme_font_size_override("font_size", 14)
	_event_button.custom_minimum_size.y = 30
	_event_button.pressed.connect(_start_event)
	_event_button.hide()
	_actions.add_child(_event_button)
	_shop_button = _button("Acessar loja  ›")
	_shop_button.pressed.connect(_open_shop)
	_actions.add_child(_shop_button)
	_shop_button.hide()
	# Botões de escolha direta, ocultos até abrir o submenu de assuntos.
	for i in range(8):
		var topic_choice := _button("")
		topic_choice.pressed.connect(_choose_topic.bind(i))
		topic_choice.hide()
		_actions.add_child(topic_choice)
		_topic_choices.append(topic_choice)
	# Duas colunas de ações. Os botões podem quebrar linhas, mas o rodapé não.
	for child in _actions.get_children():
		var action_button := child as Button
		action_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		action_button.custom_minimum_size.y = 46
		action_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		# Mantém espaço para nomes longos e mensagens de indisponibilidade.
		action_button.add_theme_font_size_override("font_size", 15)
	_dialogue = VBoxContainer.new()
	_dialogue.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dialogue.add_theme_constant_override("separation", 10)
	content.add_child(_dialogue)
	var rule := ColorRect.new()
	rule.color = Color("#bd9968")
	rule.custom_minimum_size.y = 2
	_dialogue.add_child(rule)
	_line = RichTextLabel.new()
	_line.bbcode_enabled = false
	_line.scroll_active = true
	_line.custom_minimum_size.y = 100
	_line.mouse_filter = Control.MOUSE_FILTER_STOP
	_line.gui_input.connect(_on_text_input)
	_line.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_line.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_line.add_theme_font_size_override("normal_font_size", 20)
	_line.add_theme_constant_override("line_separation", 6)
	_line.add_theme_color_override("default_color", Color("#442e20"))
	_dialogue.add_child(_line)
	_event_choices = VBoxContainer.new()
	_event_choices.add_theme_constant_override("separation", 5)
	for i in range(4):
		var choice_button := _button("")
		choice_button.add_theme_font_size_override("font_size", 14)
		choice_button.pressed.connect(_choose_event.bind(i))
		_event_choices.add_child(choice_button)
		_choice_buttons.append(choice_button)
	_dialogue.add_child(_event_choices)
	_event_choices.hide()
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 8)
	content.add_child(footer)
	_counter = Label.new()
	_counter.add_theme_font_size_override("font_size", 14)
	_counter.add_theme_color_override("font_color", Color("#866241"))
	_counter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_counter.clip_text = true
	_counter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	footer.add_child(_counter)
	var close_button := _button("Sair  •  Esc")
	close_button.autowrap_mode = TextServer.AUTOWRAP_OFF
	close_button.custom_minimum_size = Vector2(108, 36)
	close_button.pressed.connect(func(): close(false))
	footer.add_child(close_button)
	_next = _button("Continuar  ›")
	_next.autowrap_mode = TextServer.AUTOWRAP_OFF
	_next.custom_minimum_size = Vector2(150, 36)
	_next.pressed.connect(advance)
	footer.add_child(_next)
	_voice = AudioStreamPlayer.new()
	_voice.stream = VOICE
	_voice.bus = &"UI"
	add_child(_voice)
	_build_floating_menu()
	get_viewport().size_changed.connect(_layout)
	_frame.minimum_size_changed.connect(_queue_cinematic_layout)
	_layout()

func _build_floating_menu() -> void:
	_floating = PanelContainer.new()
	_floating.name = "NPCInteractionPopup"
	_floating.add_theme_stylebox_override("panel", _style(Color("#6b4a32"), Color("#4a2f21"), 3, 7))
	_root.add_child(_floating)
	var inner := PanelContainer.new()
	inner.add_theme_stylebox_override("panel", _style(Color("#f3e1bc"), Color("#b3885f"), 4, 6))
	_floating.add_child(inner)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	inner.add_child(column)
	var title_panel := PanelContainer.new()
	title_panel.add_theme_stylebox_override("panel", _style(Color("#efe0c2"), Color("#c39a6d"), 2, 5))
	column.add_child(title_panel)
	_floating_title = Label.new()
	_floating_title.add_theme_font_size_override("font_size", 13)
	_floating_title.add_theme_color_override("font_color", Color("#67462f"))
	_floating_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_floating_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_floating_title.custom_minimum_size = Vector2(0, 16)
	title_panel.add_child(_floating_title)
	var rule := ColorRect.new()
	rule.color = Color("#d0b088")
	rule.custom_minimum_size.y = 1
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(rule)
	var sources: Array = [_conversation_button, _topic_button, _gift_button, _shop_button, _event_button, _romance_button, _marriage_button, _cancel_engagement_button]
	sources.append_array(_topic_choices)
	for source in sources:
		var original := source as Button
		var item := _button("")
		item.alignment = HORIZONTAL_ALIGNMENT_LEFT
		item.add_theme_font_size_override("font_size", 13)
		item.custom_minimum_size = Vector2(128, 23)
		item.add_theme_stylebox_override("normal", _style(Color("#80553a"), Color("#5a3928"), 3, 4))
		item.add_theme_stylebox_override("hover", _style(Color("#946547"), Color("#68442f"), 3, 4))
		item.add_theme_stylebox_override("pressed", _style(Color("#6b4a32"), Color("#4a2f21"), 3, 4))
		item.add_theme_stylebox_override("disabled", _style(Color("#ccb89d"), Color("#b39b82"), 3, 4))
		item.pressed.connect(_floating_action.bind(original))
		column.add_child(item)
		_floating_buttons[original] = item
	_floating_hint = Label.new()
	_floating_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_floating_hint.add_theme_font_size_override("font_size", 11)
	_floating_hint.add_theme_color_override("font_color", Color("#8a6547"))
	column.add_child(_floating_hint)
	_floating_hint.hide()
	var exit_button := _button("Fechar  •  Esc")
	exit_button.custom_minimum_size = Vector2(128, 21)
	exit_button.add_theme_font_size_override("font_size", 12)
	exit_button.add_theme_stylebox_override("normal", _style(Color("#d9c6a8"), Color("#b28c62"), 3, 4))
	exit_button.add_theme_stylebox_override("hover", _style(Color("#e6d4b7"), Color("#b28c62"), 3, 4))
	exit_button.add_theme_stylebox_override("pressed", _style(Color("#cdb897"), Color("#9d7852"), 3, 4))
	exit_button.add_theme_color_override("font_color", Color("#6e4a31"))
	exit_button.add_theme_color_override("font_hover_color", Color("#6e4a31"))
	exit_button.add_theme_color_override("font_pressed_color", Color("#6e4a31"))
	exit_button.pressed.connect(func(): close(false))
	column.add_child(exit_button)
	_floating.hide()

func _floating_action(original: Button) -> void:
	if not _owns_pause or _closed or not _menu_open or not _floating_mode: return
	if not original.visible or original.disabled: return
	_floating_hint.hide()
	var was_confirmation := (original == _gift_button and _gift_confirm) or (original == _romance_button and _romance_confirm) or (original in [_marriage_button, _cancel_engagement_button] and not _marriage_confirm.is_empty())
	# Os mesmos callbacks do modo clássico preservam confirmações e regras sociais.
	original.pressed.emit()
	if _closed or not _menu_open: return
	# Expõe falhas de uma ação que acabou de ficar indisponível, sem manter um botão inválido.
	if original.disabled or not original.visible or was_confirmation:
		_floating_hint.text = original.text if original.disabled or not original.visible else "Não foi possível concluir. Verifique os requisitos."
		_floating_hint.show()
	_sync_floating_menu()
	_layout.call_deferred()

func _floating_label(source: Button) -> String:
	if source == _conversation_button: return "Conversar  ›"
	if source == _shop_button: return "Loja  ›"
	if source == _gift_button and not _gift_confirm: return "Presentear"
	if source == _gift_button and _gift_confirm: return "Confirmar presente: %s" % str(_gift_offer.get("name", "item"))
	if source == _event_button: return "Evento especial  ›"
	if source == _topic_button:
		if DIALOGUES.has_individual_topics(_id): return "Voltar  ‹" if _topic_picker_open else "Assuntos  ›"
		return "Assunto: %s" % ("normal" if _topic_index == 0 else DIALOGUES.topic_label(_topic_ids[_topic_index]))
	return source.text

func _sync_floating_menu() -> void:
	if not _floating_mode or not _menu_open: return
	_floating_title.text = _speaker.text + (" • Assuntos" if _topic_picker_open else "")
	for source in _floating_buttons:
		var item: Button = _floating_buttons[source]
		# Somente opções realmente disponíveis (não apenas desbloqueadas).
		item.visible = source.visible and not source.disabled
		if not item.visible: continue
		item.text = _floating_label(source)
		item.tooltip_text = source.text
		item.custom_minimum_size.y = 34 if item.text.length() > 23 else 23

func _update_presentation() -> void:
	var popup := _floating_mode and _menu_open
	_frame.visible = not popup
	# Sem escurecer a cena durante a escolha ao lado do NPC.
	_shade.color.a = 0.0 if popup or _cinematic else 0.14
	_floating.visible = popup
	if popup: _sync_floating_menu()

func _layout_floating() -> void:
	_floating.scale = Vector2.ONE
	var view := get_viewport().get_visible_rect().size
	var minimum := _floating.get_combined_minimum_size()
	_floating.size = Vector2(maxf(144.0, minimum.x), minimum.y)
	var factor := minf(1.0, minf(maxf(1.0, view.x - 24.0) / _floating.size.x, maxf(1.0, view.y - 24.0) / _floating.size.y))
	_floating.scale = Vector2.ONE * factor
	_place_floating()

func _place_floating() -> void:
	if not is_instance_valid(_dialogue_actor): return
	var view := get_viewport().get_visible_rect().size
	var anchor := _dialogue_actor.get_global_transform_with_canvas().origin
	var left := anchor.x - 18.0
	var right := anchor.x + 18.0
	var top := anchor.y - 22.0
	var sprite := _dialogue_actor.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite == null: sprite = _dialogue_actor.get_node_or_null("Visual") as AnimatedSprite2D
	if is_instance_valid(sprite) and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(sprite.animation) and sprite.sprite_frames.get_frame_count(sprite.animation) > sprite.frame:
		var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
		if texture != null:
			var extent := texture.get_size()
			var start := sprite.offset - extent * 0.5 if sprite.centered else sprite.offset
			var sprite_to_screen := sprite.get_global_transform_with_canvas()
			var a := sprite_to_screen * start
			var b := sprite_to_screen * (start + extent)
			left = minf(a.x, b.x)
			right = maxf(a.x, b.x)
			top = minf(a.y, b.y)
	var displayed := _floating.size * _floating.scale
	var x := right + 12.0
	if x + displayed.x > view.x - 12.0: x = left - displayed.x - 12.0
	_floating.position = Vector2(clampf(x, 12.0, maxf(12.0, view.x - displayed.x - 12.0)), clampf(top, 12.0, maxf(12.0, view.y - displayed.y - 12.0)))

## Os botões com quebra de linha calculam o mínimo depois da largura do container.
## Reaplica a caixa após essa atualização para que mínimos antigos não deixem
## um painel de milhares de pixels reduzido por escala.
func _queue_cinematic_layout() -> void:
	if not _cinematic or _cinematic_layout_queued or _closed: return
	_cinematic_layout_queued = true
	_settle_cinematic_layout.call_deferred()

func _settle_cinematic_layout() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	_cinematic_layout_queued = false
	if _cinematic and not _closed: _layout()

func _layout() -> void:
	if not is_instance_valid(_frame): return
	if _floating_mode and _menu_open:
		_layout_floating()
		return
	var view := get_viewport().get_visible_rect().size
	# A altura depende da quantidade de opções visíveis, não de um painel fixo.
	var width := minf(830.0, maxf(650.0, view.x - 40.0))
	var height := 258.0
	if _cinematic:
		width = minf(880.0, maxf(560.0, view.x - 36.0))
		height = 245.0 if _event_choices.visible else 197.0
		_frame.scale = Vector2.ONE
		var cinematic_min := _frame.get_combined_minimum_size()
		_frame.size = Vector2(maxf(width, cinematic_min.x), maxf(height, cinematic_min.y))
		# A caixa narrativa usa só a faixa inferior; mantém o restante do mapa visível.
		var cinematic_factor := minf(1.0, minf((view.x - 24.0) / _frame.size.x, view.y * 0.46 / _frame.size.y))
		_frame.scale = Vector2.ONE * maxf(0.1, cinematic_factor)
		var cinematic_displayed := _frame.size * _frame.scale
		_frame.position = Vector2((view.x - cinematic_displayed.x) * 0.5, maxf(6.0, view.y - cinematic_displayed.y - 12.0))
		return
	if _menu_open:
		var visible_actions := 0
		for child in _actions.get_children():
			if (child as Control).visible: visible_actions += 1
		_actions.columns = 1 if visible_actions <= 1 else 2
		var rows := ceili(float(visible_actions) / float(_actions.columns))
		# Reserva altura para botões de duas linhas e para o rodapé.
		height = maxf(height, 126.0 + float(rows) * 54.0 + float(maxi(0, rows - 1)) * 6.0)
	elif _event_choices.visible:
		height = 340.0
	_frame.scale = Vector2.ONE
	var minimum := _frame.get_combined_minimum_size()
	_frame.size = Vector2(maxf(width, minimum.x), maxf(height, minimum.y))
	var factor := minf(1.0, minf((view.x - 24.0) / _frame.size.x, (view.y - 32.0) / _frame.size.y))
	_frame.scale = Vector2.ONE * maxf(0.1, factor)
	var displayed := _frame.size * _frame.scale
	_frame.position = Vector2((view.x - displayed.x) * 0.5, maxf(8.0, view.y - displayed.y - 18.0))

func _enable_click() -> void:
	_click_ready = true

func _begin_conversation() -> void:
	if not _owns_pause or _closed or not _menu_open: return
	if _topic_picker_open:
		_close_topic_picker()
		return
	_menu_open = false
	_menu.hide()
	_dialogue.show()
	_topic_locked = true
	_gift_confirm = false
	_romance_confirm = false
	_marriage_confirm = ""
	_show_line()
	_layout.call_deferred()

func _open_shop() -> void:
	if not _owns_pause or _closed or not _menu_open or not _shop_action.is_valid(): return
	var action := _shop_action
	finished.connect(func(_completed: bool): action.call_deferred(), CONNECT_ONE_SHOT)
	close(false)

func _on_text_input(event: InputEvent) -> void:
	if _click_ready and not _menu_open and not _event_waiting and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		get_viewport().set_input_as_handled()
		advance()

func _portrait_layer(parent: Control) -> TextureRect:
	var image := TextureRect.new()
	image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(image)
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return image

func _finish_portrait_transition() -> void:
	_portrait.modulate.a = 1.0
	_portrait_previous.hide()
	_portrait_previous.modulate.a = 1.0
	_portrait_previous.texture = null

func _set_portrait_texture(next_texture: Texture2D, animate: bool) -> void:
	# A mesma expressão não reinicia a animação. Se o jogador avançar
	# depressa, cancelamos a transição anterior antes de trocar novamente.
	if next_texture == _portrait.texture:
		_portrait_placeholder.visible = next_texture == null
		if not animate:
			if is_instance_valid(_portrait_tween): _portrait_tween.kill()
			_finish_portrait_transition()
		return
	if is_instance_valid(_portrait_tween): _portrait_tween.kill()
	var previous: Texture2D = _portrait.texture
	_finish_portrait_transition()
	_portrait.texture = next_texture
	_portrait_placeholder.visible = next_texture == null
	if not animate or previous == null or next_texture == null: return
	_portrait_previous.texture = previous
	_portrait_previous.show()
	_portrait.modulate.a = 0.0
	_portrait_tween = create_tween()
	_portrait_tween.tween_property(_portrait, "modulate:a", 1.0, PORTRAIT_FADE_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_portrait_tween.parallel().tween_property(_portrait_previous, "modulate:a", 0.0, PORTRAIT_FADE_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_portrait_tween.tween_callback(_finish_portrait_transition)

func _update_portrait() -> void:
	var info := DB.info(_id)
	var expression: String = str(_expressions[_index]) if _index < _expressions.size() and not _menu_open else "serious"
	var paths: Dictionary = info.get("portraits", {})
	var selected: Texture2D = null
	for candidate in [str(paths.get(expression, "")), str(paths.get("serious", "")), str(info.get("portrait", ""))]:
		if not candidate.is_empty() and ResourceLoader.exists(candidate, "Texture2D"):
			selected = load(candidate) as Texture2D
			if selected != null: break
	if selected == null:
		var actor: Node = _dialogue_actor if is_instance_valid(_dialogue_actor) else NPCManager.active_actor(_id)
		if is_instance_valid(actor):
			var sprite := actor.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
			if sprite == null: sprite = actor.get_node_or_null("Visual") as AnimatedSprite2D
			if is_instance_valid(sprite) and sprite.sprite_frames != null:
				var frames := sprite.sprite_frames
				if frames.has_animation("idle_down") and frames.get_frame_count("idle_down") > 0:
					selected = frames.get_frame_texture("idle_down", 0)
	_set_portrait_texture(selected, not _menu_open and _root.is_visible_in_tree() and _frame.is_visible_in_tree())

func _show_line() -> void:
	if _topic_locked:
		_menu_open = false
		_menu.hide()
		_dialogue.show()
	_update_presentation()
	var spoken := str(_lines[_index])
	if _cinematic and spoken.begins_with("Você: "):
		_speaker.text = "Você"
		_set_portrait_texture(null, false)
		_portrait_placeholder.text = "Você"
		spoken = spoken.trim_prefix("Você: ")
	else:
		if _cinematic:
			_speaker.text = str(DB.info(_id).get("name", _id))
			_portrait_placeholder.text = "Sem retrato"
		_update_portrait()
	_line.text = spoken
	_line.visible_characters = 0
	_line.scroll_to_line(0)
	_characters = 0.0
	_auto_wait = 0.0
	_last_tick = 0
	if is_instance_valid(_voice): _voice.stop()
	_header.text = str(_event.get("title", "Evento")) if _cinematic else ("O QUE DESEJA FAZER?" if _menu_open else "CONVERSA")
	_counter.text = "Escolha uma opção" if _menu_open else "Fala %d / %d  •  Espaço" % [_index + 1, _lines.size()]
	_next.visible = not _menu_open
	_next.text = "Mostrar tudo"
	if not _menu_open and int(Settings.values.get("dialogue_speed", 1)) == 3:
		_line.visible_characters = _line.text.length()
		_update_next()

func _process(delta: float) -> void:
	if str(Saves.current.get("id", "")) != _world_id:
		close(false)
		return
	if _closed: return
	if _has_dialogue_actor and (not is_instance_valid(_dialogue_actor) or _dialogue_actor.is_queued_for_deletion() or not _dialogue_actor.is_visible_in_tree()):
		close(false)
		return
	if _floating_mode and _menu_open:
		_place_floating()
	if _menu_open or _event_waiting or _event_directing: return
	if _line.visible_characters < _line.text.length():
		var speed := int(Settings.values.get("dialogue_speed", 1))
		var rates := [24.0, CHAR_RATE, 80.0, 99999.0]
		_characters += delta * float(rates[clampi(speed, 0, 3)])
		_line.visible_characters = mini(floori(_characters), _line.text.length())
		var count := _line.visible_characters
		var volume := clampf(float(Settings.values.get("dialogue_volume", 35)) / 100.0, 0.0, 1.0)
		if count - _last_tick >= 3 and volume > 0.0 and speed != 3:
			_last_tick = count
			_voice.volume_db = linear_to_db(volume) - 8.0
			_voice.pitch_scale = 0.95 + float(count % 5) * 0.025
			_voice.play()
		if count >= _line.text.length(): _update_next()
	elif bool(Settings.values.get("dialogue_auto", false)):
		_auto_wait += delta
		if _auto_wait >= clampf(float(_line.text.length()) / 28.0, 2.0, 7.0): advance()

func _update_next() -> void:
	_next.text = ("Escolher resposta" if _event_active and _event_choice.is_empty() else "Concluir") if _index + 1 >= _lines.size() else "Continuar  ›"

## Elenco principal: submenu direto nos dois estilos de interface.
## Os NPCs de teste continuam usando a alternância original.
func _topic_pressed() -> void:
	if not DIALOGUES.has_individual_topics(_id):
		cycle_topic()
		return
	if not _owns_pause or _closed or _topic_locked or not _menu_open or _topic_ids.size() <= 1: return
	if _topic_picker_open:
		_close_topic_picker()
		return
	_gift_confirm = false
	_romance_confirm = false
	_update_gift_button()
	_update_romance_button()
	_reset_marriage_confirmation()
	_topic_picker_open = true
	_topic_picker_visibility.clear()
	for child in _actions.get_children():
		var action := child as Button
		if action == _topic_button or action in _topic_choices: continue
		_topic_picker_visibility[action] = action.visible
		action.hide()
	_topic_button.text = "Voltar  ‹  •  Q"
	for i in range(_topic_choices.size()):
		var choice := _topic_choices[i]
		choice.visible = i + 1 < _topic_ids.size()
		if choice.visible: choice.text = DIALOGUES.topic_label(_topic_ids[i + 1]) + "  ›"
	_header.text = "SOBRE O QUE VAMOS CONVERSAR?"
	_counter.text = "Escolha um assunto"
	_sync_floating_menu()
	_layout.call_deferred()

func _close_topic_picker() -> void:
	if not _topic_picker_open: return
	_topic_picker_open = false
	for action in _topic_picker_visibility:
		if is_instance_valid(action): action.visible = bool(_topic_picker_visibility[action])
	_topic_picker_visibility.clear()
	for choice in _topic_choices: choice.hide()
	_topic_button.text = "Assuntos  ›  •  Q"
	_header.text = "O QUE DESEJA FAZER?"
	_counter.text = "Escolha uma opção"
	_sync_floating_menu()
	_layout.call_deferred()

func _choose_topic(index: int) -> void:
	if not _owns_pause or _closed or not _topic_picker_open or _topic_locked: return
	if index < 0 or index + 1 >= _topic_ids.size(): return
	var topic := _topic_ids[index + 1]
	var entry := DIALOGUES.select_topic(_id, _record, _context, topic)
	if entry.is_empty(): return
	_close_topic_picker()
	_topic_index = index + 1
	_entry = entry
	_lines = entry["lines"].duplicate()
	_expressions = entry.get("expressions", []).duplicate()
	_index = 0
	_begin_conversation()

## Pode escolher o tema antes de começar a avançar as falas.
func cycle_topic() -> void:
	if not _owns_pause or _closed or _topic_locked or _topic_picker_open or _topic_ids.size() <= 1: return
	_gift_confirm = false
	_romance_confirm = false
	_update_gift_button()
	_update_romance_button()
	_reset_marriage_confirmation()
	for attempt in range(_topic_ids.size()):
		_topic_index = (_topic_index + 1) % _topic_ids.size()
		var topic := _topic_ids[_topic_index]
		var entry := _normal_entry.duplicate(true) if topic.is_empty() else DIALOGUES.select_topic(_id, _record, _context, topic)
		if entry.is_empty(): continue
		_entry = entry
		_lines = entry["lines"].duplicate()
		_expressions = entry.get("expressions", []).duplicate()
		_index = 0
		_topic_button.text = "Assunto: %s  •  Q" % ("conversa normal" if topic.is_empty() else DIALOGUES.topic_label(topic))
		_show_line()
		_layout.call_deferred()
		return

func advance() -> void:
	if not _owns_pause or _closed or _event_waiting or _event_directing or _topic_picker_open: return
	if _menu_open:
		_begin_conversation()
		return
	_topic_locked = true
	_event_button.disabled = true
	_topic_button.disabled = true
	_gift_button.disabled = true
	_romance_button.disabled = true
	_marriage_button.disabled = true
	_cancel_engagement_button.disabled = true
	_marriage_confirm = ""
	_romance_confirm = false
	_gift_confirm = false
	if _line.visible_characters < _line.text.length():
		_line.visible_characters = _line.text.length()
		_voice.stop()
		_auto_wait = 0.0
		_update_next()
	elif _index + 1 < _lines.size():
		_index += 1
		if _event_active and _event_line_steps.has(str(_index)):
			_show_event_line_with_steps()
		else:
			_show_line()
	elif _event_active and _event_choice.is_empty():
		_show_event_choices()
	else:
		close(true)

func _input(event: InputEvent) -> void:
	if not _owns_pause or not event is InputEventKey: return
	get_viewport().set_input_as_handled()
	if _closed: return
	if not event.pressed or event.echo: return
	if event.keycode == KEY_ESCAPE:
		if _topic_picker_open: _close_topic_picker()
		else: close(false)
	elif _event_waiting and event.keycode in [KEY_1, KEY_2, KEY_3, KEY_4]:
		var index := [KEY_1, KEY_2, KEY_3, KEY_4].find(event.keycode)
		if index < _event.get("choices", []).size(): _choose_event(index)
	elif event.keycode == KEY_Q: _topic_pressed()
	elif event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER] or event.is_action_pressed("interact"): advance()

func close(completed: bool = false) -> void:
	if _closed: return
	if completed and _event_active and not _event_outro_done and not _event_choice.is_empty() and _index + 1 == _lines.size() and _line.visible_characters >= _line.text.length():
		if _event_finishing: return
		_finish_event_with_outro()
		return
	_closed = true
	var saved := false
	if completed and _owns_pause and str(Saves.current.get("id", "")) == _world_id:
		if _ceremony_active:
			if _index + 1 == _lines.size() and _line.visible_characters >= _line.text.length():
				saved = bool(NPCManager.change_marriage(_id, _context, "ceremony").get("ok", false))
		elif _event_active:
			if not _event_choice.is_empty() and _index + 1 == _lines.size() and _line.visible_characters >= _line.text.length():
				saved = NPCManager.finish_relationship_event(_id, _context, str(_event["id"]), _event_choice, _event_trigger)
		else:
			if _gift_delivered or _romance_completed or _marriage_completed:
				saved = true
			elif not _menu_open and not _topic_picker_open and _index + 1 == _lines.size() and _line.visible_characters >= _line.text.length():
				saved = NPCManager.complete_dialogue(_id, str(_entry["id"]), _day, _context)
	if _event_active and not _event.is_empty():
		NPCManager.cancel_relationship_event(_id, str(_event.get("id", "")), _world_id)
	_release_director(saved)
	set_process(false)
	_voice.stop()
	if is_instance_valid(_opening): _opening.kill()
	if is_instance_valid(_portrait_tween): _portrait_tween.kill()
	_finish_portrait_transition()
	var fade := create_tween()
	fade.tween_property(_root, "modulate:a", 0.0, 0.12)
	fade.tween_callback(_finish_close.bind(saved))

func _finish_close(saved: bool) -> void:
	_root.hide()
	set_process_input(false)
	_release_pause()
	finished.emit(saved)
	queue_free()

func _release_pause() -> void:
	if not _owns_pause: return
	_owns_pause = false
	if is_in_group(ACTIVE_GROUP): remove_from_group(ACTIVE_GROUP)
	if is_instance_valid(_dialogue_actor) and not _dialogue_actor.is_queued_for_deletion():
		if _actor_suspended_by_panel:
			_dialogue_actor.call("resume_walk_after_interaction")
		elif _dialogue_actor is CharacterBody2D:
			(_dialogue_actor as CharacterBody2D).velocity = Vector2.ZERO
			if _dialogue_actor.has_method("set_motion"):
				_dialogue_actor.call("set_motion", Vector2.ZERO)
		if not _actor_suspended_by_panel:
			_dialogue_actor.set_physics_process(_actor_physics_before)
			_dialogue_actor.set_process(_actor_process_before)
	_actor_suspended_by_panel = false

func _exit_tree() -> void:
	if _event_active and not _event.is_empty():
		NPCManager.cancel_relationship_event(_id, str(_event.get("id", "")), _world_id)
	_release_director(false)
	_release_pause()


func _update_gift_button() -> void:
	_gift_button.visible = bool(_record.get("met", false)) and is_instance_valid(_gift_source) and _gift_source.has_method("npc_gift_offer")
	if not _gift_button.visible: return
	_gift_offer = _gift_source.call("npc_gift_offer", _id, _context)
	var available := bool(_gift_offer.get("ok", false))
	_gift_button.disabled = not available or _topic_locked
	var birthday := bool(_gift_offer.get("birthday", false))
	var count := int(_gift_offer.get("count", 0))
	var suffix := " • Aniversário ×3" if birthday else " • %d/2 na semana" % mini(count, 2)
	_gift_button.text = "Presentear: %s%s" % [str(_gift_offer.get("name", "")), suffix] if available else str(_gift_offer.get("message", "Presente indisponível"))

func _gift_pressed() -> void:
	if not _owns_pause or _closed or _topic_locked or not is_instance_valid(_gift_source) or str(Saves.current.get("id", "")) != _world_id: return
	_romance_confirm = false
	_update_romance_button()
	_reset_marriage_confirmation()
	if not _gift_confirm:
		_gift_confirm = true
		_gift_button.text = "Confirmar 1 × %s%s" % [str(_gift_offer.get("name", "item")), " (aniversário ×3)" if bool(_gift_offer.get("birthday", false)) else ""]
		return
	_gift_confirm = false
	var result: Dictionary = _gift_source.call("npc_give_selected_gift", _id, _context, _gift_offer)
	if not bool(result.get("ok", false)):
		_update_gift_button()
		_gift_button.text = str(result.get("message", "Entrega cancelada."))
		return
	_gift_delivered = true
	_topic_locked = true
	_topic_button.hide()
	_gift_button.hide()
	_romance_button.hide()
	_marriage_button.hide()
	_cancel_engagement_button.hide()
	_event_button.hide()
	var delta := int(result.get("delta", 0))
	var count := int(result.get("count", 0))
	var summary := "Presentes nesta semana: %d/2." % mini(count, 2)
	if count > 2: summary += " Presente extra de aniversário entregue."
	if bool(result.get("birthday", false)): summary = "Multiplicador de aniversário ×3. " + summary
	_expressions = [str({"love": "happy", "like": "happy", "neutral": "serious", "dislike": "sad", "hate": "angry"}.get(str(result.get("taste", "")), "serious")), "serious"]
	_lines = [str(result.get("reaction", "Obrigado!")), "Presente entregue: %s. Amizade: %s%d. %s" % [str(result.get("name", "")), "+" if delta > 0 else "", delta, summary]]
	_index = 0
	_show_line()
	_layout.call_deferred()


func _update_romance_button() -> void:
	_romance_offer = NPCManager.romance_offer(_id, _context)
	_romance_button.visible = bool(_romance_offer.get("visible", false))
	if not _romance_button.visible: return
	_romance_button.disabled = not bool(_romance_offer.get("ok", false)) or _topic_locked
	_romance_button.text = ("Terminar namoro" if _romance_offer.get("action", "") == "break_up" else "Declarar sentimentos") if bool(_romance_offer.get("ok", false)) else str(_romance_offer.get("message", "Romance indisponível"))

func _romance_pressed() -> void:
	if not _owns_pause or _closed or _topic_locked or not bool(_romance_offer.get("ok", false)) or str(Saves.current.get("id", "")) != _world_id: return
	_gift_confirm = false
	_update_gift_button()
	_reset_marriage_confirmation()
	var action := str(_romance_offer.get("action", ""))
	if not _romance_confirm:
		_romance_confirm = true
		_romance_button.text = "Confirmar término (volta ao limite de amizade)" if action == "break_up" else "Confirmar declaração de sentimentos"
		return
	_romance_confirm = false
	var result := NPCManager.change_romance(_id, _context, action)
	if not bool(result.get("ok", false)):
		_update_romance_button()
		_romance_button.text = str(result.get("message", "Ação cancelada."))
		return
	_romance_completed = true
	_topic_locked = true
	_topic_button.hide()
	_gift_button.hide()
	_romance_button.hide()
	_marriage_button.hide()
	_cancel_engagement_button.hide()
	_event_button.hide()
	_expressions = ["shy", "happy"] if action == "declare" else ["sad", "serious"]
	_lines = result["lines"].duplicate()
	_lines.append("Namoro iniciado! Limite ampliado para 14 corações." if action == "declare" else "Namoro encerrado. Limite de amizade: 10 corações.")
	_index = 0
	_show_line()
	_layout.call_deferred()


func _release_director(completed: bool) -> void:
	if not is_instance_valid(_event_director): return
	if _event_director.scene_ended.is_connected(_director_ended): _event_director.scene_ended.disconnect(_director_ended)
	var snapshot: Dictionary = _event_director.call("snapshot")
	if bool(snapshot.get("active", false)) and str(snapshot.get("event_id", "")) == str(_event.get("id", "")) and str(snapshot.get("npc_id", "")) == _id:
		_event_director.call("end_scene", completed, "completed" if completed else "dialogue_cancelled")
	_event_director = null

func _apply_cinematic_layout() -> void:
	_cinematic = true
	_floating_mode = false
	_portrait_card.custom_minimum_size = Vector2(126, 126)
	_portrait_well.custom_minimum_size = Vector2(110, 110)
	_speaker.custom_minimum_size.x = 126
	_speaker.add_theme_font_size_override("font_size", 16)
	_line.custom_minimum_size.y = 68
	_line.fit_content = false
	_line.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_line.add_theme_font_size_override("normal_font_size", 18)
	_dialogue.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_dialogue.add_theme_constant_override("separation", 6)
	for button in _choice_buttons:
		button.custom_minimum_size.y = 34

func _director_ended(_success: bool, _reason: String) -> void:
	if not _closed: close(false)

func _start_event() -> void:
	if not _owns_pause or _closed or _topic_locked or str(Saves.current.get("id", "")) != _world_id: return
	var fresh := NPCManager.begin_relationship_event(_id, _context, str(_event.get("id", "")), _event_trigger)
	if fresh.is_empty():
		if _opening_forced: close(false)
		return
	_event = fresh
	var director := get_tree().get_first_node_in_group("npc_event_director") as SCENE_DIRECTOR
	if is_instance_valid(director) and is_instance_valid(_dialogue_actor) and _dialogue_actor.has_method("begin_event_control"):
		if not bool(director.call("begin", _id, str(_event["id"]), _dialogue_actor)):
			NPCManager.cancel_relationship_event(_id, str(_event["id"]), _world_id)
			if _opening_forced or bool(_event.get("cinematic", false)): close(false)
			return
		_event_director = director
		director.scene_ended.connect(_director_ended, CONNECT_ONE_SHOT)
	elif not _event.get("intro_steps", []).is_empty() or not _event.get("outro_steps", []).is_empty():
		NPCManager.cancel_relationship_event(_id, str(_event["id"]), _world_id)
		if _opening_forced or bool(_event.get("cinematic", false)): close(false)
		return
	_event_active = true
	if bool(_event.get("cinematic", false)): _apply_cinematic_layout()
	_topic_locked = true
	_gift_confirm = false
	_romance_confirm = false
	_topic_button.hide()
	_gift_button.hide()
	_romance_button.hide()
	_marriage_button.hide()
	_cancel_engagement_button.hide()
	_event_button.hide()
	_speaker.text = str(DB.info(_id).get("name", _id)) if _cinematic else str(DB.info(_id).get("name", _id)) + " • " + str(_event["title"])
	_expressions = _event.get("expressions", []).duplicate()
	_lines = _event["lines"].duplicate()
	_event_line_steps = _event.get("line_steps", {}).duplicate(true)
	_index = 0
	if is_instance_valid(_event_director):
		_event_directing = true
		_root.hide()
		var ok: bool = await _event_director.play_intro(_event)
		if _closed: return
		_event_directing = false
		if not ok or str(Saves.current.get("id", "")) != _world_id:
			push_warning("Evento interrompido: percurso ou recurso indisponível (" + str(_event.get("id", "")) + ")")
			close(false)
			return
		_root.show()
	_show_line()
	_layout.call_deferred()
	_queue_cinematic_layout()

## Ações entre falas, opt-in. A sessão só grava após conclusão do outro.
func _show_event_line_with_steps() -> void:
	if not is_instance_valid(_event_director):
		close(false)
		return
	_event_directing = true
	_root.hide()
	_voice.stop()
	var ok: bool = await _event_director.play_steps(_event_line_steps[str(_index)])
	if _closed: return
	_event_directing = false
	if not ok or str(Saves.current.get("id", "")) != _world_id:
		close(false)
		return
	_root.show()
	_show_line()
	_layout.call_deferred()
	_queue_cinematic_layout()

func _finish_event_with_outro() -> void:
	_event_finishing = true
	if is_instance_valid(_event_director):
		_event_directing = true
		_root.hide()
		var option := EVENTS.choice(_event, _event_choice)
		var ok: bool = await _event_director.play_outro(_event, option)
		if _closed: return
		_event_directing = false
		if not ok or str(Saves.current.get("id", "")) != _world_id:
			close(false)
			return
		_root.show()
	_event_outro_done = true
	_event_finishing = false
	close(true)

func _show_event_choices() -> void:
	if not _event_active or not _event_choice.is_empty(): return
	_event_waiting = true
	var options: Array = _event.get("choices", [])
	for i in range(_choice_buttons.size()):
		_choice_buttons[i].visible = i < options.size()
		if i < options.size(): _choice_buttons[i].text = "%d. %s" % [i + 1, str(options[i]["text"])]
	_event_choices.show()
	_next.disabled = true
	_counter.text = "Escolha uma resposta • 1 / %d" % _event.get("choices", []).size()
	_layout.call_deferred()
	_queue_cinematic_layout()

func _choose_event(index: int) -> void:
	if not _owns_pause or _closed or _event_directing or not _event_waiting or index < 0 or index >= _event["choices"].size(): return
	var option: Dictionary = _event["choices"][index]
	_event_choice = str(option["id"])
	_event_waiting = false
	_event_choices.hide()
	_next.disabled = false
	if is_instance_valid(_event_director) and not option.get("response_steps", []).is_empty():
		_event_directing = true
		_root.hide()
		var ok: bool = await _event_director.play_steps(option["response_steps"])
		if _closed: return
		_event_directing = false
		if not ok:
			close(false)
			return
		_root.show()
	_expressions = option.get("expressions", []).duplicate()
	_lines = option["lines"].duplicate()
	_event_line_steps = option.get("line_steps", {}).duplicate(true)
	_index = 0
	_show_line()
	_layout.call_deferred()
	_queue_cinematic_layout()


func _update_marriage_buttons() -> void:
	_marriage_offer = NPCManager.marriage_offer(_id, _context)
	_marriage_button.visible = bool(_marriage_offer.get("visible", false))
	_marriage_button.disabled = not bool(_marriage_offer.get("ok", false)) or _topic_locked
	var action := str(_marriage_offer.get("action", ""))
	_marriage_button.text = ("Pedir em casamento" if action == "propose" else "Realizar cerimônia") if bool(_marriage_offer.get("ok", false)) else str(_marriage_offer.get("message", "Casamento indisponível"))
	_cancel_engagement_button.visible = action == "ceremony" and _marriage_button.visible
	_cancel_engagement_button.disabled = _topic_locked or not bool(NPCManager.marriage_offer(_id, _context, "cancel_engagement").get("ok", false))
	_cancel_engagement_button.text = "Cancelar noivado"

func _reset_marriage_confirmation() -> void:
	_marriage_confirm = ""
	_update_marriage_buttons()

func _marriage_pressed(cancel: bool) -> void:
	if not _owns_pause or _closed or _topic_locked or str(Saves.current.get("id", "")) != _world_id: return
	var action := "cancel_engagement" if cancel else str(_marriage_offer.get("action", ""))
	var fresh := NPCManager.marriage_offer(_id, _context, action)
	if not bool(fresh.get("ok", false)): return
	_gift_confirm = false
	_romance_confirm = false
	_update_gift_button()
	_update_romance_button()
	if _marriage_confirm != action:
		_reset_marriage_confirmation()
		_marriage_confirm = action
		if cancel: _cancel_engagement_button.text = "Confirmar cancelamento do noivado"
		elif action == "propose": _marriage_button.text = "Confirmar pedido de casamento"
		else: _marriage_button.text = "Confirmar início da cerimônia"
		return
	_marriage_confirm = ""
	var profile: Dictionary = DB.info(_id).get("marriage_lines", {})
	var lines: Array = profile.get(action, ["Vamos conversar sobre nosso futuro."])
	if action == "ceremony":
		_ceremony_active = true
		_speaker.text = str(DB.info(_id).get("name", _id)) + " • Cerimônia"
	else:
		var result := NPCManager.change_marriage(_id, _context, action)
		if not bool(result.get("ok", false)):
			_update_marriage_buttons()
			return
		_marriage_completed = true
	_topic_locked = true
	_topic_button.hide()
	_gift_button.hide()
	_romance_button.hide()
	_marriage_button.hide()
	_cancel_engagement_button.hide()
	_event_button.hide()
	_expressions = ["shy", "happy"] if action == "propose" else (["happy", "happy"] if action == "ceremony" else ["sad"])
	_lines = lines.duplicate()
	if action == "propose":
		var date := CALENDAR.date_from_day(int(NPCManager.state(_id)["wedding_day"]))
		_lines.append("Noivado iniciado! Cerimônia a partir de %d de %s, ano %d." % [date["day"], date["season"], date["year"]])
	elif action == "ceremony":
		_lines.append("Concluir para registrar o casamento.")
	else: _lines.append("Noivado cancelado. Vocês continuam namorando.")
	_index = 0
	_show_line()
	_layout.call_deferred()
