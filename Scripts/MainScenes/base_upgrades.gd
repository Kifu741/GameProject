extends Control

@onready var Label1: Label = $Label

var base_HP: int = 100
var base_HP_LVL: int = 1

func _on_button_3_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/MainScenes/base.tscn")

func _process(delta: float) -> void:
	Label1.text = str(Global.Wood)


func _on_upgrade_button_pressed() -> void:
	base_HP_LVL += 1
	print(base_HP_LVL)
