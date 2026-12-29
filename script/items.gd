class_name Items
## Список предметов для меню спавна и палитра цветов.
## Новый предмет: добавь строку в LIST (id, title, scene, preview_shape, color).
## preview_shape: 0 — круг, 1 — квадрат, 2 — треугольник (см. script/shape_visual.gd).
## Предмет с "empty": true и scene = null — это «ничего» (клик по полю не спавнит).

const PREVIEW_CIRCLE := 0
const PREVIEW_SQUARE := 1
const PREVIEW_TRIANGLE := 2

const LIST := [
	{
		"id": "none",
		"title": "ничего",
		"scene": null,
		"empty": true,
		"color": Color(0.62, 0.68, 0.82),
	},
	{
		"id": "ball",
		"title": "Шар",
		"scene": preload("res://scens/ball.tscn"),
		"preview_shape": PREVIEW_CIRCLE,
		"color": Color(1.0, 0.62, 0.54),
	},
	{
		"id": "square",
		"title": "Квадрат",
		"scene": preload("res://scens/square.tscn"),
		"preview_shape": PREVIEW_SQUARE,
		"color": Color(0.49, 0.87, 0.71),
	},
	{
		"id": "triangle",
		"title": "Треугольник",
		"scene": preload("res://scens/triangle.tscn"),
		"preview_shape": PREVIEW_TRIANGLE,
		"color": Color(0.75, 0.66, 1.0),
	},
]

## Цвета, которые по очереди получают новые заспавненные предметы.
const PALETTE := [
	Color(0.49, 0.87, 0.71),
	Color(0.75, 0.66, 1.0),
	Color(0.49, 0.75, 0.98),
	Color(1.0, 0.82, 0.55),
	Color(1.0, 0.62, 0.54),
	Color(1.0, 0.58, 0.82),
]
