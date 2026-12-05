extends CharacterBody2D

signal defeated

var target: Node2D
var health := 50
var speed := 105.0
var attack_cooldown := 0.0
var hit_flash := 0.0

func _ready() -> void:
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 13.0
	shape.shape = circle
	add_child(shape)
	collision_layer = 2
	collision_mask = 1
	queue_redraw()

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	hit_flash = maxf(0.0, hit_flash - delta)
	var offset := target.global_position - global_position
	if offset.length() > 25.0:
		velocity = offset.normalized() * speed
	else:
		velocity = Vector2.ZERO
		if attack_cooldown <= 0.0 and target.has_method("take_damage"):
			target.take_damage(10)
			attack_cooldown = 0.8
	move_and_slide()
	queue_redraw()

func take_damage(amount: int) -> void:
	health -= amount
	hit_flash = 0.12
	if health <= 0:
		defeated.emit()
		queue_free()

func _draw() -> void:
	var suit := Color("#ff4f79") if hit_flash <= 0.0 else Color.WHITE
	draw_circle(Vector2(0, 3), 14, Color("#171321"))
	draw_rect(Rect2(-10, -4, 20, 19), suit)
	draw_circle(Vector2(0, -13), 10, Color("#d99c72"))
	draw_rect(Rect2(-10, -23, 20, 6), Color("#27202c"))
	draw_line(Vector2(-5, -13), Vector2(-2, -13), Color.BLACK, 2)
	draw_line(Vector2(3, -13), Vector2(6, -13), Color.BLACK, 2)
