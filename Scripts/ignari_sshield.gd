extends TextureButton

@onready var popup = $NinePatchRect
@onready var timer = Timer.new()
@onready var tween = get_tree().create_tween()

func _ready():
	popup.visible = false
	popup.modulate.a = 0.0  # začíná neviditelně
	timer.wait_time = 0.7   # prodleva 0,7 sekunda
	timer.one_shot = true
	add_child(timer)
	#timer.timeout.connect(_on_show_popup)

func _on_mouse_entered() -> void:
	timer.start()  # začne odpočet pro zobrazení

func _on_mouse_exited() -> void:
	timer.stop()   # pokud myš odjede dřív, zrušíme odpočet
	_hide_popup()

func _on_show_popup() -> void:
	popup.visible = true
	tween.kill()  # zruší případnou předchozí animaci
	tween = get_tree().create_tween()
	tween.tween_property(popup, "modulate:a", 1.0, 0.3)  # fade-in za 0.3 s

func _hide_popup() -> void:
	tween.kill()
	tween = get_tree().create_tween()
	tween.tween_property(popup, "modulate:a", 0.0, 0.2)  # fade-out za 0.2 s
	tween.finished.connect(func():
		popup.visible = false)
