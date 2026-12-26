extends Node

const Level = preload("res://scripts/level.gd")
const Controls = preload("res://scripts/controls.gd")

var backdrop: CanvasLayer
var ui: CanvasLayer
var game: Node
var level
var controls
var screen := "menu"

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	backdrop = CanvasLayer.new()
	backdrop.layer = 5
	backdrop.add_child(load("res://scripts/menu_bg.gd").new())
	add_child(backdrop)
	ui = CanvasLayer.new()
	ui.layer = 10
	add_child(ui)
	show_menu()
	if "--smoke" in OS.get_cmdline_user_args():
		start_game()

func panel(title: String, text: String, buttons: Array):
	clear_ui()
	var bg = ColorRect.new()
	bg.color = Color(0.02, 0.04, 0.08, 0.35 if not game else 0.9)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(bg)
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(center)
	var box = VBoxContainer.new()
	box.custom_minimum_size.x = 320
	center.add_child(box)
	for entry in [[title, 30, Color("39ff88")], [text, 14, Color("bfeeff")]]:
		var label = Label.new()
		label.text = entry[0]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", entry[1])
		label.add_theme_color_override("font_color", entry[2])
		box.add_child(label)
	for b in buttons:
		var button = Button.new()
		button.text = b[0]
		button.custom_minimum_size.y = 38
		for state in ["normal", "hover", "pressed"]:
			var style = StyleBoxFlat.new()
			style.bg_color = Color("1f6b4a") if state == "pressed" else Color(0.03, 0.08, 0.12, 0.85)
			style.border_color = Color("39ff88")
			style.set_border_width_all(1)
			button.add_theme_stylebox_override(state, style)
		button.pressed.connect(b[1])
		box.add_child(button)

func clear_ui():
	for c in ui.get_children():
		c.queue_free()

func show_menu():
	screen = "menu"
	get_tree().paused = false
	if game:
		game.queue_free()
		game = null
	backdrop.visible = true
	var done = FileAccess.file_exists("user://save.cfg")
	panel("LAST SIGNAL", "WHEN THE WORLD GOES SILENT, SURVIVE THE SIGNAL." + ("\nDead City 1: COMPLETED" if done else ""), [
		["PLAY OFFLINE - DEAD CITY", start_game],
		["ONLINE CO-OP", show_online],
		["QUIT", get_tree().quit]])

func show_online():
	screen = "online"
	panel("ONLINE CO-OP", "Not available in this build.\nNo multiplayer server is configured.\nThe offline mission is fully playable.", [["BACK", show_menu]])

func start_game():
	clear_ui()
	screen = "play"
	backdrop.visible = false
	get_tree().paused = false
	if game:
		game.queue_free()
	game = Node.new()
	game.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(game)
	var layer = CanvasLayer.new()
	controls = Controls.new()
	layer.add_child(controls)
	level = Level.new()
	level.controls = controls
	level.completed.connect(show_results)
	game.add_child(level)
	game.add_child(layer)
	controls.pause_requested.connect(pause)
	controls.bag_requested.connect(show_inventory)

func pause():
	screen = "pause"
	get_tree().paused = true
	controls.reset()
	panel("PAUSED", "", [["RESUME", resume], ["RESTART", start_game], ["MAIN MENU", show_menu]])

func show_inventory():
	pause()
	panel("INVENTORY", "Scrap: %d / 5  (radio parts)\nEnergy: %d / 3  (powers the radio)" % [level.scrap, level.energy], [["CLOSE", resume]])

func resume():
	clear_ui()
	screen = "play"
	get_tree().paused = false

func show_results():
	screen = "results"
	get_tree().paused = true
	var save = ConfigFile.new()
	save.set_value("progress", "mission_1", true)
	save.save("user://save.cfg")
	panel("SIGNAL RECEIVED", "\"WE ARE STILL HERE...\"\nMission complete.", [["REPLAY", start_game], ["MAIN MENU", show_menu]])

func _notification(what):
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if screen == "play":
			pause()
		elif screen == "pause":
			resume()
		elif screen == "menu":
			get_tree().quit()
		else:
			show_menu()
