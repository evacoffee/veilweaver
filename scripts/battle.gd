extends Node2D

var player_hp = 100
var enemy_hp = 50

var player_turn = true

var current_enemy: Node2D
var enemy_sprite: AnimatedSprite2D

@onready var player_sprite: AnimatedSprite2D = $playerposition/playersprite

@onready var player_health: Label = $battlehud/playerhealth
@onready var enemy_health: Label = $battlehud/enemyhealth

@onready var attack_button: Button = $battlehud/actionpanel/attack
@onready var magic_button: Button = $battlehud/actionpanel/magic
@onready var items_button: Button = $battlehud/actionpanel/items
@onready var run_button: Button = $battlehud/actionpanel/run

func _ready():
	$battlecamera.make_current()
	
	player_sprite.play("idle_side")
	player_sprite.scale = Vector2(9, 9)
	
	attack_button.pressed.connect(_on_attack_pressed)
	
	magic_button.disabled = true
	items_button.disabled = true
	run_button.disabled = true
	
	update_health()

func set_enemy(enemy_scene: PackedScene):
	if current_enemy != null:
		current_enemy.queue_free()
		
	current_enemy = enemy_scene.instantiate()
	$enemyposition.add_child(current_enemy)
	current_enemy.position = Vector2.ZERO
	
	enemy_sprite = current_enemy.find_child("AnimatedSprite2D", true, false)
	
	if enemy_sprite != null:
		enemy_sprite.play("idle")
		enemy_sprite.scale = Vector2(5, 5)
		
	update_health()

func update_health():
	player_health.text = "HP: " + str(player_hp) + "/100"
	enemy_health.text = "HP: " + str(enemy_hp) + "/50"

func _on_attack_pressed():
	if not player_turn:
		return
		
	if current_enemy == null:
		return
		
	player_turn = false
	
	enemy_hp = max(enemy_hp - 15, 0)
	update_health()
	
	if enemy_hp <= 0:
		current_enemy.queue_free()
		current_enemy = null
		enemy_sprite = null
		return
		
	await enemy_turn()

func enemy_turn():
	if enemy_sprite != null:
		enemy_sprite.play("attack")
		
	await get_tree().create_timer(0.7).timeout
	
	if not is_instance_valid(current_enemy):
		return
		
	player_hp = max(player_hp - 10, 0)
	update_health()
	
	if enemy_sprite != null:
		enemy_sprite.play("idle")
		
	if player_hp <= 0:
		return
		
	player_turn = true
