extends Control

# Tady si rozděl tlačítka do jednotlivých skupin
@onready var group_t1: Array[TextureButton] = [$AA,$BB,$CC]
@onready var group_t2: Array[TextureButton] = [$DD,$EE,$FF,$GG]
@onready var group_t3: Array[TextureButton] = [$HH,$II,$JJ,$KK,$LL]
@onready var group_t4: Array[TextureButton] = [$MM,$NN,$OO,$PP]
@onready var group_t5: Array[TextureButton] = [$QQ,$RR,$SS,$TT,$UU]

# Logické proměnné pro stavy (pokud je budeš potřebovat jinde v kódu)
var T1: bool = false
var T2: bool = false
var T3: bool = false
var T4: bool = false
var T5: bool = false

# Všechny skupiny dáme do jednoho seznamu
@onready var all_groups: Array = [group_t1, group_t2, group_t3, group_t4, group_t5]
var choosen_icons: Array = [] 

func _ready() -> void:
	# 1. Nejdříve všechna tlačítka zamkneme, aby hráč nemohl přeskakovat
	for group in all_groups:
		for btn in group:
			btn.disabled = true
			if not btn.pressed.is_connected(_on_button_pressed):
				# Zjistíme číslo tieru (1 až 5) podle indexu v poli
				var tier_number = all_groups.find(group) + 1
				# .bind pošle: tlačítko, jeho skupinu a číslo tieru
				btn.pressed.connect(_on_button_pressed.bind(btn, group, tier_number))
	
	# 2. Odemkneme startovní úroveň (T1)
	is_tier_selected(1)

func _on_button_pressed(clicked_button: TextureButton, active_group: Array, tier_number: int) -> void: 
	print("🔒 Zamykám ostatní v: ", clicked_button.name, " (Tier ", tier_number, ")")
	if clicked_button.name not in choosen_icons:
		choosen_icons.append(clicked_button.name)
	
	# Projdeme pouze tu skupinu, ze které pochází zmáčknuté tlačítko
	for btn in active_group:
		if btn == clicked_button:
			btn.disabled = false # Vybrané zůstane aktivní
			btn.button_mask = 0
			btn.toggle_mode = true
			btn.set_pressed_no_signal(true)
		else:
			btn.disabled = true # Ostatní v témže tieru se zamknou
			
	# Po kliknutí na button v aktuálním tieru odemkneme tier následující
	is_tier_selected(tier_number + 1)
	
func is_tier_selected(tier_number: int):
	# tier_number je např. 2, index v poli all_groups je tedy 1
	var index = tier_number - 1
	
	# Kontrola, zda se nepokoušíme odemknout tier 6, který neexistuje
	if index < all_groups.size():
		var next_group = all_groups[index]
		
		# TADY JE TA ZMĚNA: Prostě odemkneme ÚPLNĚ VŠECHNA tlačítka v dalším tieru
		for btn in next_group:
			btn.disabled = false
			
		print("🔓 Tier ", tier_number, " byl odemknut.")

func reset_selection():
	# 1. Vymažeme seznam vybraných ikon
	choosen_icons.clear()
	# 2. Vynulujeme logické proměnné (pokud je používáš)
	T1 = false
	T2 = false
	T3 = false
	T4 = false
	T5 = false
	
	# 3. Zamkneme úplně všechna tlačítka ve všech skupinách
	for group in all_groups:
		for btn in group:
			btn.disabled = true
	
	# 4. Odemkneme zpět první tier, aby mohl hráč začít znovu
	is_tier_selected(1)
	
	print("🔄 Výběr byl resetován.")

func restore_unlocked_skills(saved_icons: Array):
	# 1. Nejdřív všechno vyresetujeme, abychom měli úplně čistý stůl
	reset_selection()
	
	# 2. PROCHÁZÍME TIERY HEZKY POPŘADĚ (T1, T2, T3, T4, T5)
	for i in range(all_groups.size()):
		var current_group = all_groups[i]
		var tier_number = i + 1
		
		# 3. Podíváme se na všechna tlačítka v tomto tieru
		for btn in current_group:
			# Pokud je jméno tohoto tlačítka v našem uloženém seznamu (např. ["AA", "FF"...])
			if btn.name in saved_icons:
				# NAŠLI JSME HO!
				# Nasimulujeme kliknutí a funkce hezky zamkne tento tier a odemkne DALŠÍ
				_on_button_pressed(btn, current_group, tier_number)
				
				# Důležité: V jednom tieru může být vybraný jen jeden skill.
				# Takže jakmile ho najdeme a klikneme, přerušíme tento tier a jdeme na další.
				break
	
	print("✨ Dovednosti úspěšně obnoveny ve správném pořadí: ", choosen_icons)

# Tuto funkci zavoláš zvenku (z hlavního menu), když hráč vybere nějakou postavu
func load_unit_tree(unit_name: String):
	print("📂 Načítám skill tree pro jednotku: ", unit_name)
	
	# 1. Požádáme náš Storage (tlumočníka), aby nám našel a přeložil skilly této jednotky na AA, BB, CC...
	var saved_codes = SkillTreeStorageGl.get_unlocked_codes_for_ui(unit_name)
	
	# 2. Nyní ty kódy pošleme rovnou do tvé funkce, která fyzicky odemkne tlačítka
	restore_unlocked_skills(saved_codes)
	print(saved_codes)
