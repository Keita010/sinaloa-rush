class_name SettingsMenu
extends Control

signal closed

@onready var master_slider: HSlider = $Center/Card/VBox/MasterSlider
@onready var music_slider: HSlider = $Center/Card/VBox/MusicSlider
@onready var sfx_slider: HSlider = $Center/Card/VBox/SfxSlider
@onready var master_value: Label = $Center/Card/VBox/MasterHeader/MasterValue
@onready var music_value: Label = $Center/Card/VBox/MusicHeader/MusicValue
@onready var sfx_value: Label = $Center/Card/VBox/SfxHeader/SfxValue
@onready var back_button: Button = $Center/Card/VBox/BackButton


func _ready() -> void:
	theme = UITheme.build()
	hide()
	master_slider.set_value_no_signal(SettingsManager.get_volume("Master"))
	music_slider.set_value_no_signal(SettingsManager.get_volume("Music"))
	sfx_slider.set_value_no_signal(SettingsManager.get_volume("SFX"))
	_update_value(master_value, master_slider.value)
	_update_value(music_value, music_slider.value)
	_update_value(sfx_value, sfx_slider.value)
	master_slider.value_changed.connect(_on_master_changed)
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	back_button.pressed.connect(close)


func _on_master_changed(value: float) -> void:
	SettingsManager.set_volume("Master", value)
	_update_value(master_value, value)


func _on_music_changed(value: float) -> void:
	SettingsManager.set_volume("Music", value)
	_update_value(music_value, value)


func _on_sfx_changed(value: float) -> void:
	SettingsManager.set_volume("SFX", value)
	_update_value(sfx_value, value)


func _update_value(label: Label, value: float) -> void:
	label.text = "%d%%" % roundi(value * 100.0)


func open() -> void:
	show()


func close() -> void:
	SettingsManager.save()
	hide()
	closed.emit()
