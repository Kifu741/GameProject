extends CharacterBody2D


@export var unit_scene: PackedScene  # Zajistíme, že bude exportováno v editoruvar respawn_time: float = 10
@export var respawn_time: float = Global.enemy_respawn_time["SkeletonGreatSwordMan"]
@export var respawn_count: int = Global.enemy_respawn_count["SkeletonGreatSwordMan"]
var real_count: int = 0
var unlimited_respawn = false

var unit_instances: Array = [] # Seznam pro instance jednotek
var timers: Array = []  # Seznam pro Timery


func _ready():
	if respawn_count == 0:
		unlimited_respawn = true
	if Global.spawn_only_once == false:
		# Přednastavený timer, který spustí spawnování jednotky
		var spawn_timer = Timer.new()
		spawn_timer.wait_time = (respawn_time + randf() - 1.0) / 4
		spawn_timer.one_shot = false  # Chceme, aby timer běžel stále
		spawn_timer.connect("timeout", Callable(self, "_on_spawn_timer_timeout"))
		add_child(spawn_timer)
		spawn_timer.start()
		spawn_timer.wait_time = respawn_time + randf() - 1.0
	if Global.spawn_only_once == true:
		spawn_only_once()


func spawn_unit():
	if real_count < respawn_count or unlimited_respawn == true:
		real_count += 1
		var unit_instance = unit_scene.instantiate()
		var z = randf_range(Global.enemy_max_spawn,Global.enemy_min_spawn)
		unit_instance.position = Vector2(-15,z)
		unit_instance.z_index = z
		add_child(unit_instance)
		
		# Pro každou novou jednotku vytvoříme její vlastní timer
		var unit_timer = Timer.new()

		unit_timer.one_shot = false
		add_child(unit_timer)
		unit_timer.start()
		unit_instances.append(unit_instance)
		timers.append(unit_timer)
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
		z = randf_range(Global.enemy_1_spawn_max,Global.enemy_1_spawn_min)
	unit_instance.position = Vector2(-15,z)
	unit_instance.z_index = z
	add_child(unit_instance)
