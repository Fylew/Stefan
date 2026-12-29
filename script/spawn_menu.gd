extends PanelContainer
## Правая панель выбора предмета: квадратные ячейки 3 в ряд с миниатюрами.
## Скрыта по умолчанию; открывается/закрывается по ПКМ (level.gd вызывает toggle()),
## сама плавно прячется, когда курсор выходит из зоны панели.

signal item_selected(item: Dictionary)

const COLUMNS := 3
const CELL_SIZE := Vector2(92.0, 92.0)
const PREVIEW_SCALE := 0.62
const PREVIEW_SCRIPT := preload("res://script/shape_visual.gd")
const SLIDE_DISTANCE := 70.0
const HIDE_DELAY := 0.25
const HIDE_GRACE_PX := 24.0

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

func _ready() -> void:
	grid.columns = COLUMNS
	_build_cells()
	if not _cells.is_empty():
		_select_item(Items.LIST[0], _cells[0], false)
	_rest_left = offset_left
	_rest_right = offset_right
	_apply_hidden_state(true)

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
		# Ячейка «ничего»: прочерк вместо миниатюры.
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
		# Миниатюра предмета внутри ячейки.
		var preview: Node2D = PREVIEW_SCRIPT.new()
		preview.set("shape", int(item.get("preview_shape", 0)))
		preview.set("color", item.get("color", Color.WHITE))
		preview.scale = Vector2.ONE * PREVIEW_SCALE
		preview.position = CELL_SIZE * 0.5
		cell.add_child(preview)

	cell.resized.connect(func() -> void: cell.pivot_offset = cell.size * 0.5)
	cell.pressed.connect(_on_cell_pressed.bind(item, cell))
	cell.mouse_entered.connect(_on_cell_hover.bind(cell, true))
	cell.mouse_exited.connect(_on_cell_hover.bind(cell, false))
	return cell

func _make_style(bg: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(14)
	return style

# --- Открытие / закрытие панели ---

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
	if not is_open:
		return
	var zone := get_global_rect().grow(HIDE_GRACE_PX)
	if zone.has_point(get_global_mouse_position()):
		_was_inside = true
		_outside_time = 0.0
	elif _was_inside:
		# Курсор уже заходил в меню и вышел из его зоны — плавно прячем.
		_outside_time += delta
		if _outside_time >= HIDE_DELAY:
			close()

# --- Ячейки и анимации ---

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

func _on_cell_hover(cell: Button, entered: bool) -> void:
	if not is_instance_valid(cell):
		return
	cell.pivot_offset = cell.size * 0.5
	_kill_tween(cell)
	var tween := cell.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(cell, "scale", Vector2.ONE * (1.08 if entered else 1.0), 0.16)
	cell.set_meta("anim_tween", tween)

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
