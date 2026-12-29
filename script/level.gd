extends Node2D
## Уровень-песочница: стены по периметру окна, меню предметов по ПКМ и спавн по клику.
## Предметы — сцены RigidBody2D из scens/ (см. Items.LIST); каждый новый получает следующий цвет палитры.
## Кнопка «Удалить фигуры» опускает нижнюю стену — всё падает вниз и удаляется; повторное нажатие возвращает стену.

const WALL_THICKNESS := 140.0
const MAX_OBJECTS := 80
const SPAWN_MARGIN := 60.0
const FLOOR_KILL_MARGIN := 160.0
const FLOOR_SLIDE_TIME := 0.45

@onready var ceiling_shape: CollisionShape2D = $Walls/Ceiling
@onready var left_shape: CollisionShape2D = $Walls/LeftWall
@onready var right_shape: CollisionShape2D = $Walls/RightWall
@onready var floor_body: AnimatableBody2D = $Floor
@onready var floor_shape: CollisionShape2D = $Floor/FloorShape
@onready var floor_visual: ColorRect = $Floor/FloorVisual
@onready var ball: RigidBody2D = $Ball
@onready var back_button: Button = %BackButton
@onready var delete_button: Button = %DeleteButton
@onready var spawn_menu = %SpawnMenu

var selected_item: Dictionary = {}
var _next_color := 0
var _floor_open := false
var _floor_tween: Tween

func _ready() -> void:
	back_button.pressed.connect(_go_to_menu)
	delete_button.pressed.connect(_toggle_floor)
	get_viewport().size_changed.connect(_layout_walls)
	_layout_walls()
	_place_ball()
	selected_item = spawn_menu.current_item
	spawn_menu.item_selected.connect(_on_item_selected)

func _on_item_selected(item: Dictionary) -> void:
	selected_item = item

func _layout_walls() -> void:
	var s := get_viewport_rect().size
	var t := WALL_THICKNESS
	# Пол — отдельное тело, чтобы его можно было опустить вниз.
	_set_wall(floor_shape, Vector2(s.x * 0.5, s.y + t * 0.5), Vector2(s.x + t * 2.0, t))
	floor_visual.position = Vector2(0.0, s.y - 12.0)
	floor_visual.size = Vector2(s.x, 12.0)
	floor_body.position.y = _floor_open_distance() if _floor_open else 0.0

	_set_wall(ceiling_shape, Vector2(s.x * 0.5, -t * 0.5), Vector2(s.x + t * 2.0, t))
	_set_wall(left_shape, Vector2(-t * 0.5, s.y * 0.5), Vector2(t, s.y + t * 2.0))
	_set_wall(right_shape, Vector2(s.x + t * 0.5, s.y * 0.5), Vector2(t, s.y + t * 2.0))

func _set_wall(shape_node: CollisionShape2D, pos: Vector2, shape_size: Vector2) -> void:
	shape_node.position = pos
	(shape_node.shape as RectangleShape2D).size = shape_size

func _place_ball() -> void:
	var s := get_viewport_rect().size
	ball.position = Vector2(s.x * 0.5, s.y * 0.38)

func _floor_open_distance() -> float:
	return get_viewport_rect().size.y + 320.0

func _toggle_floor() -> void:
	_floor_open = not _floor_open
	delete_button.text = "Закрыть стену" if _floor_open else "Удалить фигуры"
	if _floor_tween and _floor_tween.is_valid():
		_floor_tween.kill()
	var target_y := _floor_open_distance() if _floor_open else 0.0
	_floor_tween = create_tween()
	_floor_tween.tween_property(floor_body, "position:y", target_y, FLOOR_SLIDE_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

func _physics_process(_delta: float) -> void:
	# Всё, что упало ниже экрана (при открытом поле), удаляем.
	var limit_y := get_viewport_rect().size.y + FLOOR_KILL_MARGIN
	for child in get_children():
		if child is RigidBody2D and child.global_position.y > limit_y:
			child.queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_go_to_menu()
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			spawn_menu.toggle()
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			var spawned := _spawn_at(get_global_mouse_position())
			if spawned:
				get_viewport().set_input_as_handled()

func _spawn_at(pos: Vector2) -> RigidBody2D:
	var scene: PackedScene = selected_item.get("scene")
	# Выбрано «ничего» (scene = null) — клик по полю не спавнит.
	if scene == null:
		return null
	if _object_count() >= MAX_OBJECTS:
		return null
	# Клик по существующему предмету — это захват/перетаскивание, а не спавн.
	if _has_object_at(pos):
		return null

	var shape: RigidBody2D = scene.instantiate()
	add_child(shape)
	shape.global_position = _clamp_to_view(pos)

	var color: Color = Items.PALETTE[_next_color % Items.PALETTE.size()]
	_next_color += 1
	_apply_color(shape, color)
	_play_spawn(shape, color)
	return shape

func _has_object_at(pos: Vector2) -> bool:
	var params := PhysicsPointQueryParameters2D.new()
	params.position = pos
	params.collision_mask = 2
	params.collide_with_bodies = true
	params.collide_with_areas = false
	return not get_world_2d().direct_space_state.intersect_point(params, 1).is_empty()

func _object_count() -> int:
	var count := 0
	for child in get_children():
		if child is RigidBody2D:
			count += 1
	return count

func _clamp_to_view(pos: Vector2) -> Vector2:
	var s := get_viewport_rect().size
	return Vector2(
		clampf(pos.x, SPAWN_MARGIN, s.x - SPAWN_MARGIN),
		clampf(pos.y, SPAWN_MARGIN, s.y - SPAWN_MARGIN)
	)

func _apply_color(shape: Node, color: Color) -> void:
	var visual := shape.get_node_or_null("Visual")
	if visual == null:
		return
	visual.set("color", color)
	if visual is CanvasItem:
		(visual as CanvasItem).queue_redraw()

func _play_spawn(shape: RigidBody2D, color: Color) -> void:
	var visual := shape.get_node_or_null("Visual") as Node2D
	if visual:
		visual.scale = Vector2(0.2, 0.2)
		var tween := shape.create_tween()
		tween.tween_property(visual, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Ripple.spawn(self, shape.global_position, 260.0, color)

func _go_to_menu() -> void:
	get_tree().change_scene_to_file("res://scens/menu.tscn")
