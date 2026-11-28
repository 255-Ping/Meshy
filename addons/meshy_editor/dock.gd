@tool
extends Control

func _ready():
	var btn := Button.new()
	btn.text = "Meshy Core Available"
	add_child(btn)