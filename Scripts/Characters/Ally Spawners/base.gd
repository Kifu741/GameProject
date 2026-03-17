extends CharacterBody2D


@onready var health_bar: Control = $HP_Bar
@onready var HP0 = EnemySpawnersList.enemy_base_hp[Global.level_number] #pro zatím beru stejne hp jako má enemy
@onready var HP = HP0
signal my_camp_gone()

func _ready() -> void: #při spuštění
	health_bar.max_hp = HP0
	health_bar.current_hp = HP0
	
	Global.connect("damage_to_ally", Callable(self, "_on_damage_dealt"))
	
func _on_damage_dealt(damage: int, target_name: Array, attacker: CharacterBody2D) -> void:
	if self in target_name and Global.game_end == false:
		HP -= damage
		if HP <= 0:
			HP = 0
			Global.game_end = true
			queue_free()
			print("my camp padl")
			emit_signal("my_camp_gone")
			
		else:
			health_bar.set_hp(HP,HP0)
