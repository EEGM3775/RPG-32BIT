extends CharacterBody2D
class_name Entity

# ===== CLASSE BASE PARA TODAS AS ENTIDADES =====
# Sistema modular baseado em componentes

signal health_changed(current_health: int, max_health: int)
signal died()
signal spawned()
signal component_added(component: Component)
signal component_removed(component: Component)

@export var entity_name: String = ""
@export var max_health: int = 100
@export var current_health: int = 100

var components: Array[Component] = []
var components_by_type: Dictionary = {}
var is_alive: bool = true
var entity_id: String = ""

func _ready():
	setup_entity()
	add_components()
	connect_signals()
	spawned.emit()
	EventBus.entity_spawned.emit(self)

func setup_entity():
	# Gerar ID único
	entity_id = generate_entity_id()
	
	# Adicionar ao grupo de entidades
	add_to_group(Constants.GROUP_ENTITIES)
	
	# Configurar health inicial
	current_health = max_health

func generate_entity_id() -> String:
	return "%s_%d_%d" % [name, get_instance_id(), Time.get_unix_time_from_system()]

func add_component(component: Component) -> Component:
	if component in components:
		push_warning("Componente já adicionado à entidade: " + component.component_type)
		return component
	
	components.append(component)
	components_by_type[component.component_type] = component
	
	add_child(component)
	component.set_entity(self)
	component.on_entity_ready()
	
	component_added.emit(component)
	
	return component

func remove_component(component_type: String) -> bool:
	var component = get_component(component_type)
	if not component:
		return false
	
	components.erase(component)
	components_by_type.erase(component_type)
	
	component.cleanup()
	component.queue_free()
	
	component_removed.emit(component)
	
	return true

func get_component(component_type: String) -> Component:
	return components_by_type.get(component_type)

func has_component(component_type: String) -> bool:
	return components_by_type.has(component_type)

func get_all_components() -> Array[Component]:
	return components.duplicate()

func take_damage(amount: int, source: Node = null, damage_type: String = "physical"):
	if not is_alive:
		return
	
	var final_damage = calculate_damage_reduction(amount, damage_type)
	
	current_health = max(0, current_health - final_damage)
	health_changed.emit(current_health, max_health)
	
	# Emitir evento global
	EventBus.damage_dealt.emit(source, self, final_damage)
	
	# Verificar morte
	if current_health <= 0:
		die()

func calculate_damage_reduction(base_damage: int, damage_type: String) -> int:
	var final_damage = base_damage
	
	# Aplicar redução de dano de componentes
	for component in components:
		if component.has_method("modify_incoming_damage"):
			final_damage = component.modify_incoming_damage(final_damage, damage_type)
	
	return max(1, final_damage)  # Sempre pelo menos 1 de dano

func heal(amount: int, source: Node = null):
	if not is_alive:
		return
	
	var old_health = current_health
	current_health = min(max_health, current_health + amount)
	
	if current_health != old_health:
		health_changed.emit(current_health, max_health)
		
		# Emitir evento de cura
		EventBus.entity_healed.emit(self, amount, source)

func die():
	if not is_alive:
		return
	
	is_alive = false
	
	# Notificar componentes
	for component in components:
		component.on_entity_died()
	
	died.emit()
	EventBus.entity_died.emit(self)
	
	# Marcar para remoção após um frame
	call_deferred("queue_free")

func revive(health_amount: int = -1):
	if is_alive:
		return
	
	is_alive = true
	
	if health_amount > 0:
		current_health = min(max_health, health_amount)
	else:
		current_health = max_health
	
	health_changed.emit(current_health, max_health)
	EventBus.entity_revived.emit(self)

func set_max_health(new_max_health: int):
	var old_max = max_health
	max_health = new_max_health
	
	# Ajustar vida atual proporcionalmente
	if old_max > 0:
		current_health = int((float(current_health) / float(old_max)) * float(max_health))
	else:
		current_health = max_health
	
	health_changed.emit(current_health, max_health)

func get_health_percentage() -> float:
	if max_health <= 0:
		return 0.0
	return float(current_health) / float(max_health)

func is_at_full_health() -> bool:
	return current_health >= max_health

func is_dead() -> bool:
	return not is_alive

# Métodos virtuais para override
func add_components():
	# Override em classes filhas para adicionar componentes específicos
	pass

func connect_signals():
	# Override em classes filhas para conectar sinais específicos
	pass

# Métodos de serialização para save/load
func get_save_data() -> Dictionary:
	var data = {
		"entity_id": entity_id,
		"entity_name": entity_name,
		"position": {
			"x": global_position.x,
			"y": global_position.y
		},
		"health": current_health,
		"max_health": max_health,
		"is_alive": is_alive
	}
	
	# Adicionar dados de componentes
	var components_data = {}
	for component in components:
		if component.has_method("get_save_data"):
			components_data[component.component_type] = component.get_save_data()
	
	if not components_data.is_empty():
		data["components"] = components_data
	
	return data

func load_save_data(data: Dictionary):
	if data.has("entity_name"):
		entity_name = data["entity_name"]
	
	if data.has("position"):
		var pos_data = data["position"]
		global_position = Vector2(pos_data.x, pos_data.y)
	
	if data.has("health"):
		current_health = data["health"]
	
	if data.has("max_health"):
		max_health = data["max_health"]
	
	if data.has("is_alive"):
		is_alive = data["is_alive"]
	
	# Carregar dados de componentes
	if data.has("components"):
		var components_data = data["components"]
		for component_type in components_data.keys():
			var component = get_component(component_type)
			if component and component.has_method("load_save_data"):
				component.load_save_data(components_data[component_type])
