class_name CoinsUI
extends CanvasLayer

@onready var _label := $MarginContainer/HBoxContainer/Label as Label


func _ready() -> void:
	GameManager.coins_changed.connect(_on_coins_changed)
	_label.text = str(GameManager.coins)


func _on_coins_changed(new_amount: int) -> void:
	if _label:
		_label.text = str(new_amount)
