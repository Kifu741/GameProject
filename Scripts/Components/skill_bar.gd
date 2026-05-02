extends Control

signal skill_ready

@export var max_charges: int = 5
@export var current_charges: int = 0
var overflow_charges: int = 0
# Barvy
@export var filled_color := Color(0, 0.6, 1.0, 0.4)
@export var empty_color := Color(0.1, 0.1, 0.1, 0.5)  
@export var border_color := Color(0, 0, 0, 0.6) 

func _ready() -> void:
	queue_redraw()

func add_charge(amount: int = 1) -> void:
	# 1. Zapamatujeme si, jestli už byl bar plný PŘEDTÍM, než jsme přidali nabití
	var was_already_full = (current_charges >= max_charges)
	# 2. Spočítáme teoretickou novou hodnotu
	var new_total = current_charges + amount
	# 3. Rozdělení nabití (do baru vs. do kapsy)
	if new_total > max_charges:
		var zbytek = new_total - max_charges
		overflow_charges += zbytek
		current_charges = max_charges
	else:
		current_charges = new_total
	# 4. Překreslíme vizuál baru
	queue_redraw()
	
	# 5. Signál pošleme POUZE v momentě, kdy se bar naplnil právě teď
	if current_charges == max_charges and not was_already_full:
		emit_signal("skill_ready")

func use_skill() -> void:
	# 1. Místo nuly tam nalijeme to, co jsme měli schované v kapse
	current_charges = overflow_charges
	overflow_charges = 0 # Kapsu po vybrání vyprázdníme
	# 2. Extrémní případ: Měli jsme v kapse víc, než je kapacita baru?
	if current_charges >= max_charges:
		# Schováme zbytek zpátky do kapsy na další kolo
		overflow_charges = current_charges - max_charges
		# Zastavíme aktuální bar přesně na maximu
		current_charges = max_charges
	# 3. Překreslíme vizuál baru (bude prázdný, nebo se do něj rovnou něco nalije)
	queue_redraw()
	# 4. Magie řetězových útoků: Pokud se bar z kapsy hned naplnil na max, hlásíme to dál!
	if current_charges == max_charges:
		emit_signal("skill_ready")

func set_max_charges(new_max: int) -> void:
	max_charges = new_max
	current_charges = clampi(current_charges, 0, max_charges)
	queue_redraw()

func _draw() -> void:
	if max_charges <= 0:
		return
		
	var width := float(size.x)
	var height := float(size.y)
	
	# 1. Kreslení pozadí (celý prázdný bar)
	draw_rect(Rect2(0, 0, width, height), empty_color)
	
	# 2. Kreslení nabití (barevná výplň)
	var fill_ratio = float(current_charges) / float(max_charges)
	var fill_width = width * fill_ratio
	if fill_width > 0:
		draw_rect(Rect2(0, 0, fill_width, height), filled_color)
		
	# 3. Kreslení vnitřních přepážek
	var segment_width = width / float(max_charges)
	var frame_thickness := 0.5 # Používáme tvou tloušťku z HP baru

	for i in range(1, max_charges):
		var x_pos = i * segment_width
		# Nakreslí přepážku stejnou metodou
		draw_line(Vector2(x_pos, 0), Vector2(x_pos, height), border_color, frame_thickness)
		
	# 4. === Tenký rámeček pomocí draw_line (PŘESNÁ KOPIE Z TVÉHO HP BARU) ===
	var frame_color = Color.DIM_GRAY
	
	draw_line(Vector2(0, 0), Vector2(width, 0), frame_color, frame_thickness)               # horní
	draw_line(Vector2(width, 0), Vector2(width, height), frame_color, frame_thickness)      # pravý
	draw_line(Vector2(width, height), Vector2(0, height), frame_color, frame_thickness)     # spodní
	draw_line(Vector2(0, height), Vector2(0, 0), frame_color, frame_thickness)              # levý
