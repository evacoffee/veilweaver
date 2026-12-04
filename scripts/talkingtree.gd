extends Area2D

@onready var panel: Panel = $Panel
@onready var home_button: Button = $Panel/homebutton

var player: Node2D = null
var transitioning = false

func _ready():
	panel.hide()
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	home_button.pressed.connect(_on_home_pressed)

func _on_body_entered(body: Node2D):
	if body.is_in_group("player"):
		player = body
		panel.show()

func _on_body_exited(body: Node2D):
	if body == player:
		player = null
		panel.hide()

func _on_home_pressed():
	if transitioning or not is_instance_valid(player):
		return
		
	transitioning = true
	
	if player.has_method("return_to_village"):
		player.return_to_village()
	else:
		push_error("player does not have return_to_village()!")
