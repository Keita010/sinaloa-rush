extends CanvasLayer

const ICON_SIZE := 84

@export var sushi_icon: Texture2D
@export var game_over_icon_size := 72

@export_group("Game over")
@export var hide_markers_on_game_over := true

@onready var hud_root: Control = $HUDRoot
@onready var top_bar: HBoxContainer = $HUDRoot/TopBar
@onready var second_band: VBoxContainer = $HUDRoot/SecondBand
@onready var label: Label = $HUDRoot/TopBar/SushiSign/SushiBox/SushiLabel
@onready var score_label: Label = $HUDRoot/TopBar/ScoreSign/ScoreBox/ScoreLabel
@onready var pause_button: Button = $HUDRoot/TopBar/PauseButton
@onready var pause_overlay: Control = $HUDRoot/PauseOverlay
@onready var resume_button: Button = $HUDRoot/PauseOverlay/PauseCenter/PausePanel/PauseVBox/ResumeButton
@onready var restart_button: Button = $HUDRoot/PauseOverlay/PauseCenter/PausePanel/PauseVBox/RestartButton
@onready var settings_button: Button = $HUDRoot/PauseOverlay/PauseCenter/PausePanel/PauseVBox/SettingsButton
@onready var main_menu_button: Button = $HUDRoot/PauseOverlay/PauseCenter/PausePanel/PauseVBox/MainMenuButton
@onready var settings_menu: SettingsMenu = $HUDRoot/SettingsMenu
@onready var chef_warning: Control = $HUDRoot/SecondBand/WarningCenter/ChefWarning
@onready var powerup_box: VBoxContainer = $HUDRoot/SecondBand/PowerupBox
@onready var zone_banner: Control = $HUDRoot/ZoneCenter
@onready var zone_label: Label = $HUDRoot/ZoneCenter/ZoneLabel
@onready var game_over_overlay: Control = $HUDRoot/GameOverOverlay
@onready var game_over_vbox: VBoxContainer = $HUDRoot/GameOverOverlay/GameOverCenter/GameOverPanel/GameOverVBox
@onready var result_label: Label = $HUDRoot/GameOverOverlay/GameOverCenter/GameOverPanel/GameOverVBox/ResultLabel
@onready var best_label: Label = $HUDRoot/GameOverOverlay/GameOverCenter/GameOverPanel/GameOverVBox/BestLabel
@onready var retry_button: Button = $HUDRoot/GameOverOverlay/GameOverCenter/GameOverPanel/GameOverVBox/RetryButton
@onready var game_over_menu_button: Button = $HUDRoot/GameOverOverlay/GameOverCenter/GameOverPanel/GameOverVBox/GameOverMenuButton

var powerup_rows := {}
var sushi_result_label: Label
var zone_tween: Tween


func _ready() -> void:
	hud_root.theme = UITheme.build()

	GameManager.sushi_changed.connect(_on_sushi_changed)
	_on_sushi_changed(GameManager.sushis)
	GameFlow.paused_changed.connect(_on_paused_changed)
	GameManager.game_over.connect(_on_game_over)

	game_over_overlay.hide()
	pause_overlay.hide()

	retry_button.pressed.connect(_on_retry_pressed)
	game_over_menu_button.pressed.connect(_on_main_menu_pressed)
	pause_button.pressed.connect(_pause)
	resume_button.pressed.connect(_resume)
	restart_button.pressed.connect(_on_restart_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	settings_menu.closed.connect(_on_settings_closed)

	_build_powerup_rows()
	_build_game_over_sushis()

	zone_banner.hide()
	zone_banner.modulate.a = 0.0
	GameManager.zone_changed.connect(_on_zone_changed)


func _on_sushi_changed(total: int) -> void:
	label.text = "%d" % total


func _build_game_over_sushis() -> void:
	var row := HBoxContainer.new()
	row.name = "SushisResultado"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE

	if sushi_icon:
		var rect := TextureRect.new()
		rect.texture = sushi_icon
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		rect.custom_minimum_size = Vector2(game_over_icon_size, game_over_icon_size)
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(rect)

	sushi_result_label = Label.new()
	sushi_result_label.name = "SushisCantidad"
	sushi_result_label.theme_type_variation = &"GameOverValue"
	sushi_result_label.text = "0"
	sushi_result_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(sushi_result_label)

	game_over_vbox.add_child(row)
	game_over_vbox.move_child(row, result_label.get_index() + 1)


func _on_game_over() -> void:
	if zone_tween and zone_tween.is_valid():
		zone_tween.kill()
	zone_banner.hide()
	pause_button.hide()

	result_label.text = "Puntos: %d" % GameManager.get_score()
	sushi_result_label.text = "%d" % GameManager.sushis
	best_label.text = "Mejor: %d" % GameManager.best_score

	if hide_markers_on_game_over:
		top_bar.hide()
		second_band.hide()

	await get_tree().create_timer(1.2).timeout
	if not is_inside_tree():
		return

	game_over_overlay.show()


func _on_retry_pressed() -> void:
	GameFlow.restart_run()


func _process(_delta: float) -> void:
	score_label.text = "%d" % GameManager.get_score()

	chef_warning.visible = (
		GameManager.chef_close
		and not GameManager.is_game_over
		and not get_tree().paused
	)

	powerup_box.visible = not get_tree().paused and not GameManager.is_game_over
	for type in powerup_rows:
		var active := GameManager.has_powerup(type)
		powerup_rows[type]["row"].visible = active
		if active:
			powerup_rows[type]["label"].text = "%d s" % ceili(GameManager.get_time_left(type))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if settings_menu.visible:
			settings_menu.close()
		elif GameFlow.is_paused():
			GameFlow.resume()
		else:
			GameFlow.pause()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if settings_menu.visible:
			settings_menu.close()
		elif GameFlow.is_paused():
			GameFlow.resume()
		elif GameManager.run_active and not GameManager.is_game_over:
			GameFlow.pause()


func _pause() -> void:
	GameFlow.pause()


func _resume() -> void:
	GameFlow.resume()


func _on_paused_changed(paused: bool) -> void:
	pause_overlay.visible = paused
	if paused:
		pause_button.hide()
	elif not GameManager.is_game_over:
		pause_button.show()


func _on_restart_pressed() -> void:
	GameFlow.restart_run()


func _on_main_menu_pressed() -> void:
	GameFlow.go_to_menu()


func _on_settings_pressed() -> void:
	pause_overlay.hide()
	settings_menu.open()


func _on_settings_closed() -> void:
	if not GameManager.is_game_over:
		pause_overlay.show()


func _build_powerup_rows() -> void:
	for type in PowerUps.IDS:
		var row := PanelContainer.new()
		row.name = "Row_" + type
		row.theme_type_variation = &"PowerupRow"
		row.visible = false
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var box := HBoxContainer.new()
		box.add_theme_constant_override("separation", 14)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(box)

		box.add_child(PowerUpIcon.new(type, ICON_SIZE))

		var timer_label := Label.new()
		timer_label.theme_type_variation = &"PowerupTimerLabel"
		timer_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		timer_label.custom_minimum_size = Vector2(104, 0)
		timer_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(timer_label)

		powerup_box.add_child(row)
		powerup_rows[type] = {"row": row, "label": timer_label}


func _on_zone_changed(zone_name: String) -> void:
	if GameManager.is_game_over:
		return

	if zone_tween and zone_tween.is_valid():
		zone_tween.kill()

	zone_label.text = "¡Pirata llega a %s!" % zone_name
	zone_banner.modulate.a = 0.0
	zone_banner.show()

	zone_tween = create_tween()
	zone_tween.tween_property(zone_banner, "modulate:a", 1.0, 0.35)
	zone_tween.tween_interval(2.2)
	zone_tween.tween_property(zone_banner, "modulate:a", 0.0, 0.6)
	zone_tween.tween_callback(zone_banner.hide)
