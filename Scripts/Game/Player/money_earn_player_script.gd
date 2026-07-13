extends Node

@onready var money_player: AudioStreamPlayer = $MoneyAudioPlayer
@onready var sprite = $"../AnimatedSprite"
@onready var button = $"../Button"

@onready var clicker_scene_path = "res://Scenes/Game/clicker_scene.tscn"
var passive_timer: Timer
var clicks = 0

func _ready() -> void:
	# Создаем безопасный таймер вместо Thread
	passive_timer = Timer.new()
	passive_timer.wait_time = 1.0
	passive_timer.autostart = true
	passive_timer.timeout.connect(_on_passive_ticked)
	add_child(passive_timer)
	
	GL.data_loaded.connect(_on_data_loaded)

func _on_click_button_pressed() -> void:
	if clicks < GL.energy["limit"][0]:
		GL.money += GL.multipliers["click"][0]
		clicks += 1
	else:
		sprite.modulate = Color.RED
		button.disabled = true
		await get_tree().create_timer(GL.energy["timeout"]).timeout
		button.disabled = false
		clicks = 0
		sprite.modulate = Color.WHITE
		GL.energy["timeout"] += 0.25
	
func _on_passive_ticked() -> void:
	# Проверяем, что игрок и его родитель существуют перед обращением
	if GL.player and GL.player.get_parent():
		if GL.player.get_parent().scene_file_path == clicker_scene_path:
			if GL.multipliers["passive"][0] >= 1:
				GL.money += GL.multipliers["passive"][0]
				money_player.play()
				GL.passive_ticked.emit.call_deferred()

func _on_data_loaded() -> void:
	if GL.multipliers["offline"][0] >= 1:
		GL.money += floori((Time.get_unix_time_from_system() - GL.logout_time) / 60)
