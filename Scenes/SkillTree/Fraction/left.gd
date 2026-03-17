extends Control

# Tady si rozděl tlačítka do jednotlivých skupin
@onready var group_t1: Array[TextureButton] = [$AA,$BB,$CC]
@onready var group_t2: Array[TextureButton] = [$DD,$EE,$FF,$GG]
@onready var group_t3: Array[TextureButton] = [$HH,$II,$JJ,$KK,$LL]
@onready var group_t4: Array[TextureButton] = [$MM,$NN,$OO,$PP]
@onready var group_t5: Array[TextureButton] = [$QQ,$RR,$SS,$TT,$UU]
# Všechny skupiny dáme do jednoho seznamu, aby se kód lépe psal
@onready var all_groups: Array = [group_t1, group_t2, group_t3, group_t4, group_t5]
var choosen_icons: Array = [] 
func _ready() -> void:
	# Projdeme všechny nadefinované skupiny
	for group in all_groups:
		for btn in group:
			if not btn.pressed.is_connected(_on_button_pressed):
				# .bind(btn, group) pošle funkci informaci o tlačítku A TAKÉ o jeho skupině
				btn.pressed.connect(_on_button_pressed.bind(btn, group))
			
func _on_button_pressed(clicked_button: TextureButton, active_group: Array) -> void:
	print("🔒 Zamykám skupinu pro: ", clicked_button.name)
	if clicked_button.name not in choosen_icons: #pokud uz je ve choosen_icons, tak ho tam nepridame znovu 
		choosen_icons.append(clicked_button.name)
	# Projdeme pouze tu skupinu, ze které pochází zmáčknuté tlačítko
	for btn in active_group:
		if btn == clicked_button:
			# Toto je to zmáčknuté tlačítko - necháme ho být
			btn.disabled = false
		else:
			# Ostatní tlačítka v téže skupině vypneme
			btn.disabled = true
