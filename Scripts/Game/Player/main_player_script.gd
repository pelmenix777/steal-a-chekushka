extends CharacterBody2D

@export var max_rotation_angle: float = 10.0  # Максимальный угол наклона в градусах
@export var rotation_speed: float = 12.0      # Скорость покачивания
var rotation_time: float = 0.0

@onready var clicker_scene = "res://Scenes/Game/clicker_scene.tscn"
@onready var clicker_button = $Button
@onready var sprite: AnimatedSprite2D = $AnimatedSprite

@onready var clank_player: AudioStreamPlayer2D = $ClankAudioPlayer
@onready var scream_player: AudioStreamPlayer2D = $ScreamAudioPlayer
@onready var voznya_player: AudioStreamPlayer2D = $VoznyaAudioPlayer
@onready var ez_bridge_player: AudioStreamPlayer2D = $EzBridgeAudioPlayer

# Текущая скорость персонажа
var speed := 2000.0:
	set(new_val):
		speed = new_val
		# Автоматически обновляем состояния в зависимости от скорости
		is_crouching = (speed == 800.0)
var is_crouching := false
var can_move := true
var can_crouch := true

var can_escape := false
var chekushkas_in_round := 0
var cur_chekushka: Area2D = null
var is_catched := false


func _ready() -> void:
	GL.player = self
	GL.player_catched.connect(_on_catched)
	print(GL.animaitions)
	sprite.play(GL.animaitions["click"]["equipped"].trim_suffix("_anim") + "_idle")
	
	var current_scene = get_tree().current_scene
	if not current_scene:
		return # Защита на случай, если сцена еще не успела полностью инициализироваться
	var current_scene_path = current_scene.scene_file_path
	var levels_folder = "res://Scenes/Game/StealingShops/"
		
	# 1. Проверка на папку с уровнями краж
	if current_scene_path.begins_with(levels_folder):
		print("ВОЗНЯ ВОЗНЯНСКАЯ")
		# ВАЖНО: Уберите OS.delay_msec(100), он буквально замораживает весь процесс игры, 
		# включая аудиопоток и анимации, что ломает старт сцены.
		sprite.play("voznya_anim")
		voznya_player.play()
	elif current_scene_path == clicker_scene: 
		can_move = false
		clicker_button.disabled = false
		if GL.success_escape:
			sprite.play('ez_bridge_anim')
			ez_bridge_player.play()
			GL.success_escape = false
	else:
		can_move = false


func _physics_process(delta: float) -> void:
	if !can_move:
		return
	
	var direction = Input.get_vector("A", "D", "W", "S")
	var target_velocity = direction * speed
	velocity = target_velocity
	var collision = move_and_collide(velocity * delta)
	
	if collision:
		var collider = collision.get_collider()
		if collider.is_in_group("Enemies"):
			print(collider)
			if chekushkas_in_round >= 1:
				GL.player_catched.emit.call_deferred()
		velocity = velocity.slide(collision.get_normal())
		move_and_collide(velocity * delta)
	
	if is_crouching: max_rotation_angle = 5.0
	else: max_rotation_angle = 10.0
	
	if velocity.length() > 0.0:
		# Накапливаем время, пока персонаж движется
		rotation_time += delta * rotation_speed
		
		# Вычисляем угол с помощью синуса (-1 до 1) и переводим в радианы
		var target_angle = sin(rotation_time) * deg_to_rad(max_rotation_angle)
		
		# Плавно применяем поворот к спрайту
		sprite.rotation = target_angle
	else:
		# Если персонаж остановился, плавно возвращаем его в исходное положение (0)
		sprite.rotation = move_toward(sprite.rotation, 0.0, delta * rotation_speed * 0.5)
		rotation_time = 0.0 # Сбрасываем время таймера

func _on_catched() -> void:
	if is_catched:
		return
	is_catched = true
	chekushkas_in_round = 0
	can_move = false
	# Создаем твин
	var tween = create_tween()

	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	sprite.play("scream_anim")
	scream_player.play()
	tween.tween_property(sprite, "skew", deg_to_rad(65), 2)
	tween.tween_callback(death_tween_finished)

func death_tween_finished() -> void:
	get_tree().change_scene_to_file(clicker_scene)
	is_catched = false
	can_move = true

func pickup_chekushka() -> void:
	if cur_chekushka != null:
		cur_chekushka.collect()
		clank_player.play()
		GL.last_chekushka_pos = global_position
		cur_chekushka = null

func escape_to_clicker() -> void:
	if can_escape:
		GL.chekushkas += chekushkas_in_round
		GL.success_escape = true
		chekushkas_in_round = 0
		get_tree().change_scene_to_file("res://Scenes/Game/clicker_scene.tscn")
		# display_success()
		#print("ИГОР ВЫНЕС %s ЧЕКУНЦОВ" % str(chekushkas_in_round))
		#sprite.play('ez_bridge_anim')
		#ez_bridge_player.play()
		


func _on_click_button_pressed() -> void:
	sprite.stop()
	sprite.play(GL.animaitions["click"]["equipped"])
	
	match GL.animaitions["click"]["equipped"]:
		"scream_anim": $ClickSoundComponent/ScreamClickAudioPlayer.play(); print("krik")
		"bem_bem_bem_anim": $ClickSoundComponent/BemBemBemClickAudioPlayer.play(); print("bembembem")
		"am_am_anim": $ClickSoundComponent/AmAmClickAudioPlayer.play(); print("amamam")
		_: $ClickSoundComponent/ScreamClickAudioPlayer.play(); print("neizvestno")


func _on_sprite_animation_finished() -> void:
	sprite.play(GL.animaitions["click"]["equipped"].trim_suffix("_anim") + "_idle")
