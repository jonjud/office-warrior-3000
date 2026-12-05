extends Node2D

const PLAYER_SCRIPT := preload("res://scripts/player.gd")
const ENEMY_SCRIPT := preload("res://scripts/enemy.gd")

var player: CharacterBody2D
var enemies_defeated := 0
var spawn_timer := 0.0
var elapsed := 0.0
var game_over := false
var hud: Label
var status: Label

func _ready() -> void:
	_setup_arena()
	_setup_player()
	_setup_hud()
	spawn_enemy()
	spawn_enemy()

func _process(delta: float) -> void:
	if game_over:
		return
	elapsed += delta
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_enemy()
		spawn_timer = maxf(0.7, 2.4 - elapsed * 0.025)
	if is_instance_valid(hud):
		hud.text = "HP  %03d     DEPARTMENTS DEFEATED  %03d     TIME  %02d:%02d" % [
			player.health, enemies_defeated, int(elapsed) / 60, int(elapsed) % 60
		]

func _setup_arena() -> void:
	queue_redraw()

func _setup_player() -> void:
	player = CharacterBody2D.new()
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector2(480, 270)
	player.collision_layer = 1
	player.collision_mask = 2
	add_child(player)
	player.health_changed.connect(_on_health_changed)
	player.player_died.connect(_on_player_died)

func _setup_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(22, 16)
	hud.add_theme_font_size_override("font_size", 20)
	hud.add_theme_color_override("font_color", Color("#fff36a"))
	layer.add_child(hud)
	status = Label.new()
	status.position = Vector2(22, 48)
	status.text = "WASD: MOVE     LEFT CLICK: STAPLER     OBJECTIVE: SURVIVE THE WORKPLACE"
	status.add_theme_font_size_override("font_size", 13)
	status.add_theme_color_override("font_color", Color("#ffffff"))
	layer.add_child(status)

func spawn_enemy() -> void:
	if game_over or not is_instance_valid(player):
		return
	var enemy := CharacterBody2D.new()
	enemy.set_script(ENEMY_SCRIPT)
	enemy.target = player
	enemy.position = _random_edge_position()
	add_child(enemy)
	enemy.defeated.connect(_on_enemy_defeated)

func _random_edge_position() -> Vector2:
	var side := randi() % 4
	match side:
		0: return Vector2(randf_range(60, 900), 65)
		1: return Vector2(randf_range(60, 900), 475)
		2: return Vector2(65, randf_range(60, 480))
		_: return Vector2(895, randf_range(60, 480))

func _on_enemy_defeated() -> void:
	enemies_defeated += 1

func _on_health_changed(_value: int) -> void:
	pass

func _on_player_died() -> void:
	game_over = true
	status.text = "YOU HAVE BEEN TERMINATED.  DEPARTMENTS DEFEATED: %d     PRESS R TO RESTART" % enemies_defeated

func _unhandled_input(event: InputEvent) -> void:
	if game_over and event is InputEventKey and event.pressed and event.keycode == KEY_R:
		get_tree().reload_current_scene()

func _draw() -> void:
	# Corporate carpet.
	draw_rect(Rect2(0, 0, 960, 540), Color("#252033"))
	for x in range(0, 960, 48):
		for y in range(0, 540, 48):
			draw_rect(Rect2(x + 2, y + 2, 44, 44), Color("#302940"))
	# Loud office desks around the arena.
	for p in [Vector2(120, 145), Vector2(790, 145), Vector2(120, 390), Vector2(790, 390)]:
		draw_rect(Rect2(p.x - 38, p.y - 20, 76, 40), Color("#a66c45"))
		draw_rect(Rect2(p.x - 31, p.y - 14, 62, 28), Color("#e5b66b"))
		draw_rect(Rect2(p.x - 12, p.y - 9, 24, 18), Color("#41465b"))
	# The sacred office coffee machine.
	draw_rect(Rect2(445, 55, 70, 32), Color("#4bd6bd"))
	draw_rect(Rect2(455, 62, 50, 18), Color("#20202d"))
