extends Button

func _process(delta: float) -> void:
	if Global.EpicSummonCrystal == 0:
		$".".disabled = true
	else:
		$".".disabled = false
