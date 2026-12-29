extends PanelContainer


signal item_selected(item: Dictionary)

const COLUMNS := 3
const CELL_SIZE := Vector2(92.0, 92.0)
const SPRITE_SCALE := 3.0
const PREVIEW_SCALE := 0.62
const SLIDE_DISTANCE := 70.0
const HIDE_DELAY := 0.25
const HIDE_GRACE_PX := 24.0
const TOOLTIP_WIDTH := 250.0
const TOOLTIP_OFFSET := Vector2(18.0, 22.0)

@onready var grid: GridContainer = %Grid
@onready var selected_label: Label = %SelectedLabel

var current_item: Dictionary = {}
var is_open := false
var _cells: Array[Button] = []
var _group := ButtonGroup.new()
var _rest_left := 0.0
var _rest_right := 0.0
var _panel_tween: Tween
var _outside_time := 0.0
var _was_inside := false
var _cells_intro_done := false
var _tooltip: PanelContainer
var _tooltip_title: Label
var _tooltip_desc: Label
var _tooltip_tween: Tween
var _tooltip_active := false

func _ready() -> void:
	grid.columns = COLUMNS
	_build_cells()
	if not _cells.is_empty():
		_select_item(Items.LIST[0], _cells[0], false)
	_rest_left = offset_left
	_rest_right = offset_right
	_apply_hidden_state(true)
	_build_tooltip.call_deferred()

func _build_cells() -> void:
	for item in Items.LIST:
		var cell := _make_cell(item)
		grid.add_child(cell)
		_cells.append(cell)

func _make_cell(item: Dictionary) -> Button:
	var cell := Button.new()
	cell.name = "Cell_" + str(item.get("id", "item"))
	cell.custom_minimum_size = CELL_SIZE
	cell.toggle_mode = true
	cell.button_group = _group
	cell.focus_mode = Control.FOCUS_NONE
	cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	cell.add_theme_stylebox_override("normal", _make_style(Color(0.141, 0.18, 0.271, 1.0), Color(0.553, 0.678, 0.949, 0.25), 2))
	cell.add_theme_stylebox_override("hover", _make_style(Color(0.2, 0.259, 0.392, 1.0), Color(0.553, 0.678, 0.949, 0.7), 2))
	cell.add_theme_stylebox_override("pressed", _make_style(Color(0.239, 0.298, 0.439, 1.0), Color(1.0, 0.749, 0.659, 0.95), 3))
	cell.add_theme_stylebox_override("hover_pressed", _make_style(Color(0.267, 0.329, 0.475, 1.0), Color(1.0, 0.749, 0.659, 1.0), 3))
	cell.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	if item.get("empty", false):

		var dash := Label.new()
		dash.text = "—"
		dash.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dash.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		dash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dash.add_theme_font_size_override("font_size", 34)
		dash.add_theme_color_override("font_color", Color(0.62, 0.68, 0.82, 1.0))
		cell.add_child(dash)
		dash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		var preview := Sprite2D.new()
		preview.texture = item.get("texture")
		preview.modulate = item.get("color", Color.WHITE)
		preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		preview.scale = Vector2.ONE * SPRITE_SCALE * PREVIEW_SCALE
		preview.position = CELL_SIZE * 0.5
		cell.add_child(preview)

	cell.resized.connect(func() -> void: cell.pivot_offset = cell.size * 0.5)
	cell.pressed.connect(_on_cell_pressed.bind(item, cell))
	cell.mouse_entered.connect(_on_cell_hover.bind(cell, item, true))
	cell.mouse_exited.connect(_on_cell_hover.bind(cell, item, false))
	return cell

func _make_style(bg: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(14)
	return style


func toggle() -> void:
	if is_open:
		close()
	else:
		open()

func open() -> void:
	if is_open:
		return
	is_open = true
	visible = true
	_was_inside = false
	_outside_time = 0.0
	offset_left = _rest_left + SLIDE_DISTANCE
	offset_right = _rest_right + SLIDE_DISTANCE
	modulate.a = 0.0
	_kill_panel_tween()
	_panel_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_panel_tween.tween_property(self, "offset_left", _rest_left, 0.28)
	_panel_tween.tween_property(self, "offset_right", _rest_right, 0.28)
	_panel_tween.tween_property(self, "modulate:a", 1.0, 0.22)
	if not _cells_intro_done:
		_cells_intro_done = true
		_play_cells_intro()

func close() -> void:
	if not is_open:
		return
	is_open = false
	_hide_tooltip()
	_kill_panel_tween()
	_panel_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_panel_tween.tween_property(self, "offset_left", _rest_left + SLIDE_DISTANCE, 0.22)
	_panel_tween.tween_property(self, "offset_right", _rest_right + SLIDE_DISTANCE, 0.22)
	_panel_tween.tween_property(self, "modulate:a", 0.0, 0.18)
	_panel_tween.chain().tween_callback(_finish_close)

func _finish_close() -> void:
	if is_open:
		return
	_apply_hidden_state(true)

func _apply_hidden_state(hidden: bool) -> void:
	visible = not hidden
	if hidden:
		offset_left = _rest_left + SLIDE_DISTANCE
		offset_right = _rest_right + SLIDE_DISTANCE
		modulate.a = 0.0

func _kill_panel_tween() -> void:
	if _panel_tween and _panel_tween.is_valid():
		_panel_tween.kill()

func _process(delta: float) -> void:
	if _tooltip_active:
		_update_tooltip_position()
	if not is_open:
		return
	var zone := get_global_rect().grow(HIDE_GRACE_PX)
	if zone.has_point(get_global_mouse_position()):
		_was_inside = true
		_outside_time = 0.0
	elif _was_inside:

		_outside_time += delta
		if _outside_time >= HIDE_DELAY:
			close()

func _on_cell_pressed(item: Dictionary, cell: Button) -> void:
	_select_item(item, cell, true)

func _select_item(item: Dictionary, cell: Button, animated: bool) -> void:
	current_item = item
	if not cell.button_pressed:
		cell.button_pressed = true
	selected_label.text = "Выбрано: " + str(item.get("title", ""))
	item_selected.emit(item)
	if animated:
		_bounce(cell)
		_pop_label()

func _on_cell_hover(cell: Button, item: Dictionary, entered: bool) -> void:
	if not is_instance_valid(cell):
		return
	if entered:
		_show_tooltip(item)
	else:
		_hide_tooltip()
	cell.pivot_offset = cell.size * 0.5
	_kill_tween(cell)
	var tween := cell.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(cell, "scale", Vector2.ONE * (1.08 if entered else 1.0), 0.16)
	cell.set_meta("anim_tween", tween)

func _build_tooltip() -> void:
	var host := get_parent() as Control
	if host == null:
		return
	_tooltip = PanelContainer.new()
	_tooltip.visible = false
	_tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tooltip.z_index = 50
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.086, 0.106, 0.153, 0.97)
	style.border_color = Color(1.0, 0.749, 0.659, 0.55)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.shadow_color = Color(0, 0, 0, 0.35)
	style.shadow_size = 6
	style.shadow_offset = Vector2(0, 3)
	_tooltip.add_theme_stylebox_override("panel", style)
	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 10)
	_tooltip.add_child(margin)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 4)
	margin.add_child(column)
	_tooltip_title = Label.new()
	_tooltip_title.add_theme_font_size_override("font_size", 22)
	_tooltip_title.add_theme_color_override("font_color", Color(0.96, 0.97, 1.0, 1.0))
	_tooltip_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_tooltip_title)
	_tooltip_desc = Label.new()
	_tooltip_desc.custom_minimum_size = Vector2(TOOLTIP_WIDTH, 0)
	_tooltip_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tooltip_desc.add_theme_font_size_override("font_size", 18)
	_tooltip_desc.add_theme_color_override("font_color", Color(0.72, 0.77, 0.88, 1.0))
	_tooltip_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_tooltip_desc)
	host.add_child(_tooltip)

func _show_tooltip(item: Dictionary) -> void:
	if _tooltip == null:
		return
	_tooltip_active = true
	_tooltip_title.text = str(item.get("title", ""))
	_tooltip_desc.text = str(item.get("description", ""))
	_tooltip.visible = true
	_tooltip.reset_size()
	_update_tooltip_position()
	if _tooltip_tween and _tooltip_tween.is_valid():
		_tooltip_tween.kill()
	_tooltip.modulate.a = 0.0
	_tooltip_tween = _tooltip.create_tween()
	_tooltip_tween.tween_property(_tooltip, "modulate:a", 1.0, 0.12)

func _hide_tooltip() -> void:
	if _tooltip == null or not _tooltip_active:
		_tooltip_active = false
		return
	_tooltip_active = false
	if _tooltip_tween and _tooltip_tween.is_valid():
		_tooltip_tween.kill()
	_tooltip_tween = _tooltip.create_tween()
	_tooltip_tween.tween_property(_tooltip, "modulate:a", 0.0, 0.12)
	_tooltip_tween.tween_callback(_finish_hide_tooltip)

func _finish_hide_tooltip() -> void:
	if not _tooltip_active and _tooltip:
		_tooltip.visible = false

func _update_tooltip_position() -> void:
	if _tooltip == null:
		return
	var mouse := get_global_mouse_position()
	var vp := get_viewport_rect().size
	var tip := _tooltip.size
	var pos := mouse + TOOLTIP_OFFSET
	if pos.x + tip.x > vp.x - 8.0:
		pos.x = mouse.x - tip.x - TOOLTIP_OFFSET.x
	if pos.y + tip.y > vp.y - 8.0:
		pos.y = mouse.y - tip.y - TOOLTIP_OFFSET.y
	pos.x = clampf(pos.x, 8.0, maxf(8.0, vp.x - tip.x - 8.0))
	pos.y = clampf(pos.y, 8.0, maxf(8.0, vp.y - tip.y - 8.0))
	_tooltip.global_position = pos

func _bounce(cell: Button) -> void:
	cell.pivot_offset = cell.size * 0.5
	_kill_tween(cell)
	var tween := cell.create_tween()
	tween.tween_property(cell, "scale", Vector2(1.14, 1.14), 0.08).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(cell, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	cell.set_meta("anim_tween", tween)

func _pop_label() -> void:
	selected_label.pivot_offset = selected_label.size * 0.5
	selected_label.scale = Vector2(1.15, 1.15)
	var tween := selected_label.create_tween()
	tween.tween_property(selected_label, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _kill_tween(cell: Button) -> void:
	if not cell.has_meta("anim_tween"):
		return
	var old: Variant = cell.get_meta("anim_tween")
	if old is Tween and old.is_valid():
		old.kill()

func _play_cells_intro() -> void:
	for i in range(_cells.size()):
		var cell := _cells[i]
		var delay := i * 0.05
		cell.pivot_offset = cell.size * 0.5
		cell.scale = Vector2(0.6, 0.6)
		cell.modulate.a = 0.0
		_kill_tween(cell)
		var tween := cell.create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(cell, "scale", Vector2.ONE, 0.35).set_delay(delay)
		tween.tween_property(cell, "modulate:a", 1.0, 0.2).set_delay(delay)
		cell.set_meta("anim_tween", tween)
