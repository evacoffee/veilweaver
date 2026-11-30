extends Area2D

@onready var panel: Panel = $Panel
@onready var home_button: Button = $Panel/homebutton

func _ready():
	panel.hide()
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	home_button.pressed.connect(_on_home_pressed)

func _on_body_entered(body: Node2D):
	if body.is_in_group("player"):
		panel.show()

func _on_body_exited(body: Node2D):
	if body.is_in_group("player"):
		panel.hide()

func _on_home_pressed():
	get_tree().set_meta("return_to_village", true)
	get_tree().change_scene_to_file("res://scenes/village.tscn")
