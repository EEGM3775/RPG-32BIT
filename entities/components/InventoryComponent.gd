extends Component
class_name InventoryComponent

# ===== COMPONENTE DE INVENTÁRIO =====
# Gerencia itens, equipamentos e recursos

signal item_added(item: Dictionary, quantity: int)
signal item_removed(item: Dictionary, quantity: int)
signal inventory_full()
signal item_used(item: Dictionary)
signal equipment_changed(slot: String, item: Dictionary)

@export var max_slots: int = 30
@export var max_stack_size: int = 99
@export var auto_sort: bool = false

var items: Array[Dictionary] = []
var equipped_items: Dictionary = {}
var gold: int = 0

# Slots de equipamento padrão
var equipment_slots = [
	"weapon",
	"armor",
	"helmet", 
	"boots",
	"gloves",
	"ring1",
	"ring2",
	"amulet"
]

func _init():
	component_type = "InventoryComponent"

func on_entity_ready():
	super.on_entity_ready()
	initialize_inventory()

func initialize_inventory():
	# Inicializar slots vazios
	items.resize(max_slots)
	for i in range(max_slots):
		if items[i] == null:
			items[i] = {}
	
	# Inicializar equipamentos
	for slot in equipment_slots:
		equipped_items[slot] = {}

func add_item(item_id: String, quantity: int = 1, item_data: Dictionary = {}) -> bool:
	var item_info = get_item_info(item_id)
	if item_info.is_empty():
		push_error("Item não encontrado: " + item_id)
		return false
	
	var remaining_quantity = quantity
	
	# Primeiro, tentar empilhar em slots existentes
	if item_info.get("stackable", true):
		for i in range(max_slots):
			if items[i].has("id") and items[i]["id"] == item_id:
				var current_stack = items[i].get("quantity", 1)
				var can_add = min(remaining_quantity, max_stack_size - current_stack)
				
				if can_add > 0:
					items[i]["quantity"] = current_stack + can_add
					remaining_quantity -= can_add
					
					if remaining_quantity <= 0:
						break
	
	# Se ainda há itens, criar novos slots
	while remaining_quantity > 0:
		var empty_slot = find_empty_slot()
		if empty_slot == -1:
			inventory_full.emit()
			return false
		
		var stack_size = min(remaining_quantity, max_stack_size)
		var new_item = item_info.duplicate()
		new_item["id"] = item_id
		new_item["quantity"] = stack_size
		new_item.merge(item_data)
		
		items[empty_slot] = new_item
		remaining_quantity -= stack_size
	
	item_added.emit(get_item_info(item_id), quantity)
	EventBus.item_added_to_inventory.emit(entity, item_id, quantity)
	
	if auto_sort:
		sort_inventory()
	
	return true

func remove_item(item_id: String, quantity: int = 1) -> bool:
	var removed_quantity = 0
	
	for i in range(max_slots):
		if items[i].has("id") and items[i]["id"] == item_id:
			var current_quantity = items[i].get("quantity", 1)
			var to_remove = min(quantity - removed_quantity, current_quantity)
			
			items[i]["quantity"] = current_quantity - to_remove
			removed_quantity += to_remove
			
			# Se o slot ficou vazio, limpar
			if items[i]["quantity"] <= 0:
				items[i] = {}
			
			if removed_quantity >= quantity:
				break
	
	if removed_quantity > 0:
		item_removed.emit(get_item_info(item_id), removed_quantity)
		EventBus.item_removed_from_inventory.emit(entity, item_id, removed_quantity)
	
	return removed_quantity >= quantity

func has_item(item_id: String, quantity: int = 1) -> bool:
	return get_item_count(item_id) >= quantity

func get_item_count(item_id: String) -> int:
	var total_count = 0
	
	for item in items:
		if item.has("id") and item["id"] == item_id:
			total_count += item.get("quantity", 1)
	
	return total_count

func find_empty_slot() -> int:
	for i in range(max_slots):
		if items[i].is_empty() or not items[i].has("id"):
			return i
	return -1

func get_empty_slots_count() -> int:
	var count = 0
	for item in items:
		if item.is_empty() or not item.has("id"):
			count += 1
	return count

func use_item(slot_index: int) -> bool:
	if slot_index < 0 or slot_index >= max_slots:
		return false
	
	var item = items[slot_index]
	if item.is_empty() or not item.has("id"):
		return false
	
	var item_info = get_item_info(item["id"])
	if item_info.is_empty():
		return false
	
	# Verificar se o item é usável
	if not item_info.get("usable", false):
		return false
	
	# Aplicar efeitos do item
	apply_item_effects(item_info)
	
	# Remover uma unidade do item
	item["quantity"] = item.get("quantity", 1) - 1
	if item["quantity"] <= 0:
		items[slot_index] = {}
	
	item_used.emit(item_info)
	EventBus.item_used.emit(entity, item_info)
	
	return true

func equip_item(slot_index: int, equipment_slot: String = "") -> bool:
	if slot_index < 0 or slot_index >= max_slots:
		return false
	
	var item = items[slot_index]
	if item.is_empty() or not item.has("id"):
		return false
	
	var item_info = get_item_info(item["id"])
	if not item_info.get("equippable", false):
		return false
	
	# Determinar slot de equipamento
	var target_slot = equipment_slot
	if target_slot.is_empty():
		target_slot = item_info.get("equipment_slot", "")
	
	if target_slot.is_empty() or not target_slot in equipment_slots:
		return false
	
	# Desequipar item atual se houver
	if equipped_items[target_slot].has("id"):
		unequip_item(target_slot)
	
	# Equipar novo item
	equipped_items[target_slot] = item.duplicate()
	items[slot_index] = {}
	
	# Aplicar stats do equipamento
	apply_equipment_stats(item_info, true)
	
	equipment_changed.emit(target_slot, item_info)
	EventBus.item_equipped.emit(entity, target_slot, item_info)
	
	return true

func unequip_item(equipment_slot: String) -> bool:
	if not equipment_slot in equipment_slots:
		return false
	
	var equipped_item = equipped_items[equipment_slot]
	if equipped_item.is_empty() or not equipped_item.has("id"):
		return false
	
	# Encontrar slot vazio para colocar o item
	var empty_slot = find_empty_slot()
	if empty_slot == -1:
		inventory_full.emit()
		return false
	
	var item_info = get_item_info(equipped_item["id"])
	
	# Remover stats do equipamento
	apply_equipment_stats(item_info, false)
	
	# Mover item de volta ao inventário
	items[empty_slot] = equipped_item.duplicate()
	equipped_items[equipment_slot] = {}
	
	equipment_changed.emit(equipment_slot, {})
	EventBus.item_unequipped.emit(entity, equipment_slot, item_info)
	
	return true

func apply_equipment_stats(item_info: Dictionary, equipping: bool):
	if not item_info.has("stats"):
		return
	
	var stats = item_info["stats"]
	var multiplier = 1 if equipping else -1
	
	# Aplicar modificações de stats à entidade
	for stat_name in stats.keys():
		var stat_value = stats[stat_name] * multiplier
		
		match stat_name:
			"attack":
				var combat_component = entity.get_component("CombatComponent")
				if combat_component:
					combat_component.base_attack_damage += stat_value
			
			"defense":
				var combat_component = entity.get_component("CombatComponent")
				if combat_component:
					combat_component.defense_value += stat_value
			
			"speed":
				var movement_component = entity.get_component("MovementComponent")
				if movement_component:
					movement_component.base_speed += stat_value
			
			"health":
				entity.max_health += stat_value
				if equipping:
					entity.heal(stat_value)

func apply_item_effects(item_info: Dictionary):
	if not item_info.has("effects"):
		return
	
	var effects = item_info["effects"]
	
	for effect in effects:
		match effect.get("type", ""):
			"heal":
				entity.heal(effect.get("value", 0))
			
			"damage":
				entity.take_damage(effect.get("value", 0))
			
			"speed_boost":
				var movement_component = entity.get_component("MovementComponent")
				if movement_component:
					movement_component.add_speed_modifier(
						"item_boost",
						effect.get("multiplier", 1.2),
						effect.get("duration", 10.0)
					)

func sort_inventory():
	# Criar lista de itens não vazios
	var non_empty_items = []
	for item in items:
		if not item.is_empty() and item.has("id"):
			non_empty_items.append(item)
	
	# Limpar inventário
	for i in range(max_slots):
		items[i] = {}
	
	# Reordenar por ID do item
	non_empty_items.sort_custom(func(a, b): return a["id"] < b["id"])
	
	# Recolocar itens organizados
	for i in range(min(non_empty_items.size(), max_slots)):
		items[i] = non_empty_items[i]

func get_item_info(item_id: String) -> Dictionary:
	# Buscar informações do item no banco de dados global
	# Por enquanto, retornar informações básicas
	match item_id:
		"health_potion":
			return {
				"id": "health_potion",
				"name": "Poção de Vida",
				"description": "Restaura 50 pontos de vida",
				"stackable": true,
				"usable": true,
				"effects": [{"type": "heal", "value": 50}]
			}
		"sword":
			return {
				"id": "sword",
				"name": "Espada",
				"description": "Uma espada básica",
				"stackable": false,
				"equippable": true,
				"equipment_slot": "weapon",
				"stats": {"attack": 10}
			}
		_:
			return {}

# Métodos de gestão de ouro
func add_gold(amount: int):
	gold += amount
	EventBus.gold_changed.emit(entity, gold)

func remove_gold(amount: int) -> bool:
	if gold >= amount:
		gold -= amount
		EventBus.gold_changed.emit(entity, gold)
		return true
	return false

func has_gold(amount: int) -> bool:
	return gold >= amount

# Override de métodos base
func get_save_data() -> Dictionary:
	var data = super.get_save_data()
	
	data.merge({
		"items": items,
		"equipped_items": equipped_items,
		"gold": gold,
		"max_slots": max_slots
	})
	
	return data

func load_save_data(data: Dictionary):
	super.load_save_data(data)
	
	if data.has("items"):
		items = data["items"]
	
	if data.has("equipped_items"):
		equipped_items = data["equipped_items"]
	
	if data.has("gold"):
		gold = data["gold"]
	
	if data.has("max_slots"):
		max_slots = data["max_slots"]
		items.resize(max_slots)

# Métodos utilitários
func get_all_items() -> Array[Dictionary]:
	var all_items = []
	for item in items:
		if not item.is_empty() and item.has("id"):
			all_items.append(item)
	return all_items

func get_equipped_items() -> Dictionary:
	return equipped_items.duplicate()

func is_slot_empty(slot_index: int) -> bool:
	if slot_index < 0 or slot_index >= max_slots:
		return false
	return items[slot_index].is_empty() or not items[slot_index].has("id")

func get_item_at_slot(slot_index: int) -> Dictionary:
	if slot_index < 0 or slot_index >= max_slots:
		return {}
	return items[slot_index].duplicate()

func clear_inventory():
	for i in range(max_slots):
		items[i] = {}
	
	for slot in equipment_slots:
		if equipped_items[slot].has("id"):
			unequip_item(slot)
