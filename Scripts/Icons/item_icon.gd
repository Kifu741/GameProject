extends TextureButton
# nebo TextureRect, ale pokud chceš reagovat na klik, TextureButton je lepší

@export var item_name: String
var rarity: int = 0
var source_container: Node
var menu_ref_item: Node = null
@onready var basic = $Basic
@onready var rare = $Rare
@onready var epic = $Epic
@onready var legendary = $Legendary
func _ready():
	# Můžeš použít signal z tlačítka, nebo connect ručně
	self.pressed.connect(_on_pressed)
	if rarity == 1:
		basic.visible = true
	if rarity == 2:
		rare.visible = true
	if rarity == 3:
		epic.visible = true
	if rarity == 4:
		legendary.visible = true
func _on_pressed():
	Global.open_item_window = true
	if Global.in_item_selection == true:
		if menu_ref_item:
			menu_ref_item.move_item_icon_to_slot(self)

#func show_rarity_icon(rarity:int):
