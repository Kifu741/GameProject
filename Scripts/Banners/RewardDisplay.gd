extends HBoxContainer

@onready var icon = $Icon
@onready var amount_label = $AmountLabel
var data = {}


func set_reward_data(reward: Dictionary):
	data = reward
	# Získání ikony podle typu a id
	var icon_texture = null
	if Global.reward_icon_map.has(reward.type) and  Global.reward_icon_map[reward.type].has(reward.id):
		icon_texture = load(Global.reward_icon_map[reward.type][reward.id])
		print(icon_texture)
	if reward.type in ["character"] and Global.reward_icon_map.has(reward.type):
		for char in Global.characters_data:
			if char["name"] == reward.id:
				Global.new_unit_data = char
				break
		icon_texture = load(Global.reward_icon_map[reward.type]["Character"])
	if reward.type in ["weapon"] and Global.reward_icon_map.has(reward.type):
		icon_texture = load(Global.reward_icon_map[reward.type]["Weapon"])
		print(icon_texture,"IKON TEXTURE")
		Global.new_item_name = reward.id
	if reward.type == "summon_crystal":
		icon_texture = load(Global.reward_icon_map[reward.type][reward.id])
		print("MEL bych pridat summmon ikonku")
	else:
		print("Z Reward Display - nevybral jsem si žadnou ikonku")

	# Nastavení ikonky, nebo výchozí
	$Icon.texture = icon_texture
	# Pokud je to postava nebo zbraň, neukazuj počet
	if reward.type in ["character"]:
		$AmountLabel.visible = false
		Global.next_opening_unit = true
	if reward.type in ["weapon"]:
		$AmountLabel.visible = false
		Global.next_opening_item = true
	else:
		$AmountLabel.visible = false
		$AmountLabel.text = str(reward.amount) + " X"
