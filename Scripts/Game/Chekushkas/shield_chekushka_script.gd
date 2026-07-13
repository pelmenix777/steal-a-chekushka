extends Chekushka

# ОБЯЗАТЕЛЬНО ДОБАВИТЬ ОТКЛЮЧЕНИЕ КОЛЛИЗИИ С ФОГАМИ ЧТОБЫ ОНИ НЕ ЗАЖИМАЛИ КОГДА ИГРОК НЕУЯЗВИМ
func handle_press() -> void:
	var had_crouched = GL.player.is_crouching
	GL.player.can_crouch = false
	GL.player.rotation_speed = 4.0
	GL.player.speed = 400

	# Выключаем 3-й слой коллизии у игрока
	GL.player.set_collision_mask_value(3, false)

	await get_tree().create_timer(7.5).timeout

	GL.player.can_crouch = true
	GL.player.speed = 2000 if had_crouched == false else 800
	GL.player.rotation_speed = 12.0

	# Включаем 3-й слой коллизии обратно
	GL.player.set_collision_mask_value(3, true)

func _ready() -> void:
	GL.owned_chekushkas[self.display_name] = self
