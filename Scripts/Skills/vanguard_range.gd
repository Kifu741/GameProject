extends Area2D

var units_in_range: Array = []
var my_unit: Node # Sem si uložíme jednotku, na které aura je

func _ready():
	print("vanguard range zavolala rdy")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D):
	# Zkontrolujeme, jestli to je Ally, jestli není mrtvý a HLAVNĚ: JESTLI TO NEJSEM JÁ SÁM
	if body.is_in_group("Ally") and body != my_unit:
		print("Ally ", body.name, " vstoupil do Vanguard Range!")
		units_in_range.append(body)
		check_vanguard_buff() # Zkontrolujeme, jestli máme změnit armor

func _on_body_exited(body: Node2D):
	# Tady můžeme použít rychlou kontrolu, jestli v poli to tělo vůbec je
	if body in units_in_range:
		print("Ally ", body.name, " opustil Vanguard Range.")
		units_in_range.erase(body)
		check_vanguard_buff() # Zkontrolujeme, jestli máme změnit armor

# TATO FUNKCE ŘÍDÍ PŘIDÁVÁNÍ A ODEBÍRÁNÍ ARMORU
func check_vanguard_buff():
	if not is_instance_valid(my_unit): 
		return

	if units_in_range.is_empty():
		# Je prázdno (jsem sám) -> PŘIDÁME ARMOR III
		if not Modifiers.armor_III_math in my_unit.damage_taken_modifiers:
			my_unit.damage_taken_modifiers.append(Modifiers.armor_III_math)
			print("🛡️ Vanguard aktivní! Jsem sám, dostávám Armor III.")
			Fx.show_armor(my_unit,"++Vanguard++")
	else:
		# Někdo tu je -> ODEBEREME ARMOR III
		if Modifiers.armor_III_math in my_unit.damage_taken_modifiers:
			my_unit.damage_taken_modifiers.erase(Modifiers.armor_III_math)
			print("❌ Vanguard deaktivován! Spojenci jsou moc blízko.")
			Fx.show_armor(my_unit,"--Vanguard--")
