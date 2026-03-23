extends Area2D

func _ready():
	print("breakguard aura zavolala rdy")
	# Připojení signálů (pokud jsi to neudělal v editoru ručně)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D):
	# Zkontrolujeme, jestli to je opravdu nepřítel a jestli není mrtvý
	if body.is_in_group("Enemy") and not body.dead:
		print("Nepřítel ", body.name, " vstoupil do Breakguard Aury!")
		# Aplikujeme zpomalení
		if Modifiers.vulnerability_III_math not in body.damage_taken_modifiers:
			body.damage_taken_modifiers.append(Modifiers.vulnerability_III_math)
			#Fx._spawn_text(body,"--Armor--",Color.DARK_RED,1)
			Fx.show_skill(body,"Vulnerability III",SkillTreeGl.armor_debuff_modifiers)
func _on_body_exited(body: Node2D):
	# Když odejde, vrátíme mu rychlost zpět!
	if body.is_in_group("Enemy"):
		print("Nepřítel ", body.name, " opustil Breakguard Auru.")
		if Modifiers.vulnerability_III_math in body.damage_taken_modifiers:
			body.damage_taken_modifiers.erase(Modifiers.vulnerability_III_math)
			Fx._spawn_text(body,"++Armor++",Color.LIGHT_SLATE_GRAY,1)
