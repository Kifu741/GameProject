extends Control

@export var max_hp: float = 1000
@export var current_hp: float = 850
@export var tick_interval: float = 25   # Čárka každých 100 HP
@export var major_tick_interval: float = 100 # Silnější čárka každých xxx HP
@export var border_color := Color.DARK_SLATE_GRAY


var bar_color := Color(0.8, 0, 0, 0.6)
var bg_color := Color(0.1, 0.1, 0.1, 0.5)
var minor_tick_color := Color(0, 0, 0, 0.6)
var major_tick_color := Color(0, 0, 0, 0.6)
var minor_tick_thickness := 0.40
var major_tick_thickness := 0.70

func _ready():
	queue_redraw()
	
func set_hp(hp: float, max: float) -> void:
	current_hp = clamp(hp, 0, max)
	max_hp = max
	queue_redraw()  # Překreslí HP bar, pokud používáš _draw()

func _draw():
	var width := size.x
	var height := size.y


	# === StyleBox pro pozadí ===
	var bg_box := StyleBoxFlat.new()
	bg_box.bg_color = bg_color
	bg_box.border_color = border_color

	draw_style_box(bg_box, Rect2(Vector2.ZERO, size))
		
	var hp_percent : float = clamp(float(current_hp) / float(max_hp), 0.0, 1.0)
	var hp_width := width * hp_percent

	var fill_box := StyleBoxFlat.new()
	fill_box.bg_color = bar_color
	

	draw_style_box(fill_box, Rect2(Vector2.ZERO, Vector2(hp_width, height)))

	
	# === Čárky ===
	var tick_count := int(max_hp / tick_interval)
	for i in range(1, tick_count):
		var hp_value := i * tick_interval
		var x := float(hp_value) / float(max_hp) * width

		if int(hp_value) % int(major_tick_interval) == 0:
			draw_line(Vector2(x, 0), Vector2(x, height), major_tick_color, major_tick_thickness)
		else:
			if max_hp <= 500: #kreslim slabe pouze pro jednotky s mensim HP baremnez 500
				draw_line(Vector2(x, 0), Vector2(x, height), minor_tick_color, minor_tick_thickness)
	# === Tenký rámeček pomocí draw_line ===
	var frame_color := border_color
	var frame_thickness := 0.5  # nebo 0.25
	var r := 3.0  # poloměr zaoblení (přizpůsob podle měřítka)
	var steps := 8  # kvalita zaoblení rohů

	draw_line(Vector2(0, 0), Vector2(width, 0), frame_color, frame_thickness)               # horní
	draw_line(Vector2(width, 0), Vector2(width, height), frame_color, frame_thickness)      # pravý
	draw_line(Vector2(width, height), Vector2(0, height), frame_color, frame_thickness)     # spodní
	draw_line(Vector2(0, height), Vector2(0, 0), frame_color, frame_thickness)              # levý
