extends Control

@onready var grid_container = $GridContainer
@onready var label = $Label

func _process(delta: float) -> void:
	label.text = str(Global.ItemToken)
func _on_button_3_pressed() -> void:
	Global.ItemToken += 1

func _on_button_pressed() -> void:
	if Global.ItemToken >= 1:
		Global.ItemToken -= 1
		var pick_item = ItemManager.get_random_weighted_unowned_item()
		var ItemIconScene = preload("res://Scenes/Ikons/uni_item_icon.tscn")  # TSCN má připojený ItemIcon.gd
		if ItemManager.items.has(pick_item):
			var item_icon_tex = load(ItemManager.items_icon[pick_item])
			if item_icon_tex:
				var icon_node = ItemIconScene.instantiate()
				icon_node.name = pick_item
				icon_node.texture_normal = item_icon_tex
				icon_node.item_name = pick_item
				icon_node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				icon_node.custom_minimum_size = Vector2(64, 64)
				icon_node.menu_ref_item = self
				
				var canvas_layer = CanvasLayer.new()
				canvas_layer.layer = 5  # Nastav vyšší číslo pro vyšší vrstvu
				icon_node.position = get_viewport().get_visible_rect().size / 2 - Vector2(32, 32)
				canvas_layer.add_child(icon_node)
				add_child(canvas_layer)
		ItemManager.add_item_to_storage(pick_item)
		var new_scene = load("res://Scenes/MainScenes/item_banner.tscn").instantiate()
		var canvas_layer = CanvasLayer.new()
		canvas_layer.layer = 1
		canvas_layer.add_child(new_scene)
		add_child(canvas_layer)  # Přidá novou scénu jako dítě hlavní scény
		new_scene.visible = true
	else:
		print("Nedostatek ItemTokenu")
