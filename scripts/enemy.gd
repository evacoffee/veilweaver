extends CharacterBody2D

@export_group("Movement")
@export var speed: float = 65.0
@export var detection_range: float = 180.0
@export var wander_radius: float = 100.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var player: Node2D
var starting_position: Vector2
var wander_target: Vector2
var facing: String = "_down"
var is_chasing: bool = false

func _ready():
	player = get_tree().get_first_node_in_group("player")
	
	starting_position = global_position
	wander_target = starting_position
	
	randomize()
	sprite.play("idle_down")

func _physics_process(_delta):
	if player == null:
		player.get_tree().get_first_node_in_group("player")
	
	var direction = Vector2.ZERO
	
	if player != null:
		var distance = global_position.distance_to(player.global_position)
		
		if distance <= detection_range:
			is_chasing = true
		else:
			is_chasing = false
	
	if is_chasing and player != null:
		direction = global_position.direction_to(player.global_position)
	else:
		direction = wander()
	
	velocity = direction * speed
	move_and_slide()
	update_animation(direction)

#-----------------
#wander
#-----------------
func wander() -> Vector2:
	if global_position.distance_to(wander_target) < 8.0:
		var random_offset = Vector2(
			randf_range(-wander_radius, wander_radius),
			randf_range(-wander_radius, wander_radius)
		)
		wander_target = starting_position + random_offset
		
	return global_position.direction_to(wander_target)

#-------------------------
#aniamtions updating
#----------------
func update_animation(direction: Vector2):
	if direction.length() < 0.1:
		sprite.play("idle" + facing)
		return
		
	if abs(direction.x) > abs(direction.y):
		facing = "_left"
		sprite.flip_h = direction.x > 0
		
	elif direction.y < 0:
		facing = "_up"
		sprite.flip_h = false
		
	else:
		facing = "_down"
		sprite.flip_h = false
		
	sprite.play("walk" + facing)
