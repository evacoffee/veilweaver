extends Area2D

@onready var promt: Label = $promt

var player_nearby: bool = false

func _ready():
	promt.hide()
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(_delta):
	if player_nearby and Input.is_action_just_pressed("interact"):
		toggle_workbench()

func _on_body_entered(body: Node2D):
	if body.is_in_group("player"):
		player_nearby = true
		promt.show()

func _on_body_exited(body: Node2D):
	if body.is_in_group("player"):
		player_nearby = false
		promt.hide()
		
		var hud = get_tree().get_first_node_in_group("hud")
		if hud:
			hud.close_workshop()

func toggle_workbench():
	var hud = get_tree().get_first_node_in_group("hud")
	
	if hud == null:
		push_error("Could not find HUD!")
		return
		
	if hud.workshop.visible:
		hud.close_workshop()
	else:
		hud.open_workshop()
