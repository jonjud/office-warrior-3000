extends CharacterBody2D

signal health_changed(value: int)
signal player_died

const SPEED := 260.0
const MAX_HEALTH := 100
const PROJECTILE_SCENE := preload("res://scenes/projectile.tscn")

var health := MAX_HEALTH
var fire_cooldown := 0.0
var invulnerability := 0.0

func _ready() -> void:
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 13.0
	shape.shape = circle
	add_child(shape)
	queue_redraw()

func _physics_process(delta: float) -> void:
	var direction := Vector2(
		float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
		float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
	).normalized()
	velocity = direction * SPEED
	move_and_slide()

	fire_cooldown = maxf(0.0, fire_cooldown - delta)
	invulnerability = maxf(0.0, invulnerability - delta)

	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and fire_cooldown <= 0.0:
		shoot()
		fire_cooldown = 0.22

	queue_redraw()

func shoot() -> void:
	var projectile := PROJECTILE_SCENE.instantiate()
	projectile.global_position = global_position + (get_global_mouse_position() - global_position).normalized() * 20.0
	projectile.direction = (get_global_mouse_position() - global_position).normalized()
	get_tree().current_scene.add_child(projectile)

func take_damage(amount: int) -> void:
	if invulnerability > 0.0:
		return
	health = maxi(0, health - amount)
	invulnerability = 0.65
	health_changed.emit(health)
	if health <= 0:
		player_died.emit()

func _draw() -> void:
	# Extremely expensive employee character art.
	var blink := invulnerability > 0.0 and int(Time.get_ticks_msec() / 90) % 2 == 0
	if blink:
		return
	draw_circle(Vector2(0, 3), 14, Color("#171321"))
	draw_rect(Rect2(-10, -4, 20, 19), Color("#2d65a8"))
	draw_circle(Vector2(0, -13), 10, Color("#f2bd91"))
	draw_rect(Rect2(-10, -24, 20, 7), Color("#392b25"))
	draw_line(Vector2(7, -2), Vector2(19, -8), Color("#f2bd91"), 5)
	draw_rect(Rect2(14, -13, 13, 8), Color("#ffdf55"))
	draw_line(Vector2(-6, 14), Vector2(-8, 22), Color("#24212b"), 5)
	draw_line(Vector2(6, 14), Vector2(8, 22), Color("#24212b"), 5)
