extends Area2D


func _on_escape_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		GL.player.can_escape = true

func _on_escape_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		GL.player.can_escape = false
