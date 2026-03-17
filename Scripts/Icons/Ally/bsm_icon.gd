extends TextureButton

var menu_ref: Node = null

func _ready():
	var menus = get_tree().get_nodes_in_group("menu")
	if menus.size() > 0:
		menu_ref = menus[0]  # vezme první nalezený uzel ve skupině "menu"

func _process(delta: float) -> void:
	$Label.text = str(Global.get_level("BasicSwordman"))

func _on_pressed() -> void:
	if Global.in_upgrade == true:
		menu_ref.move_icon_to_slot(self)
	if menu_ref != null and Global.in_level_selection:
		menu_ref.move_icon_to_slot(self)
	

	
