extends Control

# Названия ваших Input Actions из настроек проекта
@export var action_left: String = "A"
@export var action_right: String = "D"
@export var action_up: String = "W"
@export var action_down: String = "S"

# Ссылки на все кнопки (убедитесь, что имена в сцене совпадают)
@onready var bt_up: TouchScreenButton = $Up
@onready var bt_down: TouchScreenButton = $Down
@onready var bt_left: TouchScreenButton = $Left
@onready var bt_right: TouchScreenButton = $Right

@onready var bt_up_left: TouchScreenButton = $UpLeft
@onready var bt_up_right: TouchScreenButton = $UpRight
@onready var bt_down_left: TouchScreenButton = $DownLeft
@onready var bt_down_right: TouchScreenButton = $DownRight

@onready var bt_center: TouchScreenButton = $Center

func _ready() -> void:
	# Полностью очищаем поле Action у диагоналей, чтобы движок не спамил им
	bt_up_left.action = ""
	bt_up_right.action = ""
	bt_down_left.action = ""
	bt_down_right.action = ""

func _process(_delta: float) -> void:
	# Каждый кадр проверяем, зажата ли какая-то из кнопок физически
	var is_l = bt_left.is_pressed() or bt_up_left.is_pressed() or bt_down_left.is_pressed()
	var is_r = bt_right.is_pressed() or bt_up_right.is_pressed() or bt_down_right.is_pressed()
	var is_u = bt_up.is_pressed() or bt_up_left.is_pressed() or bt_up_right.is_pressed()
	var is_d = bt_down.is_pressed() or bt_down_left.is_pressed() or bt_down_right.is_pressed()
	
	# Принудительно выставляем состояние для Input Map
	_set_action_state(action_left, is_l)
	_set_action_state(action_right, is_r)
	_set_action_state(action_up, is_u)
	_set_action_state(action_down, is_d)

func _set_action_state(action: String, pressed: bool) -> void:
	if pressed:
		if not Input.is_action_pressed(action):
			Input.action_press(action)
	else:
		if Input.is_action_pressed(action):
			Input.action_release(action)

# При выходе со сцены сбрасываем всё, чтобы персонаж не бежал вечно
func _exit_tree() -> void:
	Input.action_release(action_left)
	Input.action_release(action_right)
	Input.action_release(action_up)
	Input.action_release(action_down)


func _on_center_pressed() -> void:
	# Если сейчас персонаж присел (скорость 800) — включаем бег (2000)
	if GL.player.is_crouching == true:
		GL.player.speed = 2000
		
	# Если персонаж НЕ присел (скорость 2000) — сажаем его (800)
	else:
		GL.player.speed = 800

	# Вывод в консоль для проверки работы сеттера из Автолода
	print("Итоговая скорость: ", GL.player.speed)
	print("Статус приседания: ", GL.player.is_crouching)
