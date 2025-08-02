# ===== CONFIGURAÇÃO DE INPUT PARA MAINCHARACTERSYSTEM =====
# Mapeamento de controles para movimento 2.5D e ações do personagem principal

extends Resource
class_name MainCharacterInputConfig

# ===== MAPEAMENTO DE AÇÕES =====
const INPUT_ACTIONS = {
	# Movimento básico (WASD + Setas)
	"move_up": [KEY_W, KEY_UP],
	"move_down": [KEY_S, KEY_DOWN],
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	
	# Modificadores de movimento
	"run": [KEY_SHIFT],
	"walk_slow": [KEY_CTRL],
	
	# Ações especiais
	"jump": [KEY_SPACE],
	"climb": [KEY_C],
	"interact": [KEY_E],
	"crouch": [KEY_X],
	
	# Ações de combate
	"attack": [KEY_J, MOUSE_BUTTON_LEFT],
	"cast_spell": [KEY_K, MOUSE_BUTTON_RIGHT],
	"block": [KEY_L],
	
	# Controles de câmera
	"camera_zoom_in": [KEY_EQUAL, MOUSE_BUTTON_WHEEL_UP],
	"camera_zoom_out": [KEY_MINUS, MOUSE_BUTTON_WHEEL_DOWN],
	
	# Debug e utilitários
	"debug_toggle": [KEY_F1],
	"pause": [KEY_ESCAPE],
	"screenshot": [KEY_F12]
}

# ===== CONFIGURAÇÃO AUTOMÁTICA =====

# Configurar input map automaticamente
static func setup_input_map():
	print("Configurando Input Map para MainCharacterSystem...")
	
	for action_name in INPUT_ACTIONS.keys():
		var keys = INPUT_ACTIONS[action_name]
		
		# Adicionar ação se não existir
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		else:
			# Limpar eventos existentes
			InputMap.action_erase_events(action_name)
		
		# Adicionar eventos de teclado/mouse
		for key in keys:
			var event = null
			
			if key >= KEY_SPACE and key <= KEY_ASCIITILDE:
				# Evento de teclado
				event = InputEventKey.new()
				event.keycode = key
			elif key >= MOUSE_BUTTON_LEFT and key <= MOUSE_BUTTON_WHEEL_RIGHT:
				# Evento de mouse
				event = InputEventMouseButton.new()
				event.button_index = key
			
			if event:
				InputMap.action_add_event(action_name, event)
	
	print("Input Map configurado com sucesso!")
	print_input_summary()

# Mostrar resumo dos controles
static func print_input_summary():
	print("\n=== CONTROLES DO PERSONAGEM PRINCIPAL ===")
	print("MOVIMENTO:")
	print("  WASD/Setas - Movimento em 8 direções")
	print("  Shift - Correr")
	print("  Ctrl - Andar devagar")
	print("")
	print("AÇÕES:")
	print("  Espaço - Pular")
	print("  C - Escalar")
	print("  E - Interagir")
	print("  X - Agachar/Rastejar")
	print("")
	print("COMBATE:")
	print("  J/Mouse Esq - Atacar")
	print("  K/Mouse Dir - Conjurar")
	print("  L - Bloquear")
	print("")
	print("CÂMERA:")
	print("  +/Scroll Up - Zoom In")
	print("  -/Scroll Down - Zoom Out")
	print("")
	print("SISTEMA:")
	print("  F1 - Toggle Debug")
	print("  Esc - Pausar")
	print("  F12 - Screenshot")
	print("========================================")

# Verificar se todas as ações estão configuradas
static func validate_input_map() -> bool:
	var all_valid = true
	
	for action_name in INPUT_ACTIONS.keys():
		if not InputMap.has_action(action_name):
			print("ERRO: Ação não encontrada: ", action_name)
			all_valid = false
		else:
			var events = InputMap.action_get_events(action_name)
			if events.is_empty():
				print("AVISO: Ação sem eventos: ", action_name)
	
	return all_valid

# ===== CONFIGURAÇÕES ALTERNATIVAS =====

# Configuração para AZERTY (teclado francês)
static func setup_azerty_layout():
	INPUT_ACTIONS["move_up"] = [KEY_Z, KEY_UP]
	INPUT_ACTIONS["move_down"] = [KEY_S, KEY_DOWN]
	INPUT_ACTIONS["move_left"] = [KEY_Q, KEY_LEFT]
	INPUT_ACTIONS["move_right"] = [KEY_D, KEY_RIGHT]
	setup_input_map()

# Configuração para canhoto
static func setup_left_handed_layout():
	INPUT_ACTIONS["move_up"] = [KEY_I, KEY_UP]
	INPUT_ACTIONS["move_down"] = [KEY_K, KEY_DOWN]
	INPUT_ACTIONS["move_left"] = [KEY_J, KEY_LEFT]
	INPUT_ACTIONS["move_right"] = [KEY_L, KEY_RIGHT]
	INPUT_ACTIONS["run"] = [KEY_CTRL]
	INPUT_ACTIONS["attack"] = [KEY_W, MOUSE_BUTTON_LEFT]
	INPUT_ACTIONS["cast_spell"] = [KEY_A, MOUSE_BUTTON_RIGHT]
	setup_input_map()

# Configuração para gamepad
static func setup_gamepad_support():
	print("Configurando suporte a gamepad...")
	
	var gamepad_actions = {
		"move_up": JOY_BUTTON_DPAD_UP,
		"move_down": JOY_BUTTON_DPAD_DOWN,
		"move_left": JOY_BUTTON_DPAD_LEFT,
		"move_right": JOY_BUTTON_DPAD_RIGHT,
		"run": JOY_BUTTON_RIGHT_SHOULDER,
		"jump": JOY_BUTTON_A,
		"climb": JOY_BUTTON_Y,
		"interact": JOY_BUTTON_X,
		"attack": JOY_BUTTON_RIGHT_SHOULDER,
		"cast_spell": JOY_BUTTON_LEFT_SHOULDER,
		"pause": JOY_BUTTON_START
	}
	
	for action in gamepad_actions.keys():
		if InputMap.has_action(action):
			var event = InputEventJoypadButton.new()
			event.button_index = gamepad_actions[action]
			InputMap.action_add_event(action, event)
	
	# Configurar analógicos
	_setup_analog_sticks()

static func _setup_analog_sticks():
	# Stick esquerdo para movimento
	var move_actions = ["move_up", "move_down", "move_left", "move_right"]
	var axes = [JOY_AXIS_LEFT_Y, JOY_AXIS_LEFT_Y, JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_X]
	var values = [-1.0, 1.0, -1.0, 1.0]
	
	for i in range(move_actions.size()):
		if InputMap.has_action(move_actions[i]):
			var event = InputEventJoypadMotion.new()
			event.axis = axes[i]
			event.axis_value = values[i]
			InputMap.action_add_event(move_actions[i], event)

# ===== PERSONALIZAÇÃO DINÂMICA =====

# Permitir ao jogador remapear controles
static func remap_action(action_name: String, new_key: int):
	if not InputMap.has_action(action_name):
		print("Ação não existe: ", action_name)
		return false
	
	# Limpar eventos existentes
	InputMap.action_erase_events(action_name)
	
	# Adicionar novo evento
	var event = InputEventKey.new()
	event.keycode = new_key
	InputMap.action_add_event(action_name, event)
	
	print("Ação '", action_name, "' remapeada para: ", OS.get_keycode_string(new_key))
	return true

# Salvar configuração personalizada
static func save_custom_input_config(file_path: String = "user://input_config.save"):
	var config = ConfigFile.new()
	
	for action_name in INPUT_ACTIONS.keys():
		if InputMap.has_action(action_name):
			var events = InputMap.action_get_events(action_name)
			var event_data = []
			
			for event in events:
				if event is InputEventKey:
					event_data.append({"type": "key", "keycode": event.keycode})
				elif event is InputEventMouseButton:
					event_data.append({"type": "mouse", "button": event.button_index})
			
			config.set_value("input", action_name, event_data)
	
	config.save(file_path)
	print("Configuração de input salva em: ", file_path)

# Carregar configuração personalizada
static func load_custom_input_config(file_path: String = "user://input_config.save"):
	var config = ConfigFile.new()
	
	if config.load(file_path) != OK:
		print("Não foi possível carregar configuração: ", file_path)
		return false
	
	for action_name in INPUT_ACTIONS.keys():
		if config.has_section_key("input", action_name):
			var event_data = config.get_value("input", action_name)
			
			# Limpar eventos existentes
			if InputMap.has_action(action_name):
				InputMap.action_erase_events(action_name)
			else:
				InputMap.add_action(action_name)
			
			# Adicionar eventos salvos
			for data in event_data:
				var event = null
				
				if data.type == "key":
					event = InputEventKey.new()
					event.keycode = data.keycode
				elif data.type == "mouse":
					event = InputEventMouseButton.new()
					event.button_index = data.button
				
				if event:
					InputMap.action_add_event(action_name, event)
	
	print("Configuração de input carregada de: ", file_path)
	return true

# ===== FUNÇÕES DE UTILIDADE =====

# Obter nome legível de uma tecla
static func get_key_name(keycode: int) -> String:
	return OS.get_keycode_string(keycode)

# Obter todas as teclas associadas a uma ação
static func get_action_keys(action_name: String) -> Array[String]:
	var key_names: Array[String] = []
	
	if InputMap.has_action(action_name):
		var events = InputMap.action_get_events(action_name)
		for event in events:
			if event is InputEventKey:
				key_names.append(get_key_name(event.keycode))
			elif event is InputEventMouseButton:
				key_names.append("Mouse " + str(event.button_index))
	
	return key_names

# Verificar se há conflitos de input
static func check_input_conflicts() -> Dictionary:
	var conflicts = {}
	var key_usage = {}
	
	# Mapear uso de cada tecla
	for action_name in INPUT_ACTIONS.keys():
		if InputMap.has_action(action_name):
			var events = InputMap.action_get_events(action_name)
			for event in events:
				var key_id = ""
				if event is InputEventKey:
					key_id = "key_" + str(event.keycode)
				elif event is InputEventMouseButton:
					key_id = "mouse_" + str(event.button_index)
				
				if key_id != "":
					if key_id not in key_usage:
						key_usage[key_id] = []
					key_usage[key_id].append(action_name)
	
	# Encontrar conflitos
	for key_id in key_usage.keys():
		if key_usage[key_id].size() > 1:
			conflicts[key_id] = key_usage[key_id]
	
	return conflicts

# Resetar para configuração padrão
static func reset_to_default():
	print("Resetando input map para configuração padrão...")
	setup_input_map()

# ===== INICIALIZAÇÃO AUTOMÁTICA =====

# Esta função deve ser chamada no _ready() do main ou autoload
static func initialize():
	print("Inicializando MainCharacterInputConfig...")
	
	# Tentar carregar configuração personalizada primeiro
	if not load_custom_input_config():
		# Se não houver, usar configuração padrão
		setup_input_map()
	
	# Adicionar suporte a gamepad se disponível
	setup_gamepad_support()
	
	# Validar configuração
	if validate_input_map():
		print("Input Map validado com sucesso!")
	else:
		print("AVISO: Problemas encontrados no Input Map")
	
	# Verificar conflitos
	var conflicts = check_input_conflicts()
	if not conflicts.is_empty():
		print("AVISO: Conflitos de input detectados: ", conflicts)
