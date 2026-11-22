extends Node

signal inventory_changed

const SAVE_PATH = "user://mushroom_save.cfg"

var inventory: Dictionary = {}
var collected_mushrooms: Array = []
var forest_seed: int = 0

func _ready() -> void:
	load_data()

func new_game() -> void:
	inventory.clear()
	collected_mushrooms.clear()
	inventory_changed.emit()
	
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	forest_seed = rng.seed
	
	save_data()

func collect_mushroom(mushroom_id: String, mushroom_type: String, rarity: String = "common") -> void:
	if collected_mushrooms.has(mushroom_id):
		return
		
	collected_mushrooms.append(mushroom_id)
	
	if rarity != "rare":
		rarity = "common"
		
	var old_data = inventory.get(mushroom_type, 0)
	var rarity_counts: Dictionary
	
	if old_data is Dictionary:
		rarity_counts = old_data.duplicate()
	else:
		rarity_counts = {"common": int(old_data), "rare": 0}
		
	rarity_counts[rarity] = int(rarity_counts.get(rarity, 0)) + 1
	
	inventory[mushroom_type] = rarity_counts
	
	inventory_changed.emit()
	save_data()

func is_collected(mushroom_id: String) -> bool:
	return collected_mushrooms.has(mushroom_id)

func save_data() -> void:
	var config = ConfigFile.new()
	
	config.set_value("inventory", "items", inventory)
	config.set_value("inventory", "collected", collected_mushrooms)
	config.set_value("world", "forest_seed", forest_seed)
	
	config.save(SAVE_PATH)

func load_data() -> void:
	var config = ConfigFile.new()
	
	if config.load(SAVE_PATH) != OK:
		return
		
	var saved_inventory: Dictionary = config.get_value("inventory", "items", {})
	inventory.clear()
	
	for mushroom_type in saved_inventory:
		var saved_item = saved_inventory[mushroom_type]
		
		if saved_item is Dictionary:
			inventory[mushroom_type] = saved_item
		else:
			inventory[mushroom_type] = {"common": int(saved_item), "rare": 0}
			
	collected_mushrooms = config.get_value("inventory", "collected", [])
	forest_seed = config.get_value("world", "forest_seed", 0)
