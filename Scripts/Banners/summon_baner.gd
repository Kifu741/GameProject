extends Node2D



func _on_button_pressed() -> void:
	queue_free()
	if Global.in_summon == true and Global.next_opening_item == false:
		#Global.in_summon = false
		get_tree().change_scene_to_file("res://Scenes/MainScenes/Summon.tscn")
	elif Global.next_opening_item == true:
		Global.turn_to_item = true
	else:
		get_tree().change_scene_to_file("res://Scenes/MainScenes/MainScene.tscn")
func _ready() -> void:
	$Button2.visible = Global.new_unit
	$Button3.text = Summon.last_summoned_name

func _on_button_3_pressed() -> void:
	if Global.next_opening_item == true:
		return
	else:
		queue_free()
		get_tree().change_scene_to_file("res://Scenes/MainScenes/hall_of_units.tscn")
		Global.in_level_selection = false
