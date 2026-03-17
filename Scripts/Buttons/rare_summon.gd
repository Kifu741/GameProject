extends Button

func _process(delta: float) -> void:
	if Global.RareSummonCrystal == 0:
		$".".disabled = true
	else:
		$".".disabled = false
