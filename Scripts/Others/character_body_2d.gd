extends CharacterBody2D


@export var unit_scene: PackedScene  # Zajistíme, že bude exportováno v editoru
@export var respawn_time: float = 5
@export var spawn_location: Vector2

var unit_instances: Array = [] # Seznam pro instance jednotek
var timers: Array = []  # Seznam pro Timery


func _ready():
	# Přednastavený timer, který spustí spawnování jednotky
	var spawn_timer = Timer.new()
	spawn_timer.wait_time = respawn_time
	spawn_timer.one_shot = false  # Chceme, aby timer běžel stále
	spawn_timer.connect("timeout", Callable(self, "_on_spawn_timer_timeout"))
	add_child(spawn_timer)
	spawn_timer.start()

func spawn_unit():
	var unit_instance = unit_scene.instantiate()
	var z = randf_range(-15,15)
	unit_instance.position = Vector2(0,z)
	unit_instance.z_index = z
	add_child(unit_instance)
	
	# Pro každou novou jednotku vytvoříme její vlastní timer
	var unit_timer = Timer.new()

	unit_timer.one_shot = false
	unit_timer.connect("timeout", Callable(self,"_on_unit_timer_timeout"))
	add_child(unit_timer)
	unit_timer.start()
	unit_instances.append(unit_instance)
	timers.append(unit_timer)
	
# Když vyprší hlavní spawn timer
func _on_spawn_timer_timeout():
	spawn_unit()
