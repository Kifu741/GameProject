class_name AnimationComponent extends Node

@export var from_center : bool = true
@export var hover_scale :Vector2 = Vector2(1,1)
@export var time : float = 0.1
@export var transition_type : Tween.TransitionType

var target : Control
var default_scale : Vector2

func  _ready() -> void:
	await  Engine.get_main_loop().process_frame
	target = get_parent()
	
	call_deferred("setup")
	connect_signals()

func connect_signals() -> void :
	target.mouse_entered.connect(on_hover)
	target.mouse_exited.connect(off_hover)
	

func setup() -> void:
	if from_center:
		target.pivot_offset = target.size / 2
	default_scale = target.scale

func on_hover() -> void:
	add_tween("scale", hover_scale, time)

func off_hover() -> void:
	add_tween("scale", default_scale, time)
	
func add_tween(property: String, value, seconds: float) -> void:
	var tween =  target.get_tree().create_tween()
	tween.tween_property(target, property, value, seconds).set_trans(transition_type)
	
	
	
	
