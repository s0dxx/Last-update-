extends Node2D

signal pause_requested
signal bag_requested

var move := Vector2.ZERO
var jump := false
var interact := false
var sprint := false
var crouch := false
var touches := {}
var stick_id := -1
var stick_origin := Vector2.ZERO

func buttons() -> Dictionary:
	var s = get_viewport_rect().size
	return {
		"JUMP": Vector2(s.x - 55, s.y - 60),
		"USE": Vector2(s.x - 125, s.y - 45),
		"RUN": Vector2(s.x - 55, s.y - 130),
		"DOWN": Vector2(s.x - 125, s.y - 115),
		"BAG": Vector2(s.x - 90, 30),
		"II": Vector2(s.x - 35, 30)}

func _input(event):
	if event is InputEventScreenTouch:
		if event.pressed:
			var hit := ""
			var all = buttons()
			for key in all:
				if event.position.distance_to(all[key]) < 29:
					hit = key
			if hit == "" and stick_id == -1 and event.position.x < get_viewport_rect().size.x * 0.45:
				stick_id = event.index
				stick_origin = event.position
			touches[event.index] = hit
			if hit == "JUMP": jump = true
			if hit == "USE": interact = true
			if hit == "II": pause_requested.emit()
			if hit == "BAG": bag_requested.emit()
		else:
			touches.erase(event.index)
			if event.index == stick_id:
				stick_id = -1
				move = Vector2.ZERO
	elif event is InputEventScreenDrag and event.index == stick_id:
		move = ((event.position - stick_origin) / 40.0).limit_length(1.0)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE: jump = true
		if event.keycode == KEY_E: interact = true

func reset():
	touches.clear()
	stick_id = -1
	move = Vector2.ZERO
	jump = false
	interact = false

func _process(_delta):
	sprint = "RUN" in touches.values() or Input.is_key_pressed(KEY_SHIFT)
	crouch = "DOWN" in touches.values() or Input.is_key_pressed(KEY_C)
	queue_redraw()

func direction() -> Vector2:
	var keys = Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	return keys if keys != Vector2.ZERO else move

func _draw():
	var font = ThemeDB.fallback_font
	var all = buttons()
	for key in all:
		var p: Vector2 = all[key]
		var on = key in touches.values()
		draw_arc(p, 23, 0, TAU, 24, Color("39ff88"), 1.0)
		draw_circle(p, 23, Color(0.2, 1, 0.6, 0.5 if on else 0.12))
		draw_string(font, p + Vector2(-27, 5), key, HORIZONTAL_ALIGNMENT_CENTER, 54, 13)
	var base = stick_origin if stick_id != -1 else Vector2(80, get_viewport_rect().size.y - 75)
	draw_circle(base, 45, Color(1, 1, 1, 0.12))
	draw_circle(base + move * 30, 20, Color(0.2, 1, 0.9, 0.45))
