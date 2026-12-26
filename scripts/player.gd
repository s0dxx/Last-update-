extends CharacterBody2D

var controls
var ladder := Rect2()
var stamina := 100.0
var crouched := false
var climbing := false
var facing := 1.0
var landed := 0.0
var shape := CollisionShape2D.new()
var sprite := AnimatedSprite2D.new()
var acting := 0.0

func _ready():
	shape.shape = RectangleShape2D.new()
	set_crouch(false)
	add_child(shape)
	var frames = SpriteFrames.new()
	var sheet = load("res://assets/hero.png")
	var names = ["idle", "walk", "run", "jump", "fall", "land", "crouch", "interact", "climb", "radio"]
	var counts = [6, 8, 8, 4, 2, 3, 3, 4, 6, 6]
	for row in names.size():
		frames.add_animation(names[row])
		frames.set_animation_speed(names[row], 14 if names[row] in ["run", "land"] else 9)
		frames.set_animation_loop(names[row], not names[row] in ["jump", "land", "crouch"])
		for i in counts[row]:
			var t = AtlasTexture.new()
			t.atlas = sheet
			t.region = Rect2(i * 32, row * 48, 32, 48)
			frames.add_frame(names[row], t)
	sprite.sprite_frames = frames
	sprite.position.y = -22
	add_child(sprite)

func set_crouch(value: bool):
	crouched = value
	shape.shape.size = Vector2(14, 24 if value else 38)
	shape.position = Vector2(0, -12 if value else -19)

func _physics_process(delta):
	var dir = controls.direction()
	if controls.crouch and not crouched:
		set_crouch(true)
	elif not controls.crouch and crouched and not test_move(global_transform, Vector2(0, -15)):
		set_crouch(false)
	var running = controls.sprint and not crouched and dir.x != 0 and stamina > 0
	stamina = clamp(stamina + (-30.0 if running else 18.0) * delta, 0.0, 100.0)
	var speed = 55.0 if crouched else (160.0 if running else 95.0)
	velocity.x = dir.x * speed if abs(dir.x) > 0.2 else 0.0
	if velocity.x != 0:
		facing = sign(velocity.x)
	if ladder.has_point(position) and abs(dir.y) > 0.5:
		climbing = true
	if not ladder.has_point(position) or controls.jump:
		climbing = false
	var was_air = not is_on_floor()
	if climbing:
		velocity = Vector2.ZERO
		position += Vector2(dir.x * 50, sign(dir.y) * 70 if abs(dir.y) > 0.4 else 0.0) * delta
		position.y = min(position.y, 300.0)
		controls.jump = false
	else:
		velocity.y += 900 * delta
		if controls.jump and is_on_floor() and not crouched:
			velocity.y = -330
		controls.jump = false
		move_and_slide()
		if was_air and is_on_floor():
			landed = 0.15
	landed = max(landed - delta, 0.0)
	acting = max(acting - delta, 0.0)
	var next = "idle"
	if climbing:
		next = "climb"
	elif not is_on_floor():
		next = "jump" if velocity.y < 0 else "fall"
	elif crouched:
		next = "crouch"
	elif velocity.x != 0:
		next = "run" if running else "walk"
	elif acting > 0:
		next = "radio" if position.x > 2200 else "interact"
	elif landed > 0:
		next = "land"
	sprite.flip_h = facing < 0
	if climbing and dir.y == 0:
		sprite.pause()
	elif sprite.animation != next or not sprite.is_playing() and not next in ["jump", "land", "crouch"]:
		sprite.play(next)
