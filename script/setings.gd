extends Control

@onready var pixel_check: CheckBox = %pixel_check
@onready var pixel_slider: HSlider = %pixel_slider
@onready var pixel_value_label: Label = %PixelValueLabel
@onready var cursor_grid: GridContainer = %CursorGrid
@onready var cursor_label: Label = %CursorLabel

var _cursor_group := ButtonGroup.new()

func _ready() -> void:
	pixel_check.set_pressed_no_signal(Settings.pixel_enabled)
	pixel_check.toggled.connect(_on_pixel_check_toggled)
	pixel_slider.min_value = Settings.PIXEL_MIN
	pixel_slider.max_value = Settings.PIXEL_MAX
	pixel_slider.step = 1
	pixel_slider.set_value_no_signal(Settings.pixel_size)
	pixel_slider.value_changed.connect(_on_pixel_slider_changed)
	_build_cursor_grid()
	_update_pixel_controls()

func _on_pixel_check_toggled(enabled: bool) -> void:
	Settings.set_pixel_enabled(enabled)
	_update_pixel_controls()

func _on_pixel_slider_changed(value: float) -> void:
	Settings.set_pixel_size(int(value))
	_update_pixel_controls()

func _update_pixel_controls() -> void:
	pixel_value_label.text = "Сила пикселизации: %d" % Settings.pixel_size

func _build_cursor_grid() -> void:
	for item in Settings.CURSORS:
		var cell := _make_cursor_cell(item)
		cursor_grid.add_child(cell)
		if item["id"] == Settings.cursor_id:
			cell.set_pressed_no_signal(true)
	_update_cursor_label()

func _make_cursor_cell(item: Dictionary) -> Button:
	var cell := Button.new()
	cell.name = "Cursor_" + str(item["id"])
	cell.custom_minimum_size = Vector2(84, 84)
	cell.toggle_mode = true
	cell.button_group = _cursor_group
	cell.focus_mode = Control.FOCUS_NONE
	cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	cell.tooltip_text = str(item["title"])
	cell.add_theme_stylebox_override("normal", _cell_style(Color(0.141, 0.18, 0.271, 1.0), Color(0.553, 0.678, 0.949, 0.25), 2))
	cell.add_theme_stylebox_override("hover", _cell_style(Color(0.2, 0.259, 0.392, 1.0), Color(0.553, 0.678, 0.949, 0.7), 2))
	cell.add_theme_stylebox_override("pressed", _cell_style(Color(0.239, 0.298, 0.439, 1.0), Color(1.0, 0.749, 0.659, 0.95), 3))
	cell.add_theme_stylebox_override("hover_pressed", _cell_style(Color(0.267, 0.329, 0.475, 1.0), Color(1.0, 0.749, 0.659, 1.0), 3))
	cell.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	if item["texture"] != null:
		var tex := TextureRect.new()
		tex.texture = item["texture"]
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(tex)
		tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tex.offset_left = 14
		tex.offset_top = 14
		tex.offset_right = -14
		tex.offset_bottom = -14
	else:
		var letter := Label.new()
		letter.text = "A"
		letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
		letter.add_theme_font_size_override("font_size", 34)
		letter.add_theme_color_override("font_color", Color(0.92, 0.94, 0.98, 1.0))
		cell.add_child(letter)
		letter.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	cell.pressed.connect(_on_cursor_cell_pressed.bind(str(item["id"])))
	return cell

func _cell_style(bg: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(14)
	return style

func _on_cursor_cell_pressed(id: String) -> void:
	Settings.set_cursor(id)
	_update_cursor_label()

func _update_cursor_label() -> void:
	cursor_label.text = "Курсор: " + str(Settings.get_cursor(Settings.cursor_id)["title"])

func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scens/menu.tscn")
