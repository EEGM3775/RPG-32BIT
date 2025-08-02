extends Node
# SaveManager (AutoLoad) - Sistema de Salvamento e Carregamento
# Não usar class_name para evitar conflito com AutoLoad

# ===== SISTEMA DE SALVAMENTO E CARREGAMENTO =====

const SAVE_FILE_PATH = "user://savegame.dat"
const ENCRYPTION_PASSWORD = "rpg32bit_save_key"
const SAVE_VERSION = "1.0"

var current_save_data: Dictionary = {}
var auto_save_timer: Timer
var auto_save_enabled: bool = true
var auto_save_interval: float = 300.0  # 5 minutos

signal save_completed(success: bool)
signal load_completed(success: bool)
signal auto_save_triggered()

func _ready():
	setup_auto_save()
	connect_events()
	print("SaveManager inicializado")

func setup_auto_save():
	auto_save_timer = Timer.new()
	auto_save_timer.name = "AutoSaveTimer"
	auto_save_timer.wait_time = auto_save_interval
	auto_save_timer.timeout.connect(_auto_save)
	auto_save_timer.autostart = false
	add_child(auto_save_timer)
	
	auto_save_enabled = ConfigManager.get_gameplay_setting("auto_save")
	auto_save_interval = ConfigManager.get_gameplay_setting("auto_save_interval")
	
	if auto_save_enabled:
		auto_save_timer.start()

func connect_events():
	EventBus.settings_changed.connect(_on_settings_changed)

func save_game(slot: int = 0) -> bool:
	print("Salvando jogo no slot %d..." % slot)
	
	var save_data = collect_save_data()
	save_data["timestamp"] = Time.get_unix_time_from_system()
	save_data["version"] = SAVE_VERSION
	save_data["slot"] = slot
	save_data["game_time"] = GameManager.game_time
	
	var file_path = get_save_file_path(slot)
	var file = FileAccess.open_encrypted_with_pass(file_path, FileAccess.WRITE, ENCRYPTION_PASSWORD)
	
	if not file:
		push_error("Falha ao abrir arquivo de save: " + file_path)
		save_completed.emit(false)
		return false
	
	var json_string = JSON.stringify(save_data)
	file.store_string(json_string)
	file.close()
	
	current_save_data = save_data
	save_completed.emit(true)
	EventBus.emit_game_saved()
	
	print("Jogo salvo com sucesso no slot %d" % slot)
	return true

func load_game(slot: int = 0) -> bool:
	print("Carregando jogo do slot %d..." % slot)
	
	var file_path = get_save_file_path(slot)
	
	if not FileAccess.file_exists(file_path):
		push_error("Arquivo de save não existe: " + file_path)
		load_completed.emit(false)
		return false
	
	var file = FileAccess.open_encrypted_with_pass(file_path, FileAccess.READ, ENCRYPTION_PASSWORD)
	
	if not file:
		push_error("Falha ao abrir arquivo de save: " + file_path)
		load_completed.emit(false)
		return false
	
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_string)
	
	if parse_result != OK:
		push_error("Falha ao fazer parse do JSON do save")
		load_completed.emit(false)
		return false
	
	var save_data = json.data
	
	# Verificar compatibilidade
	if not is_save_compatible(save_data):
		push_error("Versão do save incompatível")
		load_completed.emit(false)
		return false
	
	apply_save_data(save_data)
	current_save_data = save_data
	
	load_completed.emit(true)
	EventBus.emit_game_loaded()
	
	print("Jogo carregado com sucesso do slot %d" % slot)
	return true

func collect_save_data() -> Dictionary:
	var data = {}
	
	# Dados do player
	var player = GameManager.get_player()
	if player:
		data["player"] = {
			"position": {
				"x": player.global_position.x,
				"y": player.global_position.y
			},
			"health": player.current_health,
			"max_health": player.max_health,
			"level": player.level,
			"experience": player.experience,
			"current_region": player.current_region if player.has_method("get_current_region") else "cidade"
		}
		
		# Inventário
		var inventory_component = player.get_component("inventory") if player.has_method("get_component") else null
		if inventory_component:
			data["inventory"] = serialize_inventory(inventory_component)
		else:
			data["inventory"] = serialize_legacy_inventory(player)
	
	# Dados do mundo
	var region_manager = get_tree().get_first_node_in_group("region_manager")
	if region_manager:
		data["world"] = {
			"current_region": region_manager.current_region,
			"visited_regions": region_manager.visited_regions if region_manager.has_method("get_visited_regions") else [],
			"region_states": serialize_region_states(region_manager)
		}
	
	# Dados de NPCs
	data["npcs"] = serialize_npcs()
	
	# Dados de itens no mundo
	data["world_items"] = serialize_world_items()
	
	# Configurações do jogo
	data["settings"] = ConfigManager.current_settings.duplicate(true)
	
	# Tempo de jogo
	data["game_time"] = GameManager.game_time
	
	return data

func apply_save_data(data: Dictionary):
	# Aplicar dados do player
	if data.has("player"):
		apply_player_data(data["player"])
	
	# Aplicar dados do mundo
	if data.has("world"):
		apply_world_data(data["world"])
	
	# Aplicar dados de NPCs
	if data.has("npcs"):
		apply_npc_data(data["npcs"])
	
	# Aplicar itens do mundo
	if data.has("world_items"):
		apply_world_items_data(data["world_items"])
	
	# Aplicar configurações
	if data.has("settings"):
		ConfigManager.current_settings = data["settings"]
		ConfigManager.apply_settings()
	
	# Aplicar tempo de jogo
	if data.has("game_time"):
		GameManager.game_time = data["game_time"]

func serialize_inventory(inventory_component) -> Array:
	var items = []
	for item in inventory_component.items:
		items.append({
			"id": item.id,
			"quantity": item.quantity
		})
	return items

func serialize_legacy_inventory(player) -> Array:
	var items = []
	if player.has_method("get_inventory"):
		var inventory = player.get_inventory()
		for item_name in inventory:
			items.append({
				"id": item_name,
				"quantity": 1
			})
	return items

func serialize_region_states(_region_manager) -> Dictionary:
	var states = {}
	# Implementar serialização de estados de região
	return states

func serialize_npcs() -> Array:
	var npcs_data = []
	var npcs = get_tree().get_nodes_in_group(Constants.GROUP_NPCS)
	
	for npc in npcs:
		if npc.has_method("get_save_data"):
			npcs_data.append(npc.get_save_data())
		else:
			# Dados básicos para NPCs legados
			npcs_data.append({
				"name": npc.npc_name if npc.has("npc_name") else "Unknown",
				"position": {
					"x": npc.global_position.x,
					"y": npc.global_position.y
				}
			})
	
	return npcs_data

func serialize_world_items() -> Array:
	var items_data = []
	var items = get_tree().get_nodes_in_group(Constants.GROUP_ITEMS)
	
	for item in items:
		if not item.collected:
			items_data.append({
				"id": item.get("item_id") if item.has_method("get") else "unknown",
				"position": {
					"x": item.global_position.x,
					"y": item.global_position.y
				},
				"region": item.get("region") if item.has_method("get") else "cidade"
			})
	
	return items_data

func apply_player_data(player_data: Dictionary):
	await get_tree().process_frame  # Aguardar um frame para garantir que o player existe
	
	var player = GameManager.get_player()
	if not player:
		push_error("Player não encontrado ao aplicar dados do save")
		return
	
	# Posição
	if player_data.has("position"):
		var pos_data = player_data["position"]
		player.global_position = Vector2(pos_data.x, pos_data.y)
	
	# Estatísticas
	if player_data.has("health"):
		player.current_health = player_data["health"]
		if player.has_signal("health_changed"):
			player.health_changed.emit(player.current_health, player.max_health)
	
	if player_data.has("level"):
		player.level = player_data["level"]
		if player.has_signal("level_up"):
			player.level_up.emit(player.level)
	
	if player_data.has("experience"):
		player.experience = player_data["experience"]
	
	# Inventário
	if player_data.has("inventory"):
		apply_inventory_data(player, player_data["inventory"])

func apply_inventory_data(player: Node, inventory_data: Array):
	var inventory_component = player.get_component("inventory") if player.has_method("get_component") else null
	
	if inventory_component:
		# Sistema de componentes moderno
		inventory_component.items.clear()
		for item_data in inventory_data:
			inventory_component.add_item(item_data.id, item_data.quantity)
	else:
		# Sistema legado
		if player.has_method("set_inventory"):
			var inventory = []
			for item_data in inventory_data:
				for i in range(item_data.quantity):
					inventory.append(item_data.id)
			player.set_inventory(inventory)

func apply_world_data(world_data: Dictionary):
	var region_manager = get_tree().get_first_node_in_group("region_manager")
	if region_manager and world_data.has("current_region"):
		region_manager.load_region(world_data["current_region"])

func apply_npc_data(_npcs_data: Array):
	# Implementar aplicação de dados de NPCs
	pass

func apply_world_items_data(_items_data: Array):
	# Implementar aplicação de itens do mundo
	pass

func _auto_save():
	if auto_save_enabled and GameManager.is_playing():
		auto_save_triggered.emit()
		save_game(0)  # Auto-save sempre no slot 0

func get_save_file_path(slot: int) -> String:
	if slot == 0:
		return SAVE_FILE_PATH  # Auto-save
	elif slot == -1:
		return "user://debug_save.dat"  # Debug save
	else:
		return "user://savegame_slot_%d.dat" % slot

func is_save_compatible(save_data: Dictionary) -> bool:
	if not save_data.has("version"):
		return false
	
	var _save_version = save_data["version"]
	# Implementar lógica de compatibilidade mais robusta no futuro
	return true

func get_save_info(slot: int) -> Dictionary:
	var file_path = get_save_file_path(slot)
	
	if not FileAccess.file_exists(file_path):
		return {}
	
	var file = FileAccess.open_encrypted_with_pass(file_path, FileAccess.READ, ENCRYPTION_PASSWORD)
	if not file:
		return {}
	
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_string)
	
	if parse_result != OK:
		return {}
	
	var save_data = json.data
	return {
		"timestamp": save_data.get("timestamp", 0),
		"version": save_data.get("version", "unknown"),
		"game_time": save_data.get("game_time", 0),
		"player_level": save_data.get("player", {}).get("level", 1)
	}

func delete_save(slot: int) -> bool:
	var file_path = get_save_file_path(slot)
	
	if FileAccess.file_exists(file_path):
		DirAccess.remove_absolute(file_path)
		return true
	
	return false

func _on_settings_changed(setting_name: String, new_value: Variant):
	if setting_name == "gameplay.auto_save":
		auto_save_enabled = new_value
		if auto_save_enabled:
			auto_save_timer.start()
		else:
			auto_save_timer.stop()
	elif setting_name == "gameplay.auto_save_interval":
		auto_save_interval = new_value
		auto_save_timer.wait_time = auto_save_interval
