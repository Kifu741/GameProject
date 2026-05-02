extends Node

var text_scene = preload("res://Scenes/Banners/floating_text.tscn")

# --- SYSTÉM FRONTY (QUEUE) ---
# Ukládáme si sem seznam textů pro každou jednotku zvlášť.
var unit_text_queues: Dictionary = {}
const TEXT_DELAY: float = 0.35 # Časová mezera mezi texty (v sekundách). Můžeš si upravit!

# --- HLAVNÍ FUNKCE PRO VŠECHNY TYPY TEXTŮ ---
func _spawn_text(target: Node2D, text: String, color: Color, size: float = 1.0):
	if not is_instance_valid(target): return # Pojistka, kdyby cíl už neexistoval
	
	# Získáme unikátní ID jednotky, abychom jí udělali vlastní frontu
	var target_id = target.get_instance_id()
	
	# Pokud jednotka ještě nemá svou frontu, vytvoříme ji
	if not unit_text_queues.has(target_id):
		unit_text_queues[target_id] = []
		
	# Přidáme náš nový text na konec fronty jako balíček informací
	unit_text_queues[target_id].append({
		"target": target,
		"text": text,
		"color": color,
		"size": size
	})
	
	# Pokud to byl první text, co zrovna přišel, rovnou frontu odstartujeme
	if unit_text_queues[target_id].size() == 1:
		_process_queue(target_id)


# --- ZPRACOVÁNÍ FRONTY (Neviditelný motor) ---
func _process_queue(target_id: int):
	# Dokud má jednotka ve frontě nějaké texty...
	while unit_text_queues.has(target_id) and unit_text_queues[target_id].size() > 0:
		
		# Vezmeme ten úplně první v řadě (na pozici 0)
		var data = unit_text_queues[target_id][0]
		var target = data["target"]
		
		# POJISTKA: Pokud jednotka během čekání zemřela a zmizela, frontu zahodíme
		if not is_instance_valid(target):
			unit_text_queues.erase(target_id)
			break
			
		# 1. ZOBRAZENÍ TEXTU
		var text_instance = text_scene.instantiate()
		get_tree().current_scene.add_child(text_instance)
		
		var spawn_pos = target.global_position + Vector2(0, -50)
		if target.name == "EnemyBase1": #kdyz utoci do enemy base
			spawn_pos = target.global_position + Vector2(40, -60)
		text_instance.global_position = spawn_pos
		text_instance.start(data["text"], data["color"], data["size"])
		
		# 2. ČEKÁNÍ (Ten hlavní trik)
		await get_tree().create_timer(TEXT_DELAY).timeout
		
		# 3. ODSTRANĚNÍ Z FRONTY
		# Text byl zobrazen, vymažeme ho z pozice 0, aby mohl jít na řadu další
		if unit_text_queues.has(target_id) and not unit_text_queues[target_id].is_empty():
			unit_text_queues[target_id].pop_front()
			
	# Když je fronta úplně prázdná, smažeme zbytečný záznam ve slovníku
	if unit_text_queues.has(target_id):
		unit_text_queues.erase(target_id)


# --- KONKRÉTNÍ PŘÍKAZY PRO HRU (Zůstaly stejné) ---

func show_damage(target: Node2D, amount: float, is_crit: bool = false):
	var color = SkillTreeGl.dmg_color
	var size = 1.2
	var text = str(int(amount)) 
	
	if is_crit:
		color = SkillTreeGl.crit_execute
		size = 1.5 
		text += "!"
	
	_spawn_text(target, text, color, size)

func show_heal(target: Node2D, amount: float):
	var text = "+" + str(int(amount))
	_spawn_text(target, text, SkillTreeGl.heal_regen_lifesteal, 1.0)

func show_skill(unit: Node2D, skill_name: String, color: Color): #všechny skilly ve skilltree
	_spawn_text(unit, skill_name, color, 1.2)

#func show_status(unit: Node2D, status_name: String):
	#_spawn_text(unit, status_name, Color.CYAN, 1.0)

func show_armor(unit: Node2D, status_name: String):
	_spawn_text(unit, status_name, SkillTreeGl.armor_reduction_modifiers, 1.0)

func show_dodge(target: Node2D):
	# Zobrazí nápis DODGE. Dal jsem trochu větší velikost (1.2), ať to vynikne.
	# Barvu si můžeš změnit na nějakou svou z SkillTreeGl, tady je neutrální světle šedá.
	_spawn_text(target, "DODGE!", Color.LIGHT_GRAY, 1.0)

func show_block(target: Node2D):
# Znovu to samé pro štít
	var text_s_emoji = "[img=16x16]res://Pictures/Icons/shield_icon.png[/img] BLOCKED!"
	
	_spawn_text(target, text_s_emoji, Color.SILVER, 1.0)
