extends Area2D

func _on_body_entered(body: Node2D) -> void:
	# Если вошел игрок, записываем этот предмет в его переменную
	if body.is_in_group("Player"):
		body.cur_chekushka = self

func _on_body_exited(body: Node2D) -> void:
	# Если игрок отошел, очищаем его переменную (только если там был этот же предмет)
	if body.is_in_group("Player") and body.cur_chekushka == self:
		body.cur_chekushka = null

func collect() -> void:
	GL.player.chekushkas_in_round += 1
	queue_free()
