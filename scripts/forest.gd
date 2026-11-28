extends Node2D

@export_group("Enemies")
@export var enemy_scenes: Array[PackedScene] = []
@export var enemy_count: int = 25
@export var enemy_min_distance: float = 250.0

@export_group("Mushrooms")
@export var mushroom_scene: PackedScene
@export var mushroom_count: int = 75

@onready var ground: TileMapLayer = $forest

var grass_cells: Array[Vector2i] = []
var player: Node2D

func _ready():
	randomize()
	
	player = get_tree().get_first_node_in_group("player")
	
	find_grass_tiles()
	spawn_mushrooms()
	spawn_enemies()
	
	set_forest_camera_limits()

# -------------------
# grass tiles
# -------------------

func find_grass_tiles():
	grass_cells.clear()
	
	for cell in ground.get_used_cells():
		var tile_data = ground.get_cell_tile_data(cell)
		
		if tile_data == null:
			continue
			
		if bool(tile_data.get_custom_data("spawnable")):
			grass_cells.append(cell)
			
	print("spawnable grass tiles found: ", grass_cells.size())

# -------------------
#enemy spawn
# -------------------

func spawn_enemies():
	if enemy_scenes.is_empty():
		push_warning("No enemy scenes assigned!")
		return
		
	if player == null:
		push_warning("Player not found!")
		return
		
	var available_cells = grass_cells.duplicate()
	available_cells.shuffle()
	
	var spawned = 0
	
	for cell in available_cells:
		if spawned >= enemy_count:
			break
			
		var spawn_position = ground.to_global(ground.map_to_local(cell))
		
		if spawn_position.distance_to(player.global_position) < enemy_min_distance:
			continue
			
		var enemy_scene = enemy_scenes.pick_random()
		
		if enemy_scene == null:
			continue
			
		var enemy = enemy_scene.instantiate()
		$objects.add_child(enemy)
		
		enemy.global_position = spawn_position
		enemy.add_to_group("enemies")
		
		spawned += 1
		
	print("Spawned ", spawned, " forest enemies!")
	
# -------------------
# mush spawn
# -------------------

func spawn_mushrooms() -> void:
	if mushroom_scene == null:
		push_warning("No mushroom scene is assigned!")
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

#--------------
#camera stuff
#-----------------
func set_forest_camera_limits():
	await get_tree().process_frame
	
	var camera = player.get_node_or_null("Camera2D")
	
	if camera == null:
		push_warning("Player Camera2D not found!")
		return
		
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = 5504
	camera.limit_bottom = 3424
