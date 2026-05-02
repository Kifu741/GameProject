extends Area2D

# Sem se přes SkillTreeGl nahraje jednotka, kterou radar hlídá
var moje_jednotka: Node 

var ally_in_range: Array = []
var enemy_in_range: Array = []

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

# --- SIGNÁLY PRO VSTUP A VÝSTUP ---
func _on_body_entered(body: Node2D):
	if body == moje_jednotka: 
		return # Ignorujeme sami sebe
	
	if body.is_in_group("Enemy") and not body in enemy_in_range:
		enemy_in_range.append(body)
		vyhodnot_duel()
		
	if body.is_in_group("Ally") and not body in ally_in_range:
		ally_in_range.append(body)
		vyhodnot_duel()

func _on_body_exited(body: Node2D):
	if body.is_in_group("Enemy"):
		enemy_in_range.erase(body)
		vyhodnot_duel()
		
	if body.is_in_group("Ally"):
		ally_in_range.erase(body)
		vyhodnot_duel()

# --- HLAVNÍ LOGIKA DUELU ---
func vyhodnot_duel():
	# Pojistka: Pokud moje jednotka umřela nebo zmizela, už nic neřešíme
	if not is_instance_valid(moje_jednotka) or ("dead" in moje_jednotka and moje_jednotka.dead):
		return

	# Vyčistíme pole od smazaných mrtvol, aby hra nespadla
	# (Využíváme operátor 'in', abysme bezpečně zkontrolovali proměnnou dead)
	ally_in_range = ally_in_range.filter(func(u): return is_instance_valid(u) and not ("dead" in u and u.dead))
	enemy_in_range = enemy_in_range.filter(func(u): return is_instance_valid(u) and not ("dead" in u and u.dead))
	
	# Zkontrolujeme podmínky: 0 spojenců a PŘESNĚ 1 nepřítel
	if ally_in_range.size() == 0 and enemy_in_range.size() == 1:
		zapni_buff()
	else:
		vypni_buff()

func zapni_buff():
	if not moje_jednotka.get_meta("duel_mode_active", false):
		moje_jednotka.set_meta("duel_mode_active", true)
		moje_jednotka.DMG *= 1.5
		moje_jednotka.damage_taken_modifiers.append(Modifiers.armor_II_math)
		if Fx.has_method("show_skill"):
			Fx.show_skill(moje_jednotka, "DUEL ON", Color.GOLD)

func vypni_buff():
	if moje_jednotka.get_meta("duel_mode_active", false):
		moje_jednotka.set_meta("duel_mode_active", false)
		moje_jednotka.DMG /= 1.5
		moje_jednotka.damage_taken_modifiers.erase(Modifiers.armor_II_math)
		if Fx.has_method("show_skill"):
			Fx.show_skill(moje_jednotka, "DUEL OFF", Color.GRAY)
