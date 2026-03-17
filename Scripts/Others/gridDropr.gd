extends GridContainer

# Povolíme drop pro všechny TextureButtony
func _can_drop_data(position, data):
	return data is TextureButton

# Metoda pro manipulaci s přetaženými daty
func _drop_data(position, data):
	# Pokud má data rodiče, odstraníme ho a přidáme je do GridContaineru
	if data.get_parent():
		data.get_parent().remove_child(data)
	
	# Přidáme přetahovaný TextureButton do GridContaineru
	add_child(data)
	print("TADY: Postava přetahována")

	# Získáme metadata postavy
	var character_name = data.get_meta("character_name")
	
	# Smazání postavy ze seznamu 'selected_characters'
	for i in range(Global.selected_characters.size()):
		if Global.selected_characters[i]["name"] == character_name:
			Global.selected_characters.remove_at(i)
			print("❌ Postava ", character_name, " odstraněna ze seznamu selected_characters")
			break
