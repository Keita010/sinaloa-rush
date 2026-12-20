extends Control

@export_file("*.tscn") var game_scene := "res://scenes/main.tscn"

@onready var dim: Control = $Dim
@onready var best_label: Label = $VBoxContainer/BestLabel
@onready var settings_menu: SettingsMenu = $SettingsMenu
@onready var play_button: BaseButton = $VBoxContainer2/PlayButton
@onready var settings_button: BaseButton = $VBoxContainer2/SettingsButton
@onready var quit_button: BaseButton = $VBoxContainer2/QuitButton


func _ready() -> void:
	theme = UITheme.build()
	best_label.text = "MEJOR PUNTUACIÓN: %d" % GameManager.best_score
	move_child(dim, -1)
	move_child(settings_menu, -1)

	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.hide()
	settings_menu.hide()

	play_button.pressed.connect(_on_play_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	settings_menu.visibility_changed.connect(_on_settings_visibility_changed)

	if OS.has_feature("ios") or OS.has_feature("web"):
		quit_button.hide()

	MusicManager.stop()


func _on_play_pressed() -> void:
	if game_scene == "" or not ResourceLoader.exists(game_scene):
		push_warning("MainMenu: no encuentro la escena de juego: '%s'" % game_scene)
		return
	LoadingScreen.go_to(get_tree(), game_scene)


func _on_settings_pressed() -> void:
	dim.show()
	settings_menu.open()


func _on_settings_visibility_changed() -> void:
	dim.visible = settings_menu.visible


func _on_quit_pressed() -> void:
	get_tree().quit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if settings_menu.visible:
			settings_menu.close()
		else:
			get_tree().quit()
