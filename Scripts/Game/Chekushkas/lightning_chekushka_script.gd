extends Chekushka

@export var SpeedOnBoost = 3200

func handle_press() -> void:
	var had_crouched = GL.player.is_crouching
	GL.player.can_crouch = false
	GL.player.speed = SpeedOnBoost
	await get_tree().create_timer(5.0).timeout
	GL.player.can_crouch = true
	GL.player.speed = 2000 if had_crouched == false else 800

func _ready() -> void:
	GL.owned_chekushkas[self.display_name] = self
