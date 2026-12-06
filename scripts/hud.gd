extends CanvasLayer

@onready var workshop: CanvasLayer = $workshop
@onready var workshop_grid: GridContainer = $workshop/book/leftpanel/MushroomGrid
@onready var mushroomgrid: GridContainer = $inventorypanel/mushroomgrid
@onready var slottemplate: TextureRect = $inventorypanel/mushroomgrid/slottemplate
@onready var inventorypanel: Control = $inventorypanel
@onready var instructions_panel: Panel = $instructions
@onready var instructions_close_button: Button = $instructions/closebutton

@onready var recipe_title: Label = $workshop/book/rightpanel/recipetitle
@onready var recipe_icon: TextureRect = $workshop/book/rightpanel/recipeicon
@onready var recipe_description: Label = $workshop/book/rightpanel/recipedescription
@onready var ingredients_title: Label = $workshop/book/rightpanel/ingredientstitle
@onready var ingredients_grid: GridContainer = $workshop/book/rightpanel/ingredientsgrid
@onready var craft_button: Button = $workshop/book/rightpanel/craftbutton

@onready var info_panel: Control = $inventorypanel/mushroominfopanel
@onready var info_name: Label = $inventorypanel/mushroominfopanel/mushroomname
@onready var info_rarity: Label = $inventorypanel/mushroominfopanel/rarity
@onready var info_description: Label = $inventorypanel/mushroominfopanel/description
@onready var info_common: Label = $inventorypanel/mushroominfopanel/commonquantity
@onready var info_rare: Label = $inventorypanel/mushroominfopanel/rarequantity

@onready var health_label: Label = $playerstatus/healthlabel
@onready var health_bar: ProgressBar = $playerstatus/healthbar
@onready var mana_label: Label = $playerstatus/manalabel
@onready var mana_bar: ProgressBar = $playerstatus/manabar

var spell_to_purchase: String = ""

@onready var spell_buttons: Array[Button] = [
	$spellbar/fire,
	$spellbar/earth,
	$spellbar/ice,
	$spellbar/wind,
	$spellbar/black_hole,
	$spellbar/meteorite
]

var spell_ids: Array[String] = [
	"fire", 
	"earth",
	"ice",
	"wind",
	"black_hole",
	"meteorite"
]

var selected_spell: String = "fire"

var mushroom_data = {
	0: {"name": "Mooncap", "description": "a pale mushroom that grows only under moonlight."},
	1: {"name": "Glowshroom", "description": "a glowing mushroom found in darker parts of the forest."},
	2: {"name": "Embercap", "description": "a warm ish colored mushroom with a faint magical shimmer!"},
	3: {"name": "Dewdrop Mushroom", "description": "a delicate mushroom often found near damp patches of grass."},
	4: {"name": "Starbell", "description": "a small mushroom with markings resembling distant stars."},
	5: {"name": "Thorncap", "description": "a sturdy mushroom that grows near thorny bushes!"},
	6: {"name": "Whisperveil", "description": "a quiet forest mushroom with a thin, delicate cap."},
	7: {"name": "Sunspore", "description": "a golden mushroom that grows in sunny clearings."},
	8: {"name": "Frostbutton", "description": "a cool colored mushroom found in shaded places!"},
	9: {"name": "Bramblebell", "description": "a bell shaped mushroom that grows among brambles."},
	10: {"name": "Duskmoss", "description": "a dark mushroom that blends into the forest floor."},
	11: {"name": "Fairycap", "description": "a bright little mushroom with an unusual magical appearance."},
	12: {"name": "Silverstem", "description": "a mushroom with a pale stem and a silvery cap."},
	13: {"name": "Rainveil", "description": "a soft mushroom that appears in damp forest areas."},
	14: {"name": "Amberbell", "description": "an amber colored mushroom with a bell-shaped cap!"},
	15: {"name": "Nightshade Cap", "description": "a deep colored mushroom found beneath thick tree cover."},
	16: {"name": "Petalspore", "description": "a mushroom whose cap resembles a tiny flower."},
	17: {"name": "Cloudcap", "description": "a fluffy looking mushroom with a pale rounded cap!"},
	18: {"name": "Wildberry Mushroom", "description": "a colorful mushroom found near wild berry bushes."},
	19: {"name": "Hollowstem", "description": "a lightweight mushroom with a hollow looking stem."},
	20: {"name": "Dreambell", "description": "a mysterious mushroom with a faint, dreamy glow."},
	21: {"name": "Coppercap", "description": "a copper colored mushroom with a rough surface."},
	22: {"name": "Pollen Puff", "description": "a tiny mushroom surrounded by fine golden spores!"},
	23: {"name": "Mistmoss", "description": "a pale mushroom that grows in misty forest corners."},
	24: {"name": "Rubyveil", "description": "a red mushroom with a soft, velvety looking cap."},
	25: {"name": "Bluebell Fungus", "description": "a blue mushroom with a small bell-shaped cap."},
	26: {"name": "Wispstem", "description": "a thin mushroom with an almost transparent-looking cap."},
	27: {"name": "Goldenroot", "description": "a golden mushroom with a thick stem."},
	28: {"name": "Dusktail", "description": "a dark mushroom with a curved cap."},
	29: {"name": "Lunabloom", "description": "a rare looking mushroom with a flower like cap."},
	30: {"name": "Mossbell", "description": "a greenish mushroom that grows among thick moss."},
	31: {"name": "Crystalcap", "description": "a mushroom with a cap that resembles a tiny crystal."},
	32: {"name": "Firefly Fungus", "description": "a mushroom that gives off a faint flickering glow."},
	33: {"name": "Velvetspore", "description": "a soft looking mushroom with a smooth cap."},
	34: {"name": "Echocap", "description": "a mysterious mushroom found in quiet forest clearings."},
	35: {"name": "Evershroom", "description": "an unusual mushroom with a distinctive magical appearance."}
}

func _ready():
	slottemplate.hide()
	inventorypanel.hide()
	info_panel.hide()
	workshop.hide()
	instructions_panel.hide()
	craft_button.disabled = true
	
	for i in range(36):
		var slot = slottemplate.duplicate()
		slot.name = "Slot_%02d" % i
		mushroomgrid.add_child(slot)
		slot.show()
		
		var select_button: Button = slot.get_node("selectbutton")
		select_button.pressed.connect(_on_mushroom_slot_pressed.bind(slot))
	
	MushroomManager.inventory_changed.connect(update_inventory)
	
	$inventorypanel/mushroominfopanel/closebutton.pressed.connect(_on_info_close_pressed)
	instructions_close_button.pressed.connect(close_instructions)
	
	MushroomManager.inventory_changed.connect(_on_workshop_inventory_changed)
	craft_button.pressed.connect(_on_craft_button_pressed)
	
	var player = get_tree().get_first_node_in_group("player")
	
	if player != null and player.has_signal("stats_changed"):
		player.stats_changed.connect(_on_player_stats_changed)
		
		_on_player_stats_changed(player.current_health, player.max_health, player.current_mana, player.max_mana
		)
	
	if not craft_button.pressed.is_connected(_on_craft_button_pressed):
		craft_button.pressed.connect(_on_craft_button_pressed)
		
	for i in range(spell_buttons.size()):
		spell_buttons[i].pressed.connect(select_spell.bind(i))
	SpellManager.spells_changed.connect(update_spellbar)
	
	update_spellbar()
	update_inventory()
	create_workshop_mushroom_grid()
	create_spell_list()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory") and not event.is_echo():
		inventorypanel.visible = not inventorypanel.visible
		get_viewport().set_input_as_handled()

func _on_closebutton_pressed() -> void:
	inventorypanel.hide()

func update_inventory() -> void:
	var items = MushroomManager.inventory
	var slot_index = 0
	
	for slot in mushroomgrid.get_children():
		if slot != slottemplate:
			slot.hide()
			
	for mushroom_type in items:
		var saved_item = items[mushroom_type]
		var amount = 0
		
		if saved_item is Dictionary:
			amount = (
				int(saved_item.get("common", 0))
				+ int(saved_item.get("rare", 0))
			)
		else:
			amount = int(saved_item)
			
		if amount <= 0:
			continue
			
		if slot_index >= 36:
			break
			
		var slot = mushroomgrid.get_node_or_null("Slot_%02d" % slot_index)
		
		if slot == null:
			continue
		
		slot.set_meta("mushroom_type", mushroom_type)
		
		var mushroom_index = int(mushroom_type.replace("mushroom_", ""))
		
		var icon: TextureRect = slot.get_node("mushroomicon")
		var quantity: Label = slot.get_node("quantity")
		
		var atlas := AtlasTexture.new()
		atlas.atlas = load("res://assets/images/collectables/sprites.png")
		atlas.region = Rect2((mushroom_index % 8) * 16, (mushroom_index >> 3) * 16, 16, 16)
		
		icon.texture = atlas
		quantity.text = str(amount)
		
		slot.show()
		slot_index += 1

func _on_info_close_pressed() -> void:
	info_panel.hide()

func show_mushroom_info(mushroom_type: String) -> void:
	var data = MushroomManager.inventory.get(mushroom_type, {})
	
	var common_amount := 0
	var rare_amount := 0
	
	if data is Dictionary:
		common_amount = int(data.get("common", 0))
		rare_amount = int(data.get("rare", 0))
	else:
		common_amount = int(data)
	
	var mushroom_index = int(mushroom_type.replace("mushroom_", ""))
	
	var details = mushroom_data.get(mushroom_index, {
		"name": "Unknown Mushroom",
		"description": "A mushroom that hasn't been documented yet."
	})
	
	info_name.text = details["name"]
	info_description.text = details["description"]
	
	if common_amount > 0 and rare_amount > 0:
		info_rarity.text = "Rarity: Common & Rare"
	elif rare_amount > 0:
		info_rarity.text = "Rarity: Rare"
	else:
		info_rarity.text = "Rarity: Common"
		
	info_common.text = "Common owned: " + str(common_amount)
	info_rare.text = "Rare owned: " + str(rare_amount)
	
	info_panel.show()

func _on_mushroom_slot_pressed(slot: TextureRect) -> void:
	if not slot.has_meta("mushroom_type"):
		return
	
	show_mushroom_info(str(slot.get_meta("mushroom_type")))

#----------------
#mana & health
#----------------
func _on_player_stats_changed(current_health, max_health, current_mana, max_mana):
	health_bar.max_value = max_health
	health_bar.value = current_health
	health_label.text = "health: %d / %d" % [current_health, max_health]
	
	mana_bar.max_value = max_mana
	mana_bar.value = current_mana
	mana_label.text = "mana: %d / %d" % [current_mana, max_mana]

#----------------
#spells
#------------------
func select_spell(index: int):
	if index < 0 or index >= spell_ids.size():
		return
	
	var spell_id = spell_ids[index]
	
	if not SpellManager.is_unlocked(spell_id):
		print("spell locked")
		return
	
	selected_spell = spell_id
	
	var player = get_tree().get_first_node_in_group("player")
	
	if player:
		player.selected_spell = spell_id
		
	update_spellbar()
	print("selected spell: ", spell_id)

func update_spellbar():
	for i in range(spell_buttons.size()):
		var button = spell_buttons[i]
		var spell_id = spell_ids[i]
		
		var unlocked = SpellManager.is_unlocked(spell_id)
		var selected = spell_id == selected_spell
		
		var icon: TextureRect = button.get_node("icon")
		var number: Label = button.get_node("number")
		
		if unlocked:
			icon.modulate = Color.WHITE
		else:
			icon.modulate = Color(0.25, 0.25, 0.25, 1.0)
			
		if selected:
			button.modulate = Color(0.8, 0.65, 1.0)
			number.add_theme_color_override("font_color", Color.GOLD)
		else:
			button.modulate = Color.WHITE
			number.add_theme_color_override("font_color", Color.WHITE)
			
		button.disabled = not unlocked

#----------
#number key
#--------
func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	
	if not event.pressed or event.echo:
		return
	
	if event.keycode >= KEY_1 and event.keycode <= KEY_6:
		var index = event.keycode - KEY_1
		select_spell(index)

#----------------
#workshop mush grid
#-------------------
func create_workshop_mushroom_grid():
	for child in workshop_grid.get_children():
		child.queue_free()
		
	var spritesheet = load("res://assets/images/collectables/sprites.png")
	
	for i in range(36):
		var mushroom_type = "mushroom_" + str(i)
		
		var saved_item = MushroomManager.inventory.get(mushroom_type, {})
		var common_amount = 0
		var rare_amount = 0
		
		if saved_item is Dictionary:
			common_amount = int(saved_item.get("common", 0))
			rare_amount = int(saved_item.get("rare", 0))
		else:
			common_amount = int(saved_item)
			
		var total_amount = common_amount + rare_amount
		
		var slot = TextureButton.new()
		slot.name = "MushroomSlot_%02d" % i
		slot.custom_minimum_size = Vector2(52, 52)
		slot.ignore_texture_size = true
		slot.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		
		var atlas = AtlasTexture.new()
		atlas.atlas = spritesheet
		atlas.region = Rect2((i % 8) * 16, (i / 8) * 16, 16, 16)
		
		slot.texture_normal = atlas
		
		if total_amount == 0:
			slot.modulate = Color(0.3, 0.3, 0.3, 1.0)
			
		workshop_grid.add_child(slot)
		
		var quantity = Label.new()
		quantity.text = str(total_amount) if total_amount > 0 else ""
		quantity.position = Vector2(32, 32)
		quantity.size = Vector2(20, 18)
		quantity.add_theme_font_size_override("font_size", 12)
		quantity.mouse_filter = Control.MOUSE_FILTER_IGNORE
		
		slot.add_child(quantity)

func open_workshop():
	workshop.show()

func close_workshop():
	workshop.hide()

func _on_workshop_mushroom_pressed(index: int):
	var  mushroom_type = "mushroom_" + str(index)
	
	var details = mushroom_data.get(index, {
		"name":"Unknown Mushroom",
		"description": "No information avalible."
	})
	
	recipe_title.text = details["name"]
	recipe_description.text = details["description"]
	
	var atlas = AtlasTexture.new()
	atlas.atlas = load("res://assets/images/collectables/sprites.png")
	atlas.region = Rect2((index % 8) * 16,(index / 8) * 16,16,16)
	
	recipe_icon.texture = atlas
	
	var saved_item = MushroomManager.inventory.get(mushroom_type, {})
	var common_amount = 0
	var rare_amount = 0
	
	if saved_item is Dictionary:
		common_amount = int(saved_item.get("common", 0))
		rare_amount = int(saved_item.get("rare", 0))
	else:
		common_amount = int(saved_item)
		
	print("selected: ", details["name"])
	print("common: ", common_amount, " | rare: ", rare_amount)

func select_workshop_spell(spell_id: String):
	spell_to_purchase = spell_id
	
	var spell = SpellManager.get_spell_data(spell_id)
	
	recipe_title.text = spell["name"].capitalize()
	recipe_icon.texture = spell["icon"]
	recipe_description.text = spell["description"]
	
	ingredients_title.text = "Available Spells"
	
	var total_mushrooms = 0
	
	for item in MushroomManager.inventory.values():
		if item is Dictionary:
			total_mushrooms += int(item.get("common", 0))
			total_mushrooms += int(item.get("rare", 0))
		else:
			total_mushrooms += int(item)
			
	var cost = int(spell["mushroom_cost"])
	
	if SpellManager.is_unlocked(spell_id):
		craft_button.text = "Already Unlocked"
		craft_button.disabled = true
	else:
		craft_button.text = "unlock Spell - %d Mushrooms" % cost
		craft_button.disabled = total_mushrooms < cost

func _on_craft_button_pressed():
	if spell_to_purchase == "":
		return
		
	if SpellManager.purchase_spell(spell_to_purchase):
		print("successfully unlocked ", spell_to_purchase)
		
		create_spell_list()
		select_workshop_spell(spell_to_purchase)

func _on_workshop_inventory_changed():
	if spell_to_purchase != "":
		select_workshop_spell(spell_to_purchase)

func create_spell_list():
	
	for child in ingredients_grid.get_children():
		child.queue_free()
		
	for spell_id in spell_ids:
		var spell = SpellManager.get_spell_data(spell_id)
		
		var button = Button.new()
		button.text = spell["name"].capitalize()
		button.custom_minimum_size = Vector2(120, 35)
		
		if SpellManager.is_unlocked(spell_id):
			button.text += "  (Unlocked)"
			
		ingredients_grid.add_child(button)
		button.pressed.connect(select_workshop_spell.bind(spell_id))

#-----------
#insutctions panel
#---------------
func open_instructions():
	instructions_panel.show()

func close_instructions():
	instructions_panel.hide()
