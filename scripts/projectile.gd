extends Area2D

var direction := Vector2.RIGHT
var speed := 650.0
var damage := 25

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	queue_redraw()

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	rotation = direction.angle()
	if not get_viewport_rect().grow(100).has_point(global_position):
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
	queue_free()

func _on_area_entered(area: Area2D) -> void:
	if area.has_method("take_damage"):
		area.take_damage(damage)
	queue_free()

func _draw() -> void:
	draw_rect(Rect2(-6, -3, 12, 6), Color("#ffdf55"))
	draw_rect(Rect2(-3, -1, 7, 2), Color("#f8f3e8"))
