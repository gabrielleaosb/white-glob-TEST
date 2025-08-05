extends CharacterBody2D

@export var base_speed := 200.0
@export var base_max_health := 100
@export var base_attack_damage := 10
@export var base_pickup_radius := 100.0
@export var base_attack_speed := 1.0  

# Valores atuais dos atributos (que sobem com upgrades)
var speed := base_speed
var max_health := base_max_health
var health := base_max_health
var attack_damage := base_attack_damage
var pickup_radius := base_pickup_radius
var attack_speed := base_attack_speed

@export var max_xp := 20
@export var xp := 0
@export var level := 1

@export var projectile_scene: PackedScene

@onready var sprite = $Sprite2D

var last_input_vector = Vector2.RIGHT
var time_since_last_shot = 0.0

func _physics_process(delta):
	var input_vector = Vector2.ZERO
	input_vector.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	input_vector.y = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	input_vector = input_vector.normalized()
	if input_vector != Vector2.ZERO:
		last_input_vector = input_vector

	velocity = input_vector * speed
	move_and_slide()

	time_since_last_shot += delta
	if Input.is_action_pressed("shoot") and time_since_last_shot >= attack_speed:
		shoot_projectile()
		time_since_last_shot = 0.0

func shoot_projectile():
	print("Disparando projétil!")
	var projectile = projectile_scene.instantiate()
	projectile.global_position = global_position
	var mouse_position = get_global_mouse_position()
	var direction = (mouse_position - global_position).normalized()
	projectile.direction = direction
	get_tree().current_scene.add_child(projectile)

func gain_xp(amount):
	xp += amount
	if xp >= max_xp:
		level_up()

func level_up():
	xp -= max_xp
	level += 1
	max_xp += 20 
	print("Level Up! Novo nível:", level)
	get_tree().paused = true
	get_parent().upgrade_menu.show_random_upgrades()

func take_damage(amount: int):
	health -= amount
	show_damage(amount)
	flash_red()
	if health <= 0:
		die()

func die():
	queue_free()

func flash_red():
	sprite.modulate = Color(1, 0, 0)
	await get_tree().create_timer(0.1).timeout
	sprite.modulate = Color(1, 1, 1)

func apply_upgrade(upgrade: String):
	match upgrade:
		"attack":
			attack_damage += 2
			print("Upgrade: +2 de dano")
		"speed":
			speed += 20
			print("Upgrade: +20 de velocidade")
		"pickup":
			pickup_radius += 30
			print("Upgrade: +30 de alcance para XP")
		"attack_speed":
			attack_speed = max(attack_speed * 0.9, 0.2)
			print("Upgrade: +10% de velocidade de ataque")
		"health":
			max_health += 20
			health += 20 
			print("Upgrade: +20 de vida máxima")

func show_damage(amount: int):
	var label = $DamageLabel
	label.text = "-" + str(amount)
	label.visible = true
	label.modulate = Color(1, 0, 0)
	label.position = Vector2(0, -40)  # ajusta acima do player
	# anima o label subindo e sumindo
	label.modulate.a = 1.0
	label.show()

	# animação simples com tween
	var tween = create_tween()
	tween.tween_property(label, "position:y", label.position.y - 30, 1.0)
	tween.tween_property(label, "modulate:a", 0.0, 1.0)
	tween.connect("finished", Callable(label, "hide"))
