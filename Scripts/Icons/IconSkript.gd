extends TextureButton

func _ready():
	draw.connect(_on_draw)

func _on_draw():
	if disabled:
		# Ztmaví tlačítko (vynásobí barvy tmavě šedou)
		modulate = Color(0.4, 0.4, 0.4, 1.0) 
	else:
		# Vrátí tlačítku původní barvy
		modulate = Color(1.0, 1.0, 1.0, 1.0)
