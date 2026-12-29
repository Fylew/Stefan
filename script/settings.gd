extends Node

signal pixel_enabled_changed(enabled: bool)
signal pixel_size_changed(size: int)
signal cursor_changed(id: String)

const PATH := "user://settings.cfg"
const PIXEL_MIN := 2
const PIXEL_MAX := 10
const PIXEL_DEFAULT := 4
const CURSORS := [
	{"id": "default", "title": "Обычный", "texture": null, "hotspot": Vector2.ZERO},
	{"id": "sparks", "title": "1", "texture": preload("res://assets/cursor/m1.png"), "hotspot": Vector2(16, 16)},
	{"id": "snow", "title": "2", "texture": preload("res://assets/cursor/m2.png"), "hotspot": Vector2(16, 16)},
	{"id": "aim", "title": "3", "texture": preload("res://assets/cursor/m3.png"), "hotspot": Vector2(16, 16)},
	{"id": "web", "title": "4", "texture": preload("res://assets/cursor/m4.png"), "hotspot": Vector2(16, 16)},
]

var pixel_enabled := true
var pixel_size := PIXEL_DEFAULT
var cursor_id := "default"

func _ready() -> void:
	_load()
	_apply_cursor()

func set_pixel_enabled(value: bool) -> void:
	if pixel_enabled == value:
		return
	pixel_enabled = value
	_save()
	pixel_enabled_changed.emit(pixel_enabled)

func set_pixel_size(value: int) -> void:
	var clamped := clampi(value, PIXEL_MIN, PIXEL_MAX)
	if pixel_size == clamped:
		return
	pixel_size = clamped
	_save()
	pixel_size_changed.emit(pixel_size)

func set_cursor(id: String) -> void:
	if not _has_cursor(id) or cursor_id == id:
		return
	cursor_id = id
	_apply_cursor()
	_save()
	cursor_changed.emit(cursor_id)

func get_cursor(id: String) -> Dictionary:
	for c in CURSORS:
		if c["id"] == id:
			return c
	return CURSORS[0]

func _has_cursor(id: String) -> bool:
	for c in CURSORS:
		if c["id"] == id:
			return true
	return false

func _apply_cursor() -> void:
	var item := get_cursor(cursor_id)
	var shapes := [
		Input.CURSOR_ARROW, Input.CURSOR_IBEAM, Input.CURSOR_POINTING_HAND,
		Input.CURSOR_CROSS, Input.CURSOR_WAIT, Input.CURSOR_BUSY,
		Input.CURSOR_DRAG, Input.CURSOR_CAN_DROP, Input.CURSOR_FORBIDDEN,
		Input.CURSOR_VSIZE, Input.CURSOR_HSIZE, Input.CURSOR_BDIAGSIZE,
		Input.CURSOR_FDIAGSIZE, Input.CURSOR_MOVE, Input.CURSOR_VSPLIT,
		Input.CURSOR_HSPLIT,
	]
	for shape in shapes:
		Input.set_custom_mouse_cursor(item["texture"], shape, item["hotspot"])

func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	pixel_enabled = bool(cfg.get_value("pixel", "enabled", pixel_enabled))
	pixel_size = clampi(int(cfg.get_value("pixel", "size", pixel_size)), PIXEL_MIN, PIXEL_MAX)
	var saved_cursor := str(cfg.get_value("cursor", "id", cursor_id))
	if _has_cursor(saved_cursor):
		cursor_id = saved_cursor

func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	cfg.set_value("pixel", "enabled", pixel_enabled)
	cfg.set_value("pixel", "size", pixel_size)
	cfg.set_value("cursor", "id", cursor_id)
	cfg.save(PATH)
