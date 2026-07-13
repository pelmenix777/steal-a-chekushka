extends Control

@onready var counter = $counter

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	counter.text = str(GL.player_money_component.clicks, "/", GL.energy["limit"][0])


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	counter.text = str(GL.player_money_component.clicks, "/", GL.energy["limit"][0])
	if GL.player_money_component.clicks > GL.energy["limit"][0]:
		counter.modulate = Color.ORANGE_RED
	else: counter.modulate = Color.WHITE
