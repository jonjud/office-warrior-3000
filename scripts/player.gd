extends CharacterBody3D

signal health_changed(value: int)
signal player_died

const SPEED := 6.5
const MAX_HEALTH := 100
const PROJECTILE_SCRIPT = preload("res://scripts/projectile.gd")

var health := MAX_HEALTH
var fire_cooldown := 0.0
var invulnerability := 0.0
var camera: Camera3D

func _ready() -> void:
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 0.9
	add_child(shape)

	var body_mesh := MeshInstance3D.new()
	var body := CapsuleMesh.new()
	body.radius = 0.38
	body.height = 1.8
	body_mesh.mesh = body
	body_mesh.position.y = 0.9
	body_mesh.material_override = _material(Color("#3278c8"))
	add_child(body_mesh)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.3
	head_mesh.height = 0.6
	head.mesh = head_mesh
	head.position = Vector3(0, 2.0, 0)
	head.material_override = _material(Color("#eeb88e"))
	add_child(head)

	var stapler := MeshInstance3D.new()
	var stapler_mesh := BoxMesh.new()
	stapler_mesh.size = Vector3(0.48, 0.18, 0.28)
	stapler.mesh = stapler_mesh
	stapler.position = Vector3(0.42, 1.15, -0.32)
	stapler.material_override = _material(Color("#ffdc45"))
	add_child(stapler)

	camera = Camera3D.new()
	camera.top_level = true
	camera.position = global_position + Vector3(0, 14, 10)
	camera.rotation_degrees = Vector3(-55, 0, 0)
	camera.fov = 55
	add_child(camera)
	camera.make_current()

func _process(_delta: float) -> void:
	if is_instance_valid(camera):
		camera.global_position = global_position + Vector3(0, 14, 10)

func _physics_process(delta: float) -> void:
	var input_dir := Vector2(
		float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
		float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	).normalized()
	velocity = Vector3(input_dir.x, 0, input_dir.y) * SPEED
	move_and_slide()

	fire_cooldown = maxf(0.0, fire_cooldown - delta)
	invulnerability = maxf(0.0, invulnerability - delta)
	_aim_at_mouse()
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and fire_cooldown <= 0.0:
		shoot()
		fire_cooldown = 0.24

func _aim_at_mouse() -> void:
	var origin := camera.project_ray_origin(get_viewport().get_mouse_position())
	var direction := camera.project_ray_normal(get_viewport().get_mouse_position())
	var plane := Plane(Vector3.UP, 0.0)
	var hit = plane.intersects_ray(origin, direction)
	if hit != null:
		var flat_target := Vector3(hit.x, global_position.y, hit.z)
		if global_position.distance_to(flat_target) > 0.1:
			look_at(flat_target, Vector3.UP)

func shoot() -> void:
	var projectile := Area3D.new()
	projectile.set_script(PROJECTILE_SCRIPT)
	var forward := -global_transform.basis.z
	projectile.direction = Vector3(forward.x, 0, forward.z).normalized()
	projectile.global_position = global_position + Vector3(0, 1.1, 0) + projectile.direction * 0.8
	get_tree().current_scene.add_child(projectile)

func take_damage(amount: int) -> void:
	if invulnerability > 0.0:
		return
	health = maxi(0, health - amount)
	invulnerability = 0.7
	health_changed.emit(health)
	if health <= 0:
		player_died.emit()

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.85
	return mat
