extends Node2D

@export_group("Enemies")
@export var enemy_scenes: Array[PackedScene] = []

@export_group("Random Encounters")
@export_range(0.0, 1.0) var encounter_chance: float = 0.04
@export var steps_between_checks: int = 8

@export_group("Mushrooms")
@export var mushroom_scene: PackedScene
@export var mushroom_count: int = 15

@onready var ground: TileMapLayer = $forest
@onready var hud = get_node("../../hud")

var night_modulate: CanvasModulate
var original_night_color: Color

var pending_enemy_scene: PackedScene
const BATTLE_SCENE = preload("res://scenes/battle.tscn")

var grass_cells: Array[Vector2i] = []

var player: Node2D
var steps_since_check: int = 0
var encounter_active: bool = false

func _ready():
	randomize()
	
	player = get_tree().get_first_node_in_group("player")
	hud.encounter_continue.connect(_on_encounter_continue)
	
	var darkness_nodes = get_tree().get_nodes_in_group("night_darkness")
	
	if not darkness_nodes.is_empty():
		night_modulate = darkness_nodes[0]
		original_night_color = night_modulate.color
	
	find_grass_tiles()
	spawn_mushrooms()

func find_grass_tiles():
	grass_cells.clear()
	
	for cell in ground.get_used_cells():
		var tile_data = ground.get_cell_tile_data(cell)
		
		if tile_data == null:
			continue
			
		if bool(tile_data.get_custom_data("spawnable")):
			grass_cells.append(cell)
			
	print("spawnable grass tiles found: ", grass_cells.size())

func get_random_enemy() -> PackedScene:
	if enemy_scenes.is_empty():
		push_warning("No enemy scenes assigned!")
		return null
		
	return enemy_scenes.pick_random()

func check_for_encounter():
	if encounter_active:
		return
		
	if enemy_scenes.is_empty():
		return
		
	if randf() < encounter_chance:
		encounter_active = true
		
		var selected_enemy = get_random_enemy()
		
		if selected_enemy != null:
			print("Random encounter!")
			start_encounter(selected_enemy)

func start_encounter(enemy_scene: PackedScene):
	pending_enemy_scene = enemy_scene
	
		
	var enemy_name = enemy_scene.resource_path.get_file().get_basename()
	enemy_name = enemy_name.replace("_", " ").capitalize()
	
	hud.show_encounter(enemy_name)

func finish_encounter():
	encounter_active = false
	steps_since_check = 0

func _on_encounter_continue():
	if pending_enemy_scene == null:
		return
		
	var main = get_tree().current_scene
	
	main.get_node("levelroot").hide()
	hud.hide()
	
	for character in get_tree().get_nodes_in_group("exploration_only"):
		character.hide()
		character.set_process(false)
		character.set_physics_process(false)
		
	if night_modulate != null:
		night_modulate.color = Color.WHITE
		
	var battle = BATTLE_SCENE.instantiate()
	main.add_child(battle)
	
	battle.battle_finished.connect(_on_battle_finished)
	battle.set_enemy(pending_enemy_scene)

func _on_battle_finished():
	var main = get_tree().current_scene
	
	main.get_node("levelroot").show()
	hud.show()
	
	for character in get_tree().get_nodes_in_group("exploration_only"):
		character.show()
		character.set_process(true)
		character.set_physics_process(true)
		
	if night_modulate != null:
		night_modulate.color = original_night_color
		
	finish_encounter()

#-------------------
#mushrooms
#--------------------
func spawn_mushrooms() -> void:
	if mushroom_scene == null:
		push_warning('NOTHING MUSH SCENE IS ASSIGNEDDDD')
		return
	
	var rng = RandomNumberGenerator.new()
	rng.seed = MushroomManager.forest_seed + hash("forest")
	
	var available_cells = grass_cells.duplicate()
	
	var amount = mini(mushroom_count, available_cells.size())
	
	for i in range(amount):
		var index = rng.randi_range(0, available_cells.size() - 1)
		var cell = available_cells[index]
		available_cells.remove_at(index)
		
		var mushroom_id = "forest_%d_%d" % [cell.x, cell.y]
		
		if MushroomManager.is_collected(mushroom_id):
			continue
			
		var mushroom = mushroom_scene.instantiate()
		
		$objects.add_child(mushroom)
		
		mushroom.global_position = ground.to_global(ground.map_to_local(cell))
		mushroom.mushroom_id = mushroom_id
		
		var variant_index = rng.randi_range(0, 35)
		mushroom.set_mushroom_variant(variant_index)
		mushroom.mushroom_rarity = "rare" if rng.randf() < 0.20 else "common"
