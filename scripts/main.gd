extends Control

func _ready() -> void:
	var menu = preload("res://scenes/menu_inicial.tscn").instantiate()
	add_child(menu)
