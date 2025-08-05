extends Node2D

@onready var player = $Player
@onready var hud = $HUD
@onready var enemy_container = $EnemyContainer
@onready var enemy_spawn_timer = $EnemySpawnTimer
@onready var game_timer = $GameTimer
@onready var timer_label = $HUD/TimerLabel
@onready var upgrade_menu = $UpgradeMenu

var time_passed := 0.0
var is_paused := false
var enemy_scenes = [
	preload("res://scenes/Enemy.tscn"),
	preload("res://scenes/Enemy2.tscn")
]

func _ready():
	game_timer.start()
	enemy_spawn_timer.start()
	
	upgrade_menu.hide()
	
	upgrade_menu.connect("upgrade_chosen", self._on_upgrade_chosen)
	
	enemy_spawn_timer.timeout.connect(_on_enemy_spawn_timer_timeout)
	game_timer.timeout.connect(_on_game_timer_timeout)
	$PauseMenu.visible = false

	
func update_timer_label():
	var minutes = int(time_passed) / 60
	var seconds = int(time_passed) % 60
	timer_label.text = str(minutes) + ":" + str(seconds).pad_zeros(2)

func _process(delta):
	hud.update_life(player.health, player.max_health)
	hud.update_xp(player.xp, player.max_xp)
	hud.update_level(player.level)
	if player.xp >= player.max_xp:
		get_tree().paused = true
		upgrade_menu.show_random_upgrades()

func _on_enemy_spawn_timer_timeout() -> void:
	var enemy_scene = enemy_scenes[randi() % enemy_scenes.size()]
	var enemy_instance = enemy_scene.instantiate()

	var distance = 300 + randf() * 200
	var angle = randf() * TAU
	var offset = Vector2(cos(angle), sin(angle)) * distance
	enemy_instance.global_position = player.global_position + offset

	enemy_container.add_child(enemy_instance)
	print("Inimigo spawnnado!")

func _on_game_timer_timeout() -> void:
	time_passed += game_timer.wait_time
	update_timer_label()

func toggle_pause():
	is_paused = !is_paused
	get_tree().paused = is_paused
	$PauseMenu.visible = is_paused

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"): 
		toggle_pause()
		
func _on_upgrade_chosen(upgrade_name: String):
	print("Upgrade escolhido: ", upgrade_name)
	player.apply_upgrade(upgrade_name)
	get_tree().paused = false
	upgrade_menu.hide()
