extends TextureButton 

var menu_ref: Node = null
var unit_name = "IceWizard"
var spawner_path = "/root/LVL 1_1/" + unit_name + "Spawner" #jmeno musí být /root/LVL 1_1/ název uzlu ve scene ArcherSpawner (toho typu 2DChar)
var first_time = true
@onready var CDBar: TextureProgressBar = $CDBar
@onready var CDLabel: Label = $CDLabel
signal cooldown_finished
# cooldown proměnné
var cooldown_time: float = 0.0
var remaining_time: float = 0.0
var cooling_down: bool = false
# tady je globální respawn (celý čas)
var full_cd: float = Global.respawn_time[unit_name]
var noone_left = false

func _ready():
	print("JSEM RDY")
	var menus = get_tree().get_nodes_in_group("menu")
	if menus.size() > 0:
		menu_ref = menus[0]  # vezme první nalezený uzel ve skupině "menu"
	$ColorRect.color = IkonsBg.give_color(unit_name)
	# výchozí stav cooldown overlay
	CDBar.visible = false
	CDLabel.visible = false

func _process(delta: float) -> void:
	# update level textu
	$Label.text = str("lvl.", Global.get_level(unit_name))

	# evoluce ikony
	if Global.evolved_icon[unit_name] == true:
		self.texture_normal = load("res://Pictures/Other/evolvedIcon.png")

	# škálování podle scény
	if Global.in_LVL == true:
		self.scale = Vector2(0.3, 0.3)
		if first_time == true:
			start_cooldown(full_cd, 0.75)
			first_time = false
	else:
		self.scale = Vector2(1, 1)

	# cooldown update
	if noone_left == false:
		if cooling_down:
			remaining_time -= delta
			CDBar.value = max(remaining_time, 0)
			self.disabled = true #tlacitko je zablokovane
			if remaining_time > 0:
				CDLabel.text = str(int(ceil(remaining_time)))

			else:
				self.disabled = false  # tlačítko se odblokuje
				# cooldown skončil
				cooling_down = false
				CDBar.visible = false
				CDLabel.visible = false
	elif  noone_left == true:
		CDLabel.text = "X"

func _on_pressed() -> void:
	if Global.in_LVL == true:
		start_cooldown(full_cd)
	if Global.in_upgrade == true:
		menu_ref.move_icon_to_slot(self)
	if menu_ref != null and Global.in_level_selection:
		menu_ref.move_icon_to_slot(self)


# spuštění cooldownu
# param: total_time = délka CD
# param: progress = kolik už je "odbytých" (0.0 = od začátku, 0.25 = čtvrtina, 0.5 = polovina...)
func start_cooldown(total_time: float, progress: float = 0.0) -> void:
	if first_time == false:
		spawn_unit()
	cooldown_time = total_time
	# zbývající čas = celkový čas mínus už proběhnutý
	remaining_time = total_time * (1.0 - progress)
	cooling_down = true

	CDBar.visible = true
	CDBar.max_value = total_time
	CDBar.value = remaining_time

	CDLabel.visible = true
	CDLabel.text = str(int(ceil(remaining_time)))


func spawn_unit():
	var spawner = get_node(spawner_path)
	if spawner.real_count < Global.respawn_count[unit_name]:
		if (spawner.real_count + 1) == Global.respawn_count[unit_name]:
			spawner.spawn_unit()
			noone_left = true
		else:
			spawner.spawn_unit()
		
