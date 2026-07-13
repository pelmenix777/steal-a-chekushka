extends CharacterBody2D

@onready var nav_agent = $NavigationAgent
@onready var raycast = $RayCast
@onready var detect_player = $DetectAudioPlayer

@onready var player = GL.player

# Настройки скоростей под разные ситуации
@export var SPEED_CHASE = 1400  # Максимальная скорость (видит напрямую)
@export var SPEED_HEAR = 1000   # Обычная скорость (слышит шаги / идет на звук чекушки)
@export var SPEED_PATROL = 600 # Медленная скорость (не в погоне, идет к точке звука издалека)

@export var reveal_speed_threshold: float = 2000.0 # Порог скорости для раскрытия

var current_target_pos = Vector2.ZERO
var speed = 600
var is_in_detect_area := false
var phrase_played := false

# Переменные для механики перманентного раскрытия в кустах
var is_hunting_in_stealth := false # Флаг: враг раскрыл игрока в кустах и преследует его
var lost_stealth_player_time := 0.0 # Время (в сек), когда враг потерял игрока из своей detect_area

func _ready() -> void:
	raycast.add_exception(self)
	
	# Настройки агента для плавного движения
	nav_agent.path_desired_distance = 10.0
	nav_agent.target_desired_distance = 10.0

func _physics_process(delta: float) -> void:
	if player.chekushkas_in_round < 1:
		phrase_played = false
		return
	
	
	# 2. Проверяем прямую видимость глазами (RayCast) -> Теперь функция точно есть ниже
	var can_see = check_line_of_sight()

	# Сбрасываем фразу обнаружения, если враг полностью потерял цель из виду и не преследует в кустах
	if not can_see and not is_in_detect_area:
		phrase_played = false
	
	# Воспроизведение звука обнаружения
	var clear_to_hear_normal = is_in_detect_area and not GL.player.is_crouching and GL.player.speed > 0
	if (can_see or clear_to_hear_normal or (is_in_detect_area and is_hunting_in_stealth)) and not phrase_played:
		detect_player.play()
		phrase_played = true
		
	# 4. ДЕРЕВО ПРИОРИТЕТОВ ПОВЕДЕНИЯ И ПЕРЕКЛЮЧЕНИЯ ЦЕЛЕЙ
	if can_see:
		# ПРИОРИТЕТ №1: Видит глазами напрямую
		speed = SPEED_CHASE
		nav_agent.target_position = player.global_position
		
	elif is_in_detect_area:
		# ПРИОРИТЕТ №2: Слышит обычный бег на открытой местности ИЛИ преследует раскрытого игрока в кустах
		speed = SPEED_HEAR
		nav_agent.target_position = player.global_position
		
	elif GL.last_chekushka_pos and global_position.distance_to(GL.last_chekushka_pos) > 15.0:
		# ПРИОРИТЕТ №3: Игрок вне досягаемости (или затих до раскрытия). Идем на чекушку.
		speed = SPEED_PATROL
		nav_agent.target_position = GL.last_chekushka_pos
	else:
		# Если нет ни видимости, ни шума, ни чекушек — останавливаемся
		velocity = Vector2.ZERO
		move_and_slide()
		return

	# 5. Движение к выбранной цели
	if not nav_agent.is_navigation_finished():
		var next_path_position = nav_agent.get_next_path_position()
		var direction = global_position.direction_to(next_path_position)
		velocity = direction * speed
	else:
		velocity = Vector2.ZERO
			
	var collision = move_and_collide(velocity * delta)
	
	if collision:
		var collider = collision.get_collider()
		if collider.is_in_group("Player"):
			print(collider)
			if GL.player.chekushkas_in_round >= 1:
				GL.player_catched.emit.call_deferred()
		velocity = velocity.slide(collision.get_normal())
		move_and_collide(velocity * delta)


func check_line_of_sight() -> bool:
	if not is_instance_valid(player): return false 

	raycast.target_position = raycast.to_local(player.global_position)
	raycast.force_raycast_update()
	
	if raycast.is_colliding():
		return raycast.get_collider() == player
	return false

func _on_detect_area_entered(body: Node2D) -> void:
	if body == player:
		is_in_detect_area = true

func _on_detect_area_exited(body: Node2D) -> void:
	if body == player:
		is_in_detect_area = false
