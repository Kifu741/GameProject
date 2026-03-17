extends Button

func _process(delta: float) -> void:
	if Global.BasicSummonCrystal == 0:
		$".".disabled = true
	else:
		$".".disabled = false
