extends Area2D

@export var speed := 500.0
@export var direction := Vector2.ZERO
@export var damage := 10

func _ready():
	rotation = direction.angle()
	$CollisionShape2D.disabled = false

func _physics_process(delta):
	position += direction.normalized() * speed * delta

func _on_body_entered(body):
	if body.has_method("take_damage"):
		body.take_damage(damage)
		body.flash_red()
	queue_free()
