extends Control

func _on_button_3_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/MainScenes/MainScene.tscn")


func _on_button_4_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/MainScenes/base_upgrades.tscn")
