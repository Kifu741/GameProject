extends Node2D



func _on_button_pressed() -> void:
	print(Global.in_summon,"LA")
	print(Global.next_opening_item,"A")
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
