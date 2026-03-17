extends CharacterBody2D


@export var unit_scene: PackedScene  # Zajistíme, že bude exportováno v editoruvar respawn_time: float = 10
@export var spawn_location: Vector2
var respawn_time: float = Global.respawn_time["IceWizard"]
var respawn_count: int = Global.respawn_count["IceWizard"]
var real_count: int = 0
var unlimited_respawn = false

var unit_instances: Array = [] # Seznam pro instance jednotek
var timers: Array = []  # Seznam pro Timery

func _ready():
	if respawn_count == 0:
		unlimited_respawn = true
	if Global.spawn_only_once == false:
		pass
	if Global.spawn_only_once == true:
		spawn_only_once()

func spawn_unit():
	if real_count < respawn_count or unlimited_respawn == true:
		real_count += 1
		var unit_instance = unit_scene.instantiate()
		var z = randf_range(Global.ally_max_spawn,Global.ally_min_spawn)
		unit_instance.position = Vector2(-15,z)
		unit_instance.z_index = z
		add_child(unit_instance)
		unit_instances.append(unit_instance)
# Když vyprší hlavní spawn timer
func _on_spawn_timer_timeout():
	spawn_unit()
# Funkce, která bude volána pro každou jednotku po vypršení jejího timeru
func _on_unit_timer_timeout(unit, unit_timer):
	print("Unit respawned: ", unit.name)
	# Můžete provést jakoukoli akci, např. snížení HP, přemístění atd.

func spawn_only_once():
	var z = 0
	var unit_instance = unit_scene.instantiate()
	if Global.summon_spawn == true:
		z = 0
	if Global.summon_spawn == false:
		z = randf_range(Global.ally_1_spawn_max,Global.ally_1_spawn_min)
	unit_instance.position = Vector2(-15,z)
	unit_instance.z_index = z
	add_child(unit_instance)
