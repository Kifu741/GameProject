extends Node

# Definujeme 4 tabulky XP – každý prvek pole je počet XP potřebných pro přechod z daného levelu na další.
var xp_tables: Dictionary = { #NEV9M K ČEMU TU JE
	"table1": [10, 20, 30, 40],     # common
	"table2": [20, 40, 60, 80],      # uncommon
	"table3": [40, 80, 120, 160],     # rare
	"table4": [80, 160, 240, 320],    # epic
	"table5": [160, 320, 480, 640],    #legendary
}

# Vrátí kolik XP je třeba pro další level.
# current_level je aktuální level charakteru (před level-upem).
# Předpokládáme, že přechod z levelu 1 na 2 použije xp_tables[...][0] atd.
func get_xp_cost(table_id: String, current_level: int) -> int:
	if xp_tables.has(table_id):
		var table = xp_tables[table_id]
		# Pokud je level definován v tabulce:
		if current_level - 1 < table.size():
			return table[current_level - 1]
			print("to prvni")
		else:
			# Pokud je level nad definovaný rozsah, můžeš třeba vrátit poslední hodnotu (nebo ji nějak vynásobit)
			return table[table.size() - 1]
			print("to druhe")
	else:
		print("⚠️ XP tabulka", table_id, "neexistuje!")
		return 69
