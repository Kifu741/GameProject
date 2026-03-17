extends Node


var color_map = {
	1: Color8(46,46,46),
	2: Color8(36,62,53),
	3: Color8(26,35,64),
	4: Color8(43,13,53),
	5: Color8(33,25,25),
}

func give_color(name: String):
	var rarity =  int(Global.get_rarity(name)) #rarity má číslo, 1 = common, 2 uncommon,...
	print(Global.get_rarity(name))
	var new_color = color_map.get(rarity,"WHITE")
	return new_color
