extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")

var player: CharacterBody3D
var enemies_defeated := 0
var spawn_timer := 0.0
var elapsed := 0.0
var game_over := false
var hud: Label
var status: Label

func _ready() -> void:
	_build_world()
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
		spawn_timer = maxf(0.8, 2.6 - elapsed * 0.025)
	if is_instance_valid(player):
		hud.text = "HP %03d     DEPARTMENTS DEFEATED %03d     TIME %02d:%02d" % [
			player.health, enemies_defeated, int(elapsed) / 60, int(elapsed) % 60
		]

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#171321")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#b9a8d9")
	environment.ambient_light_energy = 0.65
	world_env.environment = environment
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -25, 0)
	sun.light_energy = 1.4
	add_child(sun)

	_add_box("Carpet", Vector3(0, -0.25, 0), Vector3(28, 0.5, 20), Color("#393047"), true)
	# Loudly colored office walls.
	_add_box("Back wall", Vector3(0, 1.5, -10), Vector3(28, 3, 0.35), Color("#55466a"), true)
	_add_box("Front wall", Vector3(0, 1.5, 10), Vector3(28, 3, 0.35), Color("#55466a"), true)
	_add_box("Left wall", Vector3(-14, 1.5, 0), Vector3(0.35, 3, 20), Color("#55466a"), true)
	_add_box("Right wall", Vector3(14, 1.5, 0), Vector3(0.35, 3, 20), Color("#55466a"), true)

	# Desks are deliberately chunky low-poly obstacles (visuals only for now).
	for p in [Vector3(-8, 0.55, -5), Vector3(8, 0.55, -5), Vector3(-8, 0.55, 5), Vector3(8, 0.55, 5)]:
		_add_box("Office desk", p, Vector3(3.0, 1.1, 1.8), Color("#bd8050"), false)
		_add_box("Monitor", p + Vector3(0, 0.95, -0.25), Vector3(0.9, 0.7, 0.16), Color("#52d6c7"), false)
	_add_box("Coffee machine", Vector3(0, 0.65, -7.8), Vector3(1.4, 1.3, 0.8), Color("#ffcf4a"), false)
	_add_box("HR printer", Vector3(0, 0.55, 7.8), Vector3(2.0, 1.1, 1.2), Color("#ef4778"), false)

func _add_box(label: String, pos: Vector3, size: Vector3, color: Color, solid: bool) -> void:
	var root: Node3D
	if solid:
		var body := StaticBody3D.new()
		body.collision_layer = 4
		body.collision_mask = 0
		root = body
	else:
		root = Node3D.new()
	root.name = label
	root.position = pos
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	mesh_instance.material_override = material
	root.add_child(mesh_instance)
	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		root.add_child(collision)
	add_child(root)

func _setup_player() -> void:
	player = CharacterBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 0.05, 0)
	player.collision_layer = 1
	player.collision_mask = 4
	add_child(player)
	player.health_changed.connect(_on_health_changed)
	player.player_died.connect(_on_player_died)

func _setup_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(24, 18)
	hud.add_theme_font_size_override("font_size", 22)
	hud.add_theme_color_override("font_color", Color("#fff36a"))
	layer.add_child(hud)
	status = Label.new()
	status.position = Vector2(24, 55)
	status.text = "WASD MOVE  |  MOUSE AIM  |  HOLD LEFT CLICK: STAPLER  |  SURVIVE THE WORKPLACE"
	status.add_theme_font_size_override("font_size", 14)
	status.add_theme_color_override("font_color", Color.WHITE)
	layer.add_child(status)

func spawn_enemy() -> void:
	if game_over or not is_instance_valid(player):
		return
	var enemy := CharacterBody3D.new()
	enemy.set_script(ENEMY_SCRIPT)
	enemy.target = player
	enemy.position = _random_edge_position()
	enemy.collision_layer = 2
	enemy.collision_mask = 5
	add_child(enemy)
	enemy.defeated.connect(_on_enemy_defeated)

func _random_edge_position() -> Vector3:
	var side := randi() % 4
	match side:
		0: return Vector3(randf_range(-11, 11), 0.05, -8.5)
		1: return Vector3(randf_range(-11, 11), 0.05, 8.5)
		2: return Vector3(-12.5, 0.05, randf_range(-8, 8))
		_: return Vector3(12.5, 0.05, randf_range(-8, 8))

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
