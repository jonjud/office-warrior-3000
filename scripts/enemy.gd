extends CharacterBody3D

signal defeated

var target: Node3D
var health := 50
var speed := 3.2
var attack_cooldown := 0.0

func _ready() -> void:
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 0.9
	add_child(shape)

	var suit := MeshInstance3D.new()
	var capsule_mesh := CapsuleMesh.new()
	capsule_mesh.radius = 0.4
	capsule_mesh.height = 1.8
	suit.mesh = capsule_mesh
	suit.position.y = 0.9
	suit.material_override = _material(Color("#ed4778"))
	add_child(suit)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.3
	head_mesh.height = 0.6
	head.mesh = head_mesh
	head.position.y = 2.0
	head.material_override = _material(Color("#d99b74"))
	add_child(head)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	var offset := target.global_position - global_position
	offset.y = 0
	if offset.length() > 1.05:
		velocity = offset.normalized() * speed
		look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)
	else:
		velocity = Vector3.ZERO
		if attack_cooldown <= 0.0 and target.has_method("take_damage"):
			target.take_damage(10)
			attack_cooldown = 0.85
	move_and_slide()

func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		defeated.emit()
		queue_free()

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	return mat
