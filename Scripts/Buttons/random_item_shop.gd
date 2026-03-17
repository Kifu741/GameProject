extends Button



func _on_pressed() -> void:
	if Global.ItemToken >= 1:
		Global.ItemToken -= 1
		for child in $"../GridContainer".get_children():
			child.queue_free()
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
				$"../GridContainer".add_child(icon_node)
		ItemManager.add_item_to_storage(pick_item)
		var new_scene = load("res://Scenes/MainScenes/item_banner.tscn").instantiate()
		var canvas_layer = CanvasLayer.new()
		canvas_layer.add_child(new_scene)
		add_child(canvas_layer)  # Přidá novou scénu jako dítě hlavní scény
		new_scene.visible = true
	else:
		print("Nedostatek ItemTokenu")
