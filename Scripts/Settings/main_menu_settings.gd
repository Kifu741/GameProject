extends Control 

const WINDOWED = DisplayServer.WINDOW_MODE_WINDOWED
const FULLSCREEN = DisplayServer.WINDOW_MODE_FULLSCREEN

func set_fullscreen():
	DisplayServer.window_set_mode(FULLSCREEN)
func set_windowed():
	DisplayServer.window_set_mode(WINDOWED)
func is_fullscreen() -> bool:
	return DisplayServer.window_get_mode() == FULLSCREEN
func toggle_fullscreen(is_checked: bool):
	if is_checked:
		set_fullscreen()
	else:
		set_windowed() 
func switch_fullscreen(): #pouzivam toto
	if is_fullscreen():
		Global.full_screen = false
		set_windowed()
	else:
		Global.full_screen = true
		set_fullscreen()
func _on_full_screen_button_button_up() -> void:
	switch_fullscreen()

func _ready() -> void:
	$MasterSound.value = Global.sound_master
	$MusicSound.value = Global.sound_music 
	$SFXSound.value = Global.sound_sfx
	$FullScreenButton.button_pressed = Global.full_screen

func _process(delta: float) -> void:
	Global.sound_master = $MasterSound.value
	Global.sound_music =  $MusicSound.value
	Global.sound_sfx = $SFXSound.value
	Global.full_screen = $FullScreenButton.button_pressed

func balance_and_reset() -> void:
	GameSaveGl.reset_progress()
	Global.add_character_to_owned("Knight")
	Global.add_character_to_owned("Archer")
	Global.add_character_to_owned("IceWizard")
	Global.add_character_to_owned("Lancer")
	Global.add_character_to_owned("Swordsman")
	Global.add_character_to_owned("Templar")
	Global.Wood += 5000
	Global.BasicSummonCrystal += 30
	for level in Global.all_levels:
		var str_lvl = str(level)
		Global.complete_level(str_lvl)
		print(level)
	print("BALANCE TEST + RESET")


func _on_button_2_pressed() -> void:
	balance_and_reset()
