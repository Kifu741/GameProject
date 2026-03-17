extends Node2D

@onready var item_place = $HBoxContainer

func _on_button_pressed() -> void:
	queue_free()
	if Global.in_level_banner == false:
		get_tree().change_scene_to_file("res://Scenes/MainScenes/item_shop.tscn")
	else:
		if Global.level_number <= 10:
			get_tree().change_scene_to_file("res://Scenes/MainScenes/skeleton_level_selection.tscn")
		elif Global.level_number <= 20:
			get_tree().change_scene_to_file("res://Scenes/MainScenes/orc_levels_selection.tscn")
		
