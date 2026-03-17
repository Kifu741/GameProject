extends TextureButton

func _get_drag_data(_position):
	var preview = TextureRect.new()
	preview.texture = self.texture_normal  # Použije texturu tlačítka jako náhled
	preview.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	preview.size = Vector2(64, 64)

	set_drag_preview(preview)
	return self
