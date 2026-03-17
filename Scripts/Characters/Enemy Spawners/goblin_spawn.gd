extends CharacterBody2D

@onready var health_bar: Control = $HP_Bar
@onready var HP0 = EnemySpawnersList.enemy_base_hp[Global.level_number]
@onready var HP = HP0
signal base_padla()
var dead = false
var CD = 10
const level_number = 1

func _ready() -> void: #při spuštění
	health_bar.max_hp = HP0
	health_bar.current_hp = HP0
	
	Global.connect("damage_to_enemy", Callable(self, "_on_damage_dealt"))
	
func _on_damage_dealt(damage: int, target_name: Array, attacker: CharacterBody2D) -> void:
	if self in target_name and Global.game_end == false:
		HP -= damage
		if HP <= 0:
			HP = 0
			Global.game_end = true
			queue_free()
			print("base padla")
			emit_signal("base_destroyed", level_number)
			on_base_destroyed()
		else:
			health_bar.set_hp(HP,HP0)
func on_base_destroyed():
	print("ENEMY BÁZE PADLA 💀 ! Level:", level_number)
	emit_signal("base_padla")
