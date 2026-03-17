extends CheckButton

var stav = false

func _on_button_up() -> void:
	if stav == false :
		stav = true
		print(stav)
		
	else:
		stav = false
		print(stav)
