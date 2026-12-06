extends Area2D

@onready var prompt: Label = $prompt

var player_nearby: bool = false

func _ready():
	prompt.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(_delta):
	if player_nearby and Input.is_action_just_pressed("interact"):
		open_instructions()

func _on_body_entered(body: Node2D):
	if body.is_in_group("player"):
		player_nearby = true
		prompt.show()

func _on_body_exited(body: Node2D):
	if body.is_in_group("player"):
		player_nearby = false
		prompt.hide()

func open_instructions():
	var hud = get_tree().get_first_node_in_group("hud")
	
	if hud == null:
		push_error("Could not find HUD!")
		return
		
	hud.open_instructions()
