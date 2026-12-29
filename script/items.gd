class_name Items

const LIST := [
	{
		"id": "none",
		"title": "ничего",
		"description": "Ничего не выбрано — клик по полю не создаёт предмет.",
		"scene": null,
		"empty": true,
		"color": Color(0.62, 0.68, 0.82),
	},
	{
		"id": "ball",
		"title": "Шар",
		"description": "Круглая фигура: тащи мышью, отпусти — полетит и будет отскакивать от стен.",
		"scene": preload("res://scens/ball.tscn"),
		"texture": preload("res://assets/pixel_ball.png"),
		"color": Color(1.0, 0.62, 0.54),
	},
	{
		"id": "square",
		"title": "Квадрат",
		"description": "Ровный блок: устойчиво лежит на полу, из него удобно строить.",
		"scene": preload("res://scens/square.tscn"),
		"texture": preload("res://assets/pixel_cube.png"),
		"color": Color(0.490196, 0.870588, 0.709804),
	},
	{
		"id": "triangle",
		"title": "Треугольник",
		"description": "Острая фигура: любит кувыркаться и вставать на угол.",
		"scene": preload("res://scens/triangle.tscn"),
		"texture": preload("res://assets/triangle.png"),
		"color": Color(0.74902, 0.658824, 1.0),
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
