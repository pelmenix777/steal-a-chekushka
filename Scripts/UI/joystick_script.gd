extends VirtualJoystick


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_tapped() -> void:
	if GL.player.can_crouch == true:
		GL.speed = 800 if GL.player.is_crouching else 2000
