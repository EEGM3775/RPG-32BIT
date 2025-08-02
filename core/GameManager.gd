extends Node

# ===== GERENCIADOR PRINCIPAL DO JOGO =====
# Controla o estado global do jogo e coordena sistemas

enum GameState {
	MAIN_MENU,
	LOADING,
	PLAYING,
	PAUSED,
	INVENTORY,
	DIALOGUE,
	GAME_OVER
}

var current_state: GameState = GameState.MAIN_MENU
var previous_state: GameState = GameState.MAIN_MENU

var player: Node
var ui_manager: Node
var save_manager: Node
var audio_manager: Node

var game_time: float = 0.0
var is_paused: bool = false
var debug_mode: bool = false

signal state_changed(from_state: GameState, to_state: GameState)
signal game_started()
signal game_ended()

func _ready():
	name = "GameManager"
	setup_managers()
	connect_events()
	print("GameManager inicializado - Gerenciador principal ativo")

func _process(delta):
	if current_state == GameState.PLAYING and not is_paused:
		game_time += delta

func setup_managers():
	# Usar SaveManager do autoload
	save_manager = SaveManager
	
	# UI Manager será criado quando necessário
	setup_debug_mode()

func setup_debug_mode():
	debug_mode = ConfigManager.get_setting("debug.debug_mode", false)
	
	if debug_mode:
		print("Debug mode ativado")

func connect_events():
	EventBus.player_spawned.connect(_on_player_spawned)
	EventBus.player_died.connect(_on_player_died)
	EventBus.ui_screen_opened.connect(_on_ui_screen_opened)
	EventBus.ui_screen_closed.connect(_on_ui_screen_closed)
	EventBus.game_saved.connect(_on_game_saved)
	EventBus.game_loaded.connect(_on_game_loaded)

func change_state(new_state: GameState):
	if current_state == new_state:
		return
	
	var old_state = current_state
	previous_state = current_state
	current_state = new_state
	
	_on_state_changed(old_state, new_state)
	state_changed.emit(old_state, new_state)
	
	print("Game state changed: %s -> %s" % [GameState.keys()[old_state], GameState.keys()[new_state]])

func _on_state_changed(_from: GameState, to: GameState):
	match to:
		GameState.PLAYING:
			get_tree().paused = false
			is_paused = false
		
		GameState.PAUSED:
			get_tree().paused = true
			is_paused = true
			EventBus.emit_game_paused()
		
		GameState.INVENTORY:
			get_tree().paused = true
			is_paused = true
		
		GameState.DIALOGUE:
			get_tree().paused = true
			is_paused = true
		
		GameState.GAME_OVER:
			get_tree().paused = true
			is_paused = true

func start_new_game():
	print("Iniciando novo jogo...")
	change_state(GameState.LOADING)
	
	# Carregar cena principal do jogo
	get_tree().change_scene_to_file("res://main/Main.tscn")
	
	change_state(GameState.PLAYING)
	game_started.emit()

func load_game(slot: int = 0):
	print("Carregando jogo do slot %d..." % slot)
	change_state(GameState.LOADING)
	
	if save_manager.load_game(slot):
		change_state(GameState.PLAYING)
	else:
		change_state(GameState.MAIN_MENU)
		EventBus.emit_notification("Erro ao carregar o jogo", "error")

func save_game(slot: int = 0):
	if current_state != GameState.PLAYING:
		return false
	
	return save_manager.save_game(slot)

func pause_game():
	if current_state == GameState.PLAYING:
		change_state(GameState.PAUSED)

func resume_game():
	if current_state == GameState.PAUSED:
		change_state(GameState.PLAYING)

func toggle_pause():
	if current_state == GameState.PLAYING:
		pause_game()
	elif current_state == GameState.PAUSED:
		resume_game()

func quit_to_menu():
	print("Voltando ao menu principal...")
	change_state(GameState.LOADING)
	
	get_tree().change_scene_to_file("res://ui/screens/MainMenu.tscn")
	
	change_state(GameState.MAIN_MENU)

func quit_game():
	print("Encerrando jogo...")
	
	# Auto-save se estiver jogando
	if current_state == GameState.PLAYING and ConfigManager.get_gameplay_setting("auto_save"):
		save_game(0)
	
	game_ended.emit()
	get_tree().quit()

func _input(event):
	if event.is_action_pressed("pause"):
		match current_state:
			GameState.PLAYING:
				pause_game()
			GameState.PAUSED:
				resume_game()
	
	# Debug shortcuts
	if debug_mode and event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_F1:
				toggle_debug_overlay()
			KEY_F2:
				reload_current_scene()
			KEY_F3:
				_debug_save_game()

func toggle_debug_overlay():
	if debug_mode:
		# Toggle debug UI
		pass

func reload_current_scene():
	if debug_mode:
		print("Recarregando cena atual...")
		get_tree().reload_current_scene()

func _debug_save_game():
	if debug_mode and current_state == GameState.PLAYING:
		save_game(-1)  # Debug save slot
		EventBus.emit_notification("Debug save criado", "info")

# === CALLBACKS DE EVENTOS ===

func _on_player_spawned(player_node: Node):
	player = player_node
	print("Player registrado no GameManager")

func _on_player_died():
	print("Player morreu - mudando para Game Over")
	change_state(GameState.GAME_OVER)

func _on_ui_screen_opened(screen_name: String):
	match screen_name:
		"inventory":
			if current_state == GameState.PLAYING:
				change_state(GameState.INVENTORY)
		"dialogue":
			if current_state == GameState.PLAYING:
				change_state(GameState.DIALOGUE)

func _on_ui_screen_closed(screen_name: String):
	match screen_name:
		"inventory":
			if current_state == GameState.INVENTORY:
				change_state(GameState.PLAYING)
		"dialogue":
			if current_state == GameState.DIALOGUE:
				change_state(GameState.PLAYING)

func _on_game_saved():
	EventBus.emit_notification("Jogo salvo com sucesso", "success")

func _on_game_loaded():
	EventBus.emit_notification("Jogo carregado com sucesso", "success")

# === MÉTODOS UTILITÁRIOS ===

func get_game_time_formatted() -> String:
	var hours = int(game_time) / 3600.0
	var minutes = (int(game_time) % 3600) / 60.0
	var seconds = int(game_time) % 60
	return "%02d:%02d:%02d" % [int(hours), int(minutes), seconds]

func is_playing() -> bool:
	return current_state == GameState.PLAYING

func is_game_paused() -> bool:
	return is_paused

func get_player() -> Node:
	return player

func register_player(player_node: Node):
	player = player_node
	EventBus.emit_player_spawned(player_node)
