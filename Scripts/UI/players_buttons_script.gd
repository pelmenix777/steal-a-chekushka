extends Control

func _on_pickup_button_pressed() -> void:
	if GL.player != null:
		GL.player.pickup_chekushka()
		GL.player.escape_to_clicker()
