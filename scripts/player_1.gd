extends CharacterBody2D

signal stats_changed(current_health, max_health, current_mana, max_mana)

const SPEED = 250.0
const DASH_SPEED = 400.0
const DASH_DURATION = 0.18
const DASH_COOLDOWN = 0.6

@onready var sprite = $AnimatedSprite2D

@export_group("Spells")

var spell_scenes: Dictionary = {
	"fire": preload("res://scenes/spells/fireball.tscn"),
	"earth": preload("res://scenes/spells/earth.tscn"),
	"ice": preload("res://scenes/spells/ice.tscn"),
	"wind": preload("res://scenes/spells/wind.tscn"),
	"black_hole": preload("res://scenes/spells/black_hole.tscn"),
	"meteorite": preload("res://scenes/spells/meteorite.tscn")
}

var spell_spawn_distance: float = 35.0
var selected_spell: String = "fire"

var is_dashing = false
var dash_timer = 0.0
var dash_cooldown = 0.0
var dash_direction = Vector2.ZERO

var is_dead = false

var can_cast_spells = true
var is_in_combat = false
var nearby_enemy: Node2D = null

var max_health = 100
var current_health = 100

var current_mana = 100
var max_mana = 100

@export_group("Mana Regeneration")
@export var mana_regen_rate: float = 2.0
var mana_regen_timer: float = 0.0

var facing = "_front"

func _ready() -> void:
	var cat = get_tree().get_first_node_in_group("cat")
	
	if cat:
		add_collision_exception_with(cat)
		
	move_to_village_spawn()
	
	stats_changed.emit(current_health, max_health, current_mana, max_mana)

func move_to_village_spawn():
	var main = get_tree().current_scene
	
	if main == null:
		return
	
	var spawn = main.get_node_or_null("playerspawn")
	
	if spawn:
		global_position = spawn.global_position

func _physics_process(delta):
	if is_dead:
		velocity = Vector2.ZERO
		return
	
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
	
	regenerate_mana(delta)
	
	check_nearby_enemies()
	update_animation(direction)

# -------------------
# ehalth
# -------------------
func take_damage(amount: int):
	if is_dead:
		return
		
	
	current_health = clampi(current_health - amount, 0, max_health)
	
	update_stats()
	
	if current_health <= 0:
		die()

func die():
	if is_dead:
		return
		
	is_dead = true
	velocity = Vector2.ZERO
	can_cast_spells = false
	
	await get_tree().create_timer(1.5).timeout
	
	var main = get_tree().current_scene
	var level_root = main.get_node_or_null("levelroot")
	
	if level_root == null:
		push_error("Could not find levelroot!")
		return
		
	var old_level = level_root.get_child(0)
	var old_transform = old_level.transform
	
	if old_level.name.to_lower().contains("forest"):
		lose_random_mushrooms(5)
	
	var village_scene = preload("res://scenes/village.tscn")
	var new_village = village_scene.instantiate()
	new_village.transform = old_transform
	
	for child in level_root.get_children():
		child.queue_free()
		
	level_root.add_child(new_village)
	
	await get_tree().process_frame
	
	var spawn = main.get_node_or_null("playerspawn")
	
	if spawn:
		global_position = spawn.global_position
		print("Respawned at: ", global_position)
	else:
		push_error("Could not find playerspawn in main!")
		
	current_health = max_health
	current_mana = max_mana
	is_dead = false
	can_cast_spells = true
	is_in_combat = false
	nearby_enemy = null
	velocity = Vector2.ZERO
	
	update_stats()


func lose_random_mushrooms(amount: int = 5):
	var available_mushrooms: Array = []
	
	for mushroom_type in MushroomManager.inventory.keys():
		var counts = MushroomManager.inventory[mushroom_type]
		
		for rarity in ["common", "rare"]:
			var count = int(counts.get(rarity, 0))
			
			for i in range(count):
				available_mushrooms.append({"type": mushroom_type, "rarity": rarity})
				
	var lost = mini(amount, available_mushrooms.size())
	
	for i in range(lost):
		var random_index = randi_range(0, available_mushrooms.size() - 1)
		var mushroom = available_mushrooms[random_index]
		
		var mushroom_type = mushroom["type"]
		var rarity = mushroom["rarity"]
		
		MushroomManager.inventory[mushroom_type][rarity] -= 1
		
		available_mushrooms.remove_at(random_index)
		
	MushroomManager.inventory_changed.emit()
	MushroomManager.save_data()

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

func regenerate_mana(delta: float):
	if current_mana >= max_mana:
		return
	
	mana_regen_timer += delta
	
	if mana_regen_timer >= 1.0:
		mana_regen_timer -= 1.0
		restore_mana(int(mana_regen_rate))

# -------------------
# hud ups
# -------------------
func update_stats():
	stats_changed.emit(current_health, max_health, current_mana, max_mana)

# -------------------
# spell casting
# -------------------
func cast_spell():
	if is_dead or not can_cast_spells:
		return
		
	if not spell_scenes.has(selected_spell):
		print("Spell scene not found: ", selected_spell)
		return
		
	var spell_data = SpellManager.get_spell_data(selected_spell)
	
	if spell_data.is_empty():
		return
		
	var mana_cost = int(spell_data.get("mana", 10))
	
	if not use_mana(mana_cost):
		print("Not enough mana!")
		return
		
	var spell_scene: PackedScene = spell_scenes[selected_spell]
	var spell = spell_scene.instantiate()
	
	var direction = get_facing_direction()
	
	get_tree().current_scene.add_child(spell)
	
	spell.global_position = global_position + direction * spell_spawn_distance
	
	if spell.has_method("set_direction"):
		spell.set_direction(direction)

func get_facing_direction() -> Vector2:
	match facing:
		"_front":
			return Vector2.DOWN
		"_back":
			return Vector2.UP
		"_side":
			if sprite.flip_h:
				return Vector2.LEFT
			else:
				return Vector2.RIGHT
				
	return Vector2.DOWN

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

#----
#inout
#---------
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("cast_spell"):
		cast_spell()

#------------
#talking tree thingy 
#---------------
func return_to_village():
	var main = get_tree().current_scene
	var level_root = main.get_node_or_null("levelroot")
	
	if level_root == null:
		push_error("could not find levelroot")
		return
		
	if level_root.get_child_count() == 0:
		push_error(";evelroot has no current level")
		return
		
	var old_level = level_root.get_child(0)
	var old_transform = old_level.transform
	
	var village_scene = preload("res://scenes/village.tscn")
	var new_village = village_scene.instantiate()
	new_village.transform = old_transform
	
	for child in level_root.get_children():
		level_root.remove_child(child)
		child.queue_free()
		
	level_root.add_child(new_village)
	
	await get_tree().process_frame
	
	move_to_village_spawn()
	
	velocity = Vector2.ZERO
	is_in_combat = false
	nearby_enemy = null
