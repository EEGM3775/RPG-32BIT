extends Node

# ===== SISTEMA DE EVENTOS GLOBAL =====
# EventBus centralizado para comunicação desacoplada entre sistemas

# === EVENTOS DO PLAYER (APENAS OS UTILIZADOS) ===
signal player_health_changed(current_health: int, max_health: int)
signal player_level_up(new_level: int)
signal player_region_changed(from_region: String, to_region: String)
signal player_spawned(player_node: Node)
signal player_died()

# === EVENTOS DE ENTIDADES ===
signal entity_spawned(entity_node: Node)

# === EVENTOS DE UI (BÁSICOS) ===
signal notification_shown(message: String, type: String)
signal ui_screen_opened(screen_name: String)
signal ui_screen_closed(screen_name: String)

# === EVENTOS DE CONFIGURAÇÕES ===
signal settings_changed(setting_path: String, new_value: Variant)

# === EVENTOS DE JOGO ===
signal game_saved()
signal game_loaded()
signal game_paused()

# ===== FUNÇÕES DE CONVENIÊNCIA =====

func emit_notification(message: String, type: String = "info"):
	self.notification_shown.emit(message, type)
	print("[EVENT] Notificação: ", message)

func emit_player_health_changed(current: int, max_val: int):
	self.player_health_changed.emit(current, max_val)
	print("[EVENT] Player HP: ", current, "/", max_val)

func emit_player_level_up(new_level: int):
	self.player_level_up.emit(new_level)
	print("[EVENT] Player Level Up: ", new_level)

func emit_player_spawned(player_node: Node):
	self.player_spawned.emit(player_node)
	print("[EVENT] Player spawned: ", player_node.name)

func emit_settings_changed(setting_path: String, new_value: Variant):
	self.settings_changed.emit(setting_path, new_value)
	print("[EVENT] Settings changed: ", setting_path, " = ", new_value)

func emit_player_died():
	self.player_died.emit()
	print("[EVENT] Player died")

func emit_ui_screen_opened(screen_name: String):
	self.ui_screen_opened.emit(screen_name)
	print("[EVENT] UI screen opened: ", screen_name)

func emit_ui_screen_closed(screen_name: String):
	self.ui_screen_closed.emit(screen_name)
	print("[EVENT] UI screen closed: ", screen_name)

func emit_game_saved():
	self.game_saved.emit()
	print("[EVENT] Game saved")

func emit_game_loaded():
	self.game_loaded.emit()
	print("[EVENT] Game loaded")

func emit_game_paused():
	self.game_paused.emit()
	print("[EVENT] Game paused")

func emit_entity_spawned(entity_node: Node):
	self.entity_spawned.emit(entity_node)
	print("[EVENT] Entity spawned: ", entity_node.name)

func connect_player_events(player: Node):
	if player.has_signal("health_changed"):
		player.health_changed.connect(emit_player_health_changed)
	if player.has_signal("level_up"):
		player.level_up.connect(emit_player_level_up)
	if player.has_signal("region_changed"):
		player.region_changed.connect(self.player_region_changed.emit)

func _ready():
	print("EventBus inicializado!")
