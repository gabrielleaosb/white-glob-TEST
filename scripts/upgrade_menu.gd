extends Control

signal upgrade_chosen(upgrade_name: String)

var upgrades = ["attack", "speed", "pickup", "attack_speed", "health"]

@onready var buttons = [
	$Panel/HBoxContainer/Button,
	$Panel/HBoxContainer/Button2,
	$Panel/HBoxContainer/Button3
]

func _ready():
	hide()
	for btn in buttons:
		btn.pressed.connect(func(): _on_button_pressed(btn))

func show_random_upgrades():
	show()
	var chosen = []
	while chosen.size() < 3:
		var u = upgrades[randi() % upgrades.size()]
		if u not in chosen:
			chosen.append(u)

	for i in range(3):
		buttons[i].text = upgrade_display_name(chosen[i])
		buttons[i].set_meta("upgrade_name", chosen[i])

func upgrade_display_name(upgrade_name):
	match upgrade_name:
		"attack":
			return "Aumentar Dano"
		"speed":
			return "Aumentar Velocidade"
		"pickup":
			return "Aumentar Alcance XP"
		"attack_speed":
			return "Aumentar Velocidade Ataque"
		"health":
			return "Aumentar Vida Máxima"
		_:
			return upgrade_name

func _on_button_pressed(button):
	var upgrade = button.get_meta("upgrade_name")
	emit_signal("upgrade_chosen", upgrade)
	hide()
	get_tree().paused = false
