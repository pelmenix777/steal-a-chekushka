extends Control

@onready var counter_label = $CounterLabel

func _ready() -> void:
	counter_label.text = str(GLOB.MONEY,"$")
	
	GLOB.money_passive_tick.connect(_on_passive_income)

func _process(_delta: float) -> void:
	counter_label.text = str(GLOB.MONEY,"$")

func _on_passive_income() -> void:
	pass
