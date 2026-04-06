extends Marker2D

func start(text_value: String, color: Color, size_scale: float = 1.0):
	$RichTextLabel.text = text_value
	$RichTextLabel.modulate = color
	$RichTextLabel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	# Startovní pozice (stále nízko, jak jsi chtěl)
	position.y += 40
	position.x += 10
	
	# --- ZMĚNA: VELMI KRÁTKÁ DRÁHA ---
	# Změněno na -30. Text se jen trochu nadzvedne.
	# (Čím menší číslo, tím kratší let).
	var distance_up = -30 
	
	# Náhodný rozptyl do stran
	var random_x = randf_range(-8,8)
	var target_pos = position + Vector2(random_x, distance_up)

	# --- ANIMACE ---
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Rychlost/Trvání (necháme 1.8, to bylo akorát)
	var move_duration = 1.8 
	
	tween.tween_property(self, "position", target_pos, move_duration).set_ease(Tween.EASE_OUT)
	
	# VELIKOST
	var final_scale = Vector2(size_scale, size_scale) * 0.35
	scale = Vector2.ZERO 
	
	tween.tween_property(self, "scale", final_scale, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	# ZMIZENÍ
	tween.tween_property(self, "modulate:a", 0.0, 0.5).set_delay(move_duration - 0.8)
	
	await tween.finished
	queue_free()
