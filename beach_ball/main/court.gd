extends Node2D

const INK := Color("#163649")
const CREAM := Color("#fff2cf")


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 106), INK)
	draw_rect(Rect2(0, 614, 1280, 106), Color("#e6b778"))
	draw_rect(Rect2(0, 654, 1280, 66), Color("#d6a467"))
	draw_rect(Rect2(48, 106, 592, 508), Color(1.0, 0.55, 0.20, 0.08))
	draw_rect(Rect2(640, 106, 592, 508), Color(0.06, 0.78, 0.86, 0.08))
	draw_rect(Rect2(0, 106, 48, 508), Color(0.08, 0.21, 0.29, 0.34))
	draw_rect(Rect2(1232, 106, 48, 508), Color(0.08, 0.21, 0.29, 0.34))
	draw_line(Vector2(48, 106), Vector2(48, 614), CREAM, 3.0, true)
	draw_line(Vector2(1232, 106), Vector2(1232, 614), CREAM, 3.0, true)
	draw_line(Vector2(48, 106), Vector2(1232, 106), CREAM, 3.0, true)
	draw_line(Vector2(48, 614), Vector2(1232, 614), INK, 5.0, true)
	draw_line(Vector2(50, 619), Vector2(638, 619), Color("#cb6332"), 5.0, true)
	draw_line(Vector2(642, 619), Vector2(1230, 619), Color("#188286"), 5.0, true)

	draw_rect(Rect2(629, 438, 22, 176), Color("#264859"))
	draw_rect(Rect2(634, 447, 12, 167), Color("#102b3c"))
	for y in range(451, 614, 12):
		draw_line(Vector2(631, y), Vector2(649, y), Color("#78929a"), 1.0)
	draw_line(Vector2(640, 448), Vector2(640, 613), Color("#78929a"), 1.0)
	draw_rect(Rect2(629, 438, 22, 9), CREAM)
