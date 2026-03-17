extends Node2D
func _ready() -> void:
	Global.in_LVL = false
	if Global.is_level_completed("2"):
		$HallOfUnits.disabled = false
	if Global.is_level_completed("4"):
		$Armory.disabled = false
	if Global.is_level_completed("3"):
		$Summon.disabled = false
	if Global.is_level_completed("9") or Global.is_level_completed("12"):
		$EvolveRoom.disabled = false
