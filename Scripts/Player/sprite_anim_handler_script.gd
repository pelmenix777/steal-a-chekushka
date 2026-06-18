extends AnimatedSprite2D

@onready var sprite = $"."

func _ready() -> void:
	GLOB.money_passive_tick.connect(_on_passive_tick)


func _on_passive_tick() -> void:
	pass
