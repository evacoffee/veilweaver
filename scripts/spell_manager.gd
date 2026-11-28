extends Node

signal spells_changed

const SPELLS = {
	"fire": {
		"name": "fire",
		"damage": 25,
		"mana": 15,
		"mushroom_cost": 0,
		"icon": preload("res://assets/images/spells/fire.png")
	},
	"earth": {
		"name": "earth",
		"damage": 20,
		"mana": 12,
		"mushroom_cost": 8,
		"icon": preload("res://assets/images/spells/earth.png")
	},
	"ice": {
		"name": "ice",
		"damage": 18,
		"mana": 10,
		"mushroom_cost": 10,
		"icon": preload("res://assets/images/spells/ice.png")
	},
	"wind": {
		"name": "wind",
		"damage": 15,
		"mana": 8,
		"mushroom_cost": 12,
		"icon": preload("res://assets/images/spells/wind.png")
	},
	"black_hole": {
		"name": "black hole",
		"damage": 40,
		"mana": 30,
		"mushroom_cost": 25,
		"icon": preload("res://assets/images/spells/black_hole.png")
	},
	"meteorite": {
		"name": "meteorite",
		"damage": 50,
		"mana": 35,
		"mushroom_cost": 30,
		"icon": preload("res://assets/images/spells/meteorite.png")
	}
}

var unlocked_spells: Array[String] = ["fire"]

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
	spells_changed.emit()
	
	return true

func get_spell_data(spell_id: String) -> Dictionary:
	return SPELLS.get(spell_id, {})
