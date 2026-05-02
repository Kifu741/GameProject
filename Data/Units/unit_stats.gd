class_name UnitStats

extends Resource

enum Team {ENEMY, ALLY}


const Team_Colors := {
	Team.ENEMY: Color("red"),
	Team.ALLY: Color("green")
}

@export var name : String

@export_category("Data")
@export var team : Team
@export var HP := 69
@export var Dmg := 69
@export var CD := 2
@export var speed := 20
@export var LVL := 1
@export var BuffChance := 0.1
@export var evolved := false
@export var max_targets := 1
@export_range(0.0, 1.0) var crit_chance: float = 0.00
@export var crit_multiplier: float = 1.5
@export_range(0.0, 1.0) var dodge_chance: float = 0.00
@export var range : float = 1.0
@export var life_steal: float = 0.0 #v combat manageru /100
@export var on_evolve_dmg_mult: float = 1.0
@export var special_dmg_mult: float = 1.0
@export var knockback_power: float = 0.0
@export_enum("light", "medium", "heavy", "immovable") var weight_class: String = "medium"
@export var debuff_duration_mult: float = 0.0
@export var buff_duration_mult: float = 0.0
@export var skill_bar_start_count: int = 0
@export var skill_bar_max: int = 5
@export var spell_shield_count: int = 0

func _to_string() -> String:
	return name
