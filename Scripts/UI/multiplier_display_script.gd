extends Control

@onready var click_label = $ClickMultiplierLabel
@onready var passive_label = $PassiveMultiplierLabel

func _ready() -> void:
	click_label.text = str("доход за клик - %s$" % GLOB.MULTIPLIER["CLICK"])
	passive_label.text = str("пассивный доход - %s$/сек" % GLOB.MULTIPLIER["PASSIVE"])

func _process(_delta: float) -> void:
	click_label.text = str("доход за клик - %s$" % GLOB.MULTIPLIER["CLICK"])
	passive_label.text = str("пассивный доход - %s$/сек" % GLOB.MULTIPLIER["PASSIVE"])
