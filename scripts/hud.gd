extends CanvasLayer

@onready var life_bar = $LifeBar
@onready var life_label = $LifeBar/LifeLabel
@onready var xp_bar = $XPBar
@onready var level_label = $XPBar/LevelLabel

func update_life(value: int, max_value: int):
	life_bar.max_value = max_value
	life_bar.value = value
	life_label.text = str(value) + " / " + str(max_value)

func update_xp(value: int, max_value: int):
	xp_bar.max_value = max_value
	xp_bar.value = value
	
func update_level(level: int) -> void:
	level_label.text = "Lv " + str(level)
