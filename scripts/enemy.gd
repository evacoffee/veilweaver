extends CharacterBody2D

@export_group("Movement")
@export var speed: float = 65.0
@export var detection_range: float = 180.0
@export var wander_radius: float = 100.0

@export_group("Combat")
@export var max_health: int = 50
@export var damage: int = 10
@export var attack_range: float = 45.0
@export var attack_cooldown: float = 1.5
@export var attack_windup: float = 0.35

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_bar: ProgressBar = $healthbar

var current_health: int
var player: Node2D
var starting_position: Vector2
var wander_target: Vector2

var facing: String = "_down"
var is_chasing: bool = false
var is_attacking: bool = false
var is_dead: bool = false

var attack_timer: float = 0.0

func _ready():
	current_health = max_health
	
	health_bar.max_value = max_health
	health_bar.value = current_health
	
	player = get_tree().get_first_node_in_group("player")
	
	starting_position = global_position
	wander_target = starting_position
	
	sprite.play("idle_down")

func _physics_process(_delta):
	if is_dead:
		return
	
	if player == null or not is_instance_valid(player):
		player.get_tree().get_first_node_in_group("player")
	
	attack_timer = maxf(0.0, attack_timer - _delta)
	
	if is_attacking:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	
	if player != null:
		var distance = global_position.distance_to(player.global_position)
		
		if distance <= attack_range and attack_timer <= 0.0:
			start_attack()
			return
			
		is_chasing = distance <= detection_range
		
	var direction = Vector2.ZERO
	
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
func update_facing(direction: Vector2):
	if abs(direction.x) > abs(direction.y):
		facing = "_left"
		sprite.flip_h = direction.x > 0
		
	elif direction.y < 0:
		facing = "_up"
		sprite.flip_h = false
		
	else:
		facing = "_down"
		sprite.flip_h = false

func update_animation(direction: Vector2):
	if direction.length() < 0.1:
		sprite.play("idle" + facing)
		return
		
	update_facing(direction)
	sprite.play("walk" + facing)

func start_attack():
	if is_attacking or is_dead:
		return
		
	is_attacking = true
	attack_timer = attack_cooldown
	velocity = Vector2.ZERO
	
	if player == null or not is_instance_valid(player):
		is_attacking = false
		return
		
	update_facing(player.global_position - global_position)
	
	var attack_animation = "attack" + facing
	
	if not sprite.sprite_frames.has_animation(attack_animation):
		push_warning(name + " is missing animation: " + attack_animation)
		is_attacking = false
		return
		
	sprite.play(attack_animation)
	
	await get_tree().create_timer(attack_windup).timeout
	
	if is_dead:
		return
		
	if player != null and is_instance_valid(player):
		var distance = global_position.distance_to(player.global_position)
		
		if distance <= attack_range + 20.0:
			if player.has_method("take_damage"):
				player.take_damage(damage)
				print(name, " dealt ", damage, " damage!")
				
	await sprite.animation_finished
	
	if is_dead:
		return
		
	is_attacking = false

func take_damage(amount: int, source_position: Vector2 = Vector2.ZERO):
	if is_dead:
		return
		
	current_health = maxi(0, current_health - amount)
	
	health_bar.value = current_health
	
	if source_position != Vector2.ZERO:
		update_facing(source_position - global_position)
		
	if current_health <= 0:
		die()

func die():
	if is_dead:
		return
		
	is_dead = true
	is_attacking = false
	
	velocity = Vector2.ZERO
	
	sprite.play("death" + facing)
	
	await sprite.animation_finished
	
	queue_free()
