extends Area2D

var units_in_range: Array = []
var owner_unit: Node = null # Sem si uložíme jednotku, která tuhle auru nosí
var spusteno: bool = false

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	# Vytvoříme časovač, který bude každou vteřinu kontrolovat situaci
	var check_timer = Timer.new()
	check_timer.wait_time = 1.0 # Kontrola proběhne každou 1 vteřinu
	check_timer.autostart = true
	check_timer.timeout.connect(_on_check_timer_timeout)
	add_child(check_timer)

func _on_body_entered(body: Node2D):
	# Tvá původní pojistka - je skvělá!
	if body.is_in_group("Enemy") and not body in units_in_range:
		units_in_range.append(body)

func _on_body_exited(body: Node2D):
	if body.is_in_group("Enemy"):
		units_in_range.erase(body)

# --- NOVÁ ČÁST: Pravidelná kontrola ---
func _on_check_timer_timeout():
	# 1. Vyčistíme pole od nepřátel, kteří už zemřeli nebo byli smazáni z paměti
	# (Godot by jinak mohl počítat i duchy smazaných nepřátel)
	units_in_range = units_in_range.filter(func(enemy): return is_instance_valid(enemy) and not enemy.get("dead"))
	
	# 2. Zkontrolujeme, jestli majitel aury vůbec existuje a žije
	#if is_instance_valid(owner_unit):
	# 3. HLAVNÍ PODMÍNKA: Je jich tam 7 nebo víc?
	if units_in_range.size() >= 7:
		if spusteno == false:
			Fx.show_skill(owner_unit,"Agains All Ods ON", SkillTreeGl.armor_reduction_modifiers)
			spusteno = true
		# Spustíme/Prodloužíme Regen II!
		BuffManager.apply_regen(owner_unit,owner_unit.HP,0.03,1,1)
	else:
		if spusteno == true:
			Fx._spawn_text(owner_unit,"Against All Ods OFF", SkillTreeGl.armor_debuff_modifiers)
		spusteno = false
	
