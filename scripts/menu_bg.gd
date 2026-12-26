extends Node2D

var clock := 0.0
var art := {}

func _ready():
	for n in ["sky", "far", "mid", "tower"]:
		art[n] = load("res://assets/%s.png" % n)

func _process(delta):
	clock += delta
	queue_redraw()

func _draw():
	var w = get_viewport_rect().size.x
	for n in ["sky", "far"]:
		for x in range(0, int(w), 640):
			draw_texture(art[n], Vector2(x, 0))
	draw_texture(art.tower, Vector2(w - 130, 60))
	draw_circle(Vector2(w - 90, 77), 9 + 6 * sin(clock * 3), Color(0.2, 1, 0.5, 0.3))
	for x in range(0, int(w), 640):
		draw_texture(art.mid, Vector2(x, 60))
	for i in range(5):
		draw_rect(Rect2(fposmod(i * 190 + clock * 9, w + 300) - 300, 270 + i * 12, 300, 14), Color(0.5, 0.65, 0.75, 0.06))
	for i in range(100):
		var p = Vector2(fposmod(i * 83 - clock * 60, w), fposmod(i * 47 + clock * 320, 360.0))
		draw_line(p, p + Vector2(-2, 8), Color(0.6, 0.8, 1, 0.3))
