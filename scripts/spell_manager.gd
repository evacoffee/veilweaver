extends Node

const SAVE_PATH = "user://spell_save.cfg"
signal spells_changed

const SPELLS = {
	"fire": {
		"name": "fire",
		"description": "default spell, you basic.",
		"damage": 25,
		"mana": 15,
		"mushroom_cost": 0,
		"icon": preload("res://assets/images/spells/fire.png")
	},
	"earth": {
		"name": "earth",
		"description": "alright you getting there, uses rocks that pummel you.",
		"damage": 20,
		"mana": 12,
		"mushroom_cost": 8,
		"icon": preload("res://assets/images/spells/earth.png")
	},
	"ice": {
		"name": "ice",
		"description": "fight with dry ice.",
		"damage": 18,
		"mana": 10,
		"mushroom_cost": 10,
		"icon": preload("res://assets/images/spells/ice.png")
	},
	"wind": {
		"name": "wind",
		"description": "be the aang",
		"damage": 15,
		"mana": 8,
		"mushroom_cost": 12,
		"icon": preload("res://assets/images/spells/wind.png")
	},
	"black_hole": {
		"name": "black hole",
		"description": "damn swallow the sky ig",
		"damage": 40,
		"mana": 30,
		"mushroom_cost": 25,
		"icon": preload("res://assets/images/spells/black_hole.png")
	},
	"meteorite": {
		"name": "meteorite",
		"description": "summon the biggest rock you will ever see.",
		"damage": 50,
		"mana": 35,
		"mushroom_cost": 30,
		"icon": preload("res://assets/images/spells/meteorite.png")
	}
}

var unlocked_spells: Array[String] = ["fire"]

func _ready() -> void:
	load_data()

func get_unlocked_spells() -> Array[String]:
	return unlocked_spells

func is_unlocked(spell_id: String) -> bool:
	return unlocked_spells.has(spell_id)

func unlock_spell(spell_id: String) -> bool:
	if not SPELLS.has(spell_id):
		return false
		
	if unlocked_spells.has(spell_id):
		return false
		
	unlocked_spells.append(spell_id)
	
	save_data()
	spells_changed.emit()
	
	return true

func get_spell_data(spell_id: String) -> Dictionary:
	return SPELLS.get(spell_id, {})

#--------------
#purchesing
#--------------
func can_afford_spell(spell_id: String) -> bool:
	var spell = get_spell_data(spell_id)
	
	if spell.is_empty():
		return false
		
	var total_mushrooms = 0
	
	for mushroom_type in MushroomManager.inventory:
		var item = MushroomManager.inventory[mushroom_type]
		
		if item is Dictionary:
			total_mushrooms += int(item.get("common", 0))
			total_mushrooms += int(item.get("rare", 0))
		else:
			total_mushrooms += int(item)
			
	return total_mushrooms >= int(spell["mushroom_cost"])

func purchase_spell(spell_id: String) -> bool:
	if not SPELLS.has(spell_id):
		return false
		
	if is_unlocked(spell_id):
		return false
		
	if not can_afford_spell(spell_id):
		return false
		
	var remaining_cost = int(SPELLS[spell_id]["mushroom_cost"])
	
	for mushroom_type in MushroomManager.inventory.keys():
		if remaining_cost <= 0:
			break
			
		var item = MushroomManager.inventory[mushroom_type]
		
		if item is Dictionary:
			var common = int(item.get("common", 0))
			var rare = int(item.get("rare", 0))
			
			var used_common = mini(common, remaining_cost)
			item["common"] = common - used_common
			remaining_cost -= used_common
			
			var used_rare = mini(rare, remaining_cost)
			item["rare"] = rare - used_rare
			remaining_cost -= used_rare
		else:
			var used = mini(int(item), remaining_cost)
			MushroomManager.inventory[mushroom_type] = int(item) - used
			remaining_cost -= used
			
	MushroomManager.inventory_changed.emit()
	MushroomManager.save_data()
	
	return unlock_spell(spell_id)

#---------
#save data
#------------
func save_data() -> void:
	var config = ConfigFile.new()
	
	config.set_value("spells", "unlocked", unlocked_spells)
	
	config.save(SAVE_PATH)

func load_data() -> void:
	var config = ConfigFile.new()
	
	if config.load(SAVE_PATH) != OK:
		return
		
	unlocked_spells = config.get_value(
		"spells",
		"unlocked",
		["fire"]
	)
