extends Area2D

@export var speed := 250.0
@export var xp_amount := 20
@export var attraction_distance := 120.0

var player = null
var attracted := false

func _ready():
	connect("body_entered", Callable(self, "_on_body_entered"))

func _physics_process(delta):
	if player and is_instance_valid(player):
		var distance = global_position.distance_to(player.global_position)

		if distance <= attraction_distance:
			attracted = true

		if attracted:
			var direction = (player.global_position - global_position).normalized()
			global_position += direction * speed * delta

func _on_body_entered(body):
	if body.name == "Player":
		if body.has_method("gain_xp"):
			body.gain_xp(xp_amount)
		queue_free()

func attract_to_player(p):
	player = p
