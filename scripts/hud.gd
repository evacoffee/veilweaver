extends CanvasLayer

signal encounter_continue

@onready var encounter_popup: Control = $encounterpopup
@onready var encounter_text: Label = $encounterpopup/Panel/text
@onready var continue_button: Button = $encounterpopup/Panel/continue

@onready var mushroomgrid: GridContainer = $inventorypanel/mushroomgrid
@onready var slottemplate: TextureRect = $inventorypanel/mushroomgrid/slottemplate
@onready var inventorypanel: Control = $inventorypanel

@onready var info_panel: Control = $inventorypanel/mushroominfopanel
@onready var info_name: Label = $inventorypanel/mushroominfopanel/mushroomname
@onready var info_rarity: Label = $inventorypanel/mushroominfopanel/rarity
@onready var info_description: Label = $inventorypanel/mushroominfopanel/description
@onready var info_common: Label = $inventorypanel/mushroominfopanel/commonquantity
@onready var info_rare: Label = $inventorypanel/mushroominfopanel/rarequantity

var mushroom_data = {
	0: {"name": "Mooncap", "description": "A pale mushroom that grows only under moonlight."},
	1: {"name": "Glowshroom", "description": "A glowing mushroom found in darker parts of the forest."},
	2: {"name": "Embercap", "description": "A warm ish colored mushroom with a faint magical shimmer!"},
	3: {"name": "Dewdrop Mushroom", "description": "A delicate mushroom often found near damp patches of grass."},
	4: {"name": "Starbell", "description": "A small mushroom with markings resembling distant stars."},
	5: {"name": "Thorncap", "description": "A sturdy mushroom that grows near thorny bushes!"},
	6: {"name": "Whisperveil", "description": "A quiet forest mushroom with a thin, delicate cap."},
	7: {"name": "Sunspore", "description": "A golden mushroom that grows in sunny clearings."},
	8: {"name": "Frostbutton", "description": "A cool colored mushroom found in shaded places!"},
	9: {"name": "Bramblebell", "description": "A bell shaped mushroom that grows among brambles."},
	10: {"name": "Duskmoss", "description": "A dark mushroom that blends into the forest floor."},
	11: {"name": "Fairycap", "description": "A bright little mushroom with an unusual magical appearance."},
	12: {"name": "Silverstem", "description": "A mushroom with a pale stem and a silvery cap."},
	13: {"name": "Rainveil", "description": "A soft mushroom that appears in damp forest areas."},
	14: {"name": "Amberbell", "description": "An amber colored mushroom with a bell-shaped cap!"},
	15: {"name": "Nightshade Cap", "description": "A deep colored mushroom found beneath thick tree cover."},
	16: {"name": "Petalspore", "description": "A mushroom whose cap resembles a tiny flower."},
	17: {"name": "Cloudcap", "description": "A fluffy looking mushroom with a pale rounded cap!"},
	18: {"name": "Wildberry Mushroom", "description": "A colorful mushroom found near wild berry bushes."},
	19: {"name": "Hollowstem", "description": "A lightweight mushroom with a hollow looking stem."},
	20: {"name": "Dreambell", "description": "A mysterious mushroom with a faint, dreamy glow."},
	21: {"name": "Coppercap", "description": "A copper colored mushroom with a rough surface."},
	22: {"name": "Pollen Puff", "description": "A tiny mushroom surrounded by fine golden spores!"},
	23: {"name": "Mistmoss", "description": "A pale mushroom that grows in misty forest corners."},
	24: {"name": "Rubyveil", "description": "A red mushroom with a soft, velvety looking cap."},
	25: {"name": "Bluebell Fungus", "description": "A blue mushroom with a small bell-shaped cap."},
	26: {"name": "Wispstem", "description": "A thin mushroom with an almost transparent-looking cap."},
	27: {"name": "Goldenroot", "description": "A golden mushroom with a thick stem."},
	28: {"name": "Dusktail", "description": "A dark mushroom with a curved cap."},
	29: {"name": "Lunabloom", "description": "A rare looking mushroom with a flower like cap."},
	30: {"name": "Mossbell", "description": "A greenish mushroom that grows among thick moss."},
	31: {"name": "Crystalcap", "description": "A mushroom with a cap that resembles a tiny crystal."},
	32: {"name": "Firefly Fungus", "description": "A mushroom that gives off a faint flickering glow."},
	33: {"name": "Velvetspore", "description": "A soft looking mushroom with a smooth cap."},
	34: {"name": "Echocap", "description": "A mysterious mushroom found in quiet forest clearings."},
	35: {"name": "Evershroom", "description": "An unusual mushroom with a distinctive magical appearance."}
}

func _ready():
	encounter_popup.hide()
	slottemplate.hide()
	inventorypanel.hide()
	info_panel.hide()
	
	for i in range(36):
		var slot = slottemplate.duplicate()
		slot.name = "Slot_%02d" % i
		mushroomgrid.add_child(slot)
		slot.show()
		
		var select_button: Button = slot.get_node("selectbutton")
		select_button.pressed.connect(_on_mushroom_slot_pressed.bind(slot))
	
	MushroomManager.inventory_changed.connect(update_inventory)
	
	encounter_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	encounter_text.autowrap_mode = TextServer.AUTOWRAP_OFF
	
	$inventorypanel/mushroominfopanel/closebutton.pressed.connect(_on_info_close_pressed)
	
	update_inventory()

func show_encounter(enemy_name: String):
	encounter_text.text = "You encountered a " + enemy_name + "!"
	encounter_popup.show()
	
	continue_button.disabled = true
	
	for seconds in range(5, 0, -1):
		continue_button.text = "battle begins in " + str(seconds) + "..."
		await get_tree().create_timer(1.0).timeout
		
	encounter_popup.hide()
	continue_button.disabled = false
	encounter_continue.emit()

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
