extends CharacterBody2D

@export var speed := 150.0
@export var max_health := 50
@export var damage := 6
@export var attack_cooldown := 1.0
@export var xp_drop := 10

var health := max_health
var player = null
var touching_player = false
var time_since_last_attack := 0.0

var xp_orb_scene = preload("res://scenes/XPOrb.tscn") 

func _ready():
	player = get_tree().get_root().get_node("Main/Player")
	$AttackArea.connect("body_entered", _on_AttackArea_body_entered)
	$AttackArea.connect("body_exited", _on_AttackArea_body_exited)

func _physics_process(delta):
	if player and is_instance_valid(player):
		var direction = (player.global_position - global_position).normalized()
		velocity = direction * speed

		var collision = move_and_collide(velocity * delta)
		if collision:
			velocity = Vector2.ZERO

		if touching_player:
			time_since_last_attack += delta
			if time_since_last_attack >= attack_cooldown:
				player.take_damage(damage)
				time_since_last_attack = 0.0

func take_damage(amount: int):
	health -= amount
	flash_red()
	if health <= 0:
		die()

func flash_red():
	if has_node("Sprite2D"):
		$Sprite2D.modulate = Color(1, 0, 0)
		await get_tree().create_timer(0.1).timeout
		$Sprite2D.modulate = Color(1, 1, 1)

func die():
	if xp_orb_scene and is_instance_valid(player):
		var orb = xp_orb_scene.instantiate()
		orb.global_position = global_position
		get_tree().current_scene.add_child(orb)
		orb.attract_to_player(player)
	if has_node("CollisionShape2D"):
		$CollisionShape2D.set_deferred("disabled", true)
	call_deferred("queue_free")

func _on_AttackArea_body_entered(body):
	if body.name == "Player":
		touching_player = true
		time_since_last_attack = attack_cooldown 

func _on_AttackArea_body_exited(body):
	if body.name == "Player":
		touching_player = false
