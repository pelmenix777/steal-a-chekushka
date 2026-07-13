extends ScrollContainer

@onready var main_container = $"."

func toggle_cur_container(container_obj, container_name: String) -> void:
	if $".".get_meta("current_menu") == "":
		print(container_name, " ОТКРЫВАЕТСЯ")
		$".".set_meta("current_menu", container_name)
		$".".visible = true
		$".".mouse_filter = MOUSE_FILTER_STOP
		
		container_obj.mouse_filter = MOUSE_FILTER_STOP
		container_obj.visible  = true
	elif $".".get_meta("current_menu") == container_name:
		print(container_name, " ЗАКРЫВАЕТСЯ")
		$".".set_meta("current_menu", "")
		$".".visible = false
		$".".mouse_filter = MOUSE_FILTER_IGNORE
		
		container_obj.mouse_filter = MOUSE_FILTER_IGNORE
		container_obj.visible  = false
	# Третий случай: Открытие другого меню (переключение между контейнерами)
	elif $".".get_meta("current_menu") != container_name and $".".get_meta("current_menu") != "":
		print("СМЕНА МЕНЮ: Закрываем всё, открываем ", container_name)

		# Шаг 1. Скрываем и деактивируем все меню (общий сброс)
		var menus = $".".get_children()
		for menu in menus:
			menu.visible = false
			menu.mouse_filter = MOUSE_FILTER_IGNORE # Убираем фокус со всех

		# Шаг 2. Активируем только целевое меню (container_obj)
		if container_obj is Node: # Проверка, что это действительно узел
			container_obj.visible = true
			container_obj.mouse_filter = MOUSE_FILTER_STOP # Даем фокус на новое меню
			$".".set_meta("current_menu", container_name)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
