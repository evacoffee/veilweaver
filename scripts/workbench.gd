extends Area2D

@onready var promt: Label = $promt

var player_nearby: bool = false
var workbench_open: bool = false

# Called when the node enters the scene tree for the first time.
func _ready():
	promt.hide()
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	if player_nearby and Input.is_action_just_pressed("interact"):
		open_workbench()

func _on_body_entered(body: Node2D):
	if body.is_in_group("player"):
		player_nearby = true
		promt.show()

func _on_body_exited(body: Node2D):
	if body.is_in_group("player"):
		player_nearby = false
		promt.hide()

func open_workbench():
	if workbench_open:
		return
	
	workbench_open = true
	print("workbench opens")
