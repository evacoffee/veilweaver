extends Area2D

@export_group("Spell Stats")
@export var spell_id: String = "fire"
@export var animation_name: String = "fireball"
@export var damage: int = 25
@export var mana_cost: int = 10
@export var speed: float = 350.0
@export var max_distance: float = 500.0

@export_group("Special Stats")

@export var burn_damage: int = 0
@export var burn_duration: float = 0.0

@export var knockback_strength: float = 0.0

@export var slow_amount: float = 0.0
@export var slow_duration: float = 0.0

@export var push_strength: float = 0.0

@export var pull_strength: float = 0.0
@export var pull_radius: float = 0.0
@export var black_hole_duration: float = 0.0

@export var explosion_radius: float = 0.0
@export var impact_radius: float = 0.0

@export_group("Behavior")
@export var is_projectile: bool = true

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var direction: Vector2 = Vector2.RIGHT
var distance_traveled: float = 0.0

func _ready():
	if sprite.sprite_frames.has_animation(animation_name):
		sprite.play(animation_name)
		
	body_entered.connect(_on_body_entered)

func set_direction(new_direction: Vector2):
	direction = new_direction.normalized()
	rotation = direction.angle()

func _physics_process(delta):
	if not is_projectile:
		return
		
	var movement = direction * speed * delta
	global_position += movement
	distance_traveled += movement.length()
	
	if distance_traveled >= max_distance:
		queue_free()

func _on_body_entered(body: Node2D):
	if not body.is_in_group("enemies"):
		return
		
	if body.has_method("take_damage"):
		body.take_damage(damage, global_position)
		
	queue_free()
