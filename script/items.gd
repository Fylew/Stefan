class_name Items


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


const PALETTE := [
	Color(0.49, 0.87, 0.71),
	Color(0.75, 0.66, 1.0),
	Color(0.49, 0.75, 0.98),
	Color(1.0, 0.82, 0.55),
	Color(1.0, 0.62, 0.54),
	Color(1.0, 0.58, 0.82),
]
