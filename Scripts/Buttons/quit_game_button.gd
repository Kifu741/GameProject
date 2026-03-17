extends Button



func _on_button_up() -> void:
	print("Hra byla pred azvrenim ulozena - Quit Button")
	GameSaveGl.save_game()
	get_tree().quit()
