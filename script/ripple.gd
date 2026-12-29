class_name Ripple
extends Node2D
## Эффект удара: мягкая вспышка и расходящиеся кольца. Создаётся в коде через Ripple.spawn().

var max_radius := 120.0
var duration := 0.5
var base_width := 4.0
var ring_count := 2
var ring_delay := 0.08
var ripple_color := Color.WHITE
var flash_time := 0.18

var _time := 0.0

func _ready() -> void:
	add_to_group("ripple")

func setup(impact_speed: float, color: Color) -> void:
	var strength := clampf((impact_speed - 150.0) / 1000.0, 0.1, 1.0)
	max_radius = lerpf(55.0, 260.0, strength)
	duration = lerpf(0.35, 0.75, strength)
	base_width = lerpf(2.0, 7.0, strength)
	ring_count = 3 if strength > 0.65 else (2 if strength > 0.3 else 1)
	ripple_color = color
	queue_redraw()

static func spawn(parent: Node, pos: Vector2, impact_speed: float, color: Color) -> Ripple:
	var fx := Ripple.new()
	parent.add_child(fx)
	fx.global_position = pos
	fx.z_index = 5
	fx.setup(impact_speed, color)
	return fx

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()
	var total_life := duration + (ring_count - 1) * ring_delay
	if _time >= total_life:
		queue_free()

func _draw() -> void:
	# Мягкая вспышка в центре в первый миг после удара.
	if _time < flash_time:
		var f := 1.0 - _time / flash_time
		var flash_color := Color(ripple_color.r, ripple_color.g, ripple_color.b, 0.35 * f * f)
		draw_circle(Vector2.ZERO, max_radius * 0.35 * (1.0 - f * 0.5), flash_color, true, -1.0, true)

	for i in range(ring_count):
		var ring_time := _time - i * ring_delay
		if ring_time < 0.0:
			continue
		var t := ring_time / duration
		if t >= 1.0:
			continue
		var ease_t := 1.0 - pow(1.0 - t, 3.0)
		var current_radius := lerpf(10.0, max_radius * (1.0 - i * 0.15), ease_t)
		var current_width := lerpf(base_width, 0.5, t)
		var col := ripple_color
		col.a = lerpf(0.8, 0.0, t)
		draw_arc(Vector2.ZERO, current_radius, 0.0, TAU, 48, col, current_width, true)
