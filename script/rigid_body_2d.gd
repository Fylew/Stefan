extends RigidBody2D
## Общий скрипт для физических фигур (шар, квадрат, треугольник).
## Пока фигуру удерживают, она тянется к курсору через linear_velocity,
## поэтому при отпускании сохраняет скорость и летит дальше физически.

@export var drag_strength: float = 16.0
@export var max_drag_speed: float = 2400.0
@export var min_hit_speed: float = 200.0
@export var impact_cooldown: float = 0.08

var is_dragging := false
var _hit_cooldown := 0.0
var _last_speed := 0.0
var _squash_tween: Tween

@onready var visual: Node2D = $Visual

func _ready() -> void:
	input_pickable = true
	contact_monitor = true
	max_contacts_reported = 8
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		start_drag()
		get_viewport().set_input_as_handled()

func _input(event: InputEvent) -> void:
	if is_dragging and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		stop_drag()

func start_drag() -> void:
	is_dragging = true
	sleeping = false

func stop_drag() -> void:
	is_dragging = false

func _physics_process(delta: float) -> void:
	if _hit_cooldown > 0.0:
		_hit_cooldown -= delta

	if is_dragging:
		var to_mouse := get_global_mouse_position() - global_position
		linear_velocity = (to_mouse * drag_strength).limit_length(max_drag_speed)
		angular_velocity *= 0.8

	_last_speed = linear_velocity.length()

func _on_body_entered(other: Node) -> void:
	if _hit_cooldown > 0.0:
		return
	# Скорость до столкновения надёжнее, чем скорость в момент сигнала (её уже погасил удар).
	var impact_speed := maxf(_last_speed, linear_velocity.length())
	if impact_speed < min_hit_speed:
		return
	_hit_cooldown = impact_cooldown
	_play_squash()

	var contact_point := global_position
	if other is Node2D:
		var dir: Vector2 = (other as Node2D).global_position - global_position
		if dir.length_squared() > 0.01:
			contact_point = global_position + dir.normalized() * _radius()

	var raw_color: Variant = visual.get("color") if visual else null
	var fx_color: Color = raw_color if raw_color is Color else Color.WHITE
	Ripple.spawn(get_parent(), contact_point, impact_speed, fx_color)

func _radius() -> float:
	var raw_radius: Variant = visual.get("radius") if visual else null
	return raw_radius if raw_radius is float else 46.0

func _play_squash() -> void:
	if visual == null:
		return
	if _squash_tween and _squash_tween.is_valid():
		_squash_tween.kill()
	visual.scale = Vector2(1.22, 0.8)
	_squash_tween = create_tween()
	_squash_tween.tween_property(visual, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
