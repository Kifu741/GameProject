extends CharacterBody2D


@onready var health_bar: Control = $HP_Bar
@onready var HP0 = EnemySpawnersList.enemy_base_hp[Global.level_number] #pro zatím beru stejne hp jako má enemy
@onready var HP = HP0
signal my_camp_gone()
var dead = false
var weight_class = "immovable"
var debuff_duration_mult = 0.0
var attack_effects: Array[StatusEffect] = [] 
# 2. ÚTOK (NOVÉ) - "Když já trefím někoho"
var on_attack_effects: Array[Callable] = []    #Chain Reaction...
# Seznam funkcí, které mění damage PŘED odečtením životů (např. Stone Skin, Armor Buff)
var damage_taken_modifiers: Array[Callable] = []
# Seznam funkcí, které reagují PO zásahu (např. Thorns, Rage gain)
var on_hit_reactions_modifiers: Array[Callable] = []


func _ready() -> void: #při spuštění
	health_bar.max_hp = HP0
	health_bar.current_hp = HP0
	$HP_Bar/Skill_Bar.visible = false
func take_hit(damage: float, attacker: Node) -> float:
	if Global.game_end == true: return 0.0
	if dead: return 0.0
	HP -= damage
	if HP <= 0:
			dead = true
			Global.game_end = true
			queue_free()
			emit_signal("my_camp_gone")
	else:
		health_bar.set_hp(HP, HP0)
	return damage
