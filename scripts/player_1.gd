extends CharacterBody2D

signal stats_changed(current_health, max_health, current_mana, max_mana)

const SPEED = 250.0
const DASH_SPEED = 400.0
const DASH_DURATION = 0.18
const DASH_COOLDOWN = 0.6

@onready var sprite = $AnimatedSprite2D

var is_dashing = false
var dash_timer = 0.0
var dash_cooldown = 0.0
var dash_direction = Vector2.ZERO

var can_cast_spells = true
var is_in_combat = false
var nearby_enemy: Node2D = null

var max_health = 100
var current_health = 100

var current_mana = 50
var max_mana = 50

var facing = "_front"

func _ready() -> void:
	var cat = get_tree().get_first_node_in_group("cat")
	
	if cat:
		add_collision_exception_with(cat)
		
	stats_changed.emit(current_health, max_health, current_mana, max_mana)

func _physics_process(delta):
	var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	
	if Input.is_action_just_pressed("dash"):
		if not is_dashing and dash_cooldown <= 0.0:
			if direction != Vector2.ZERO:
				is_dashing = true
				dash_timer = DASH_DURATION
				dash_cooldown = DASH_COOLDOWN
				dash_direction = direction
				
	if is_dashing:
		dash_timer -= delta
		velocity = dash_direction * DASH_SPEED
		
		if dash_timer <= 0.0:
			is_dashing = false
	else:
		velocity = direction * SPEED
		
	move_and_slide()
	
	check_nearby_enemies()
	update_animation(direction)

# -------------------
# ehalth
# -------------------
func take_damage(amount: int):
	current_health = clampi(current_health - amount, 0, max_health)
	
	update_stats()
	
	if current_health <= 0:
		die()

func die():
	print("Player defeated!")

# -------------------
# mana
# -------------------
func use_mana(amount: int) -> bool:
	if current_mana < amount:
		return false
		
	current_mana -= amount
	update_stats()
	
	return true

func restore_mana(amount: int):
	current_mana = clampi(current_mana + amount, 0, max_mana)
	update_stats()

# -------------------
# hud ups
# -------------------
func update_stats():
	stats_changed.emit(current_health, max_health, current_mana, max_mana)

# -------------------
# enemy seeing
# -------------------
func check_nearby_enemies():
	nearby_enemy = null
	
	var closest_distance = 150.0
	
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue
			
		var distance = global_position.distance_to(enemy.global_position)
		
		if distance < closest_distance:
			closest_distance = distance
			nearby_enemy = enemy
			
	is_in_combat = nearby_enemy != null

# -------------------
# anamtiosn
# -------------------
func update_animation(direction):
	if direction.x < 0:
		facing = "_side"
		sprite.flip_h = true
	elif direction.x > 0:
		facing = "_side"
		sprite.flip_h = false
	elif direction.y < 0:
		facing = "_back"
	elif direction.y > 0:
		facing = "_front"
		
	var animation_name = ""
	
	if is_dashing:
		animation_name = "dash"
	elif direction != Vector2.ZERO:
		animation_name = "run"
	else:
		animation_name = "idle"
		
	sprite.play(animation_name + facing)
