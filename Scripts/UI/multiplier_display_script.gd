extends Control

@onready var click_label = $ClickIcon/ClickMultLabel
@onready var passive_label = $PassiveIcon/PassiveMultLabel
@onready var offline_label = $OfflineMultLabel

func _ready() -> void:
	click_label.text = str("%s$" % GL.multipliers["click"][0])
	passive_label.text = str("%s$/сек" % GL.multipliers["passive"][0])
	offline_label.text = str("%s$/мин" % GL.multipliers["offline"][0])

func _process(_delta: float) -> void:
	click_label.text = str("%s$" % GL.multipliers["click"][0])
	passive_label.text = str("%s$/сек" % GL.multipliers["passive"][0])
	offline_label.text = str("%s$/мин" % GL.multipliers["offline"][0])
