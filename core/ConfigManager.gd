extends Node

# ===== GERENCIADOR DE CONFIGURAÇÕES =====
# Sistema centralizado para configurações do jogo

const SETTINGS_FILE_PATH = "user://settings.cfg"

# ===== CONFIGURAÇÕES PADRÃO =====
var default_settings = {
	"graphics": {
		"fullscreen": false,
		"vsync": true,
		"pixel_perfect": true,
		"resolution": "1920x1080",
		"window_mode": "windowed"
	},
	"audio": {
		"master_volume": 1.0,
		"music_volume": 0.8,
		"sfx_volume": 1.0,
		"ui_volume": 0.9
	},
	"gameplay": {
		"auto_save": true,
		"auto_save_interval": 300,
		"difficulty": "normal",
		"show_damage_numbers": true,
		"show_fps": false
	},
	"controls": {
		"move_up": "w",
		"move_down": "s",
		"move_left": "a",
		"move_right": "d",
		"interact": "space",
		"inventory": "i",
		"pause": "escape"
	},
	"debug": {
		"debug_mode": false,
		"show_collision": false,
		"show_fps": false,
		"log_level": "info"
	}
}

var current_settings: Dictionary = {}

func _ready():
	name = "ConfigManager"
	load_settings()
	apply_settings()
	print("ConfigManager inicializado - Sistema de configurações ativo")

func load_settings():
	current_settings = default_settings.duplicate(true)
	
	var config = ConfigFile.new()
	var err = config.load(SETTINGS_FILE_PATH)
	
	if err == OK:
		# Carregar configurações salvas
		for section in config.get_sections():
			if not current_settings.has(section):
				current_settings[section] = {}
			
			for key in config.get_section_keys(section):
				current_settings[section][key] = config.get_value(section, key)
		
		print("Configurações carregadas de: ", SETTINGS_FILE_PATH)
	else:
		print("Usando configurações padrão")

func save_settings():
	var config = ConfigFile.new()
	
	for section_name in current_settings.keys():
		var section = current_settings[section_name]
		for key in section.keys():
			config.set_value(section_name, key, section[key])
	
	var err = config.save(SETTINGS_FILE_PATH)
	if err == OK:
		print("Configurações salvas com sucesso")
	else:
		push_error("Erro ao salvar configurações: " + str(err))

func get_setting(path: String, default_value: Variant = null) -> Variant:
	var keys = path.split(".")
	var current = current_settings
	
	for key in keys:
		if current.has(key):
			current = current[key]
		else:
			return default_value
	
	return current

func set_setting(path: String, value: Variant):
	var keys = path.split(".")
	var current = current_settings
	
	# Navegar até o penúltimo nível
	for i in range(keys.size() - 1):
		var key = keys[i]
		if not current.has(key):
			current[key] = {}
		current = current[key]
	
	# Definir o valor final
	current[keys[-1]] = value
	
	# Aplicar configuração imediatamente
	apply_single_setting(path, value)
	
	# Emitir evento
	EventBus.emit_settings_changed(path, value)
	
	# Auto-save
	save_settings()

func apply_settings():
	# Aplicar configurações gráficas
	apply_graphics_settings()
	apply_audio_settings()
	apply_input_settings()

func apply_graphics_settings():
	var graphics = current_settings.graphics
	
	# Fullscreen
	if graphics.fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	
	# VSync
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if graphics.vsync else DisplayServer.VSYNC_DISABLED
	)
	
	# Resolução
	if not graphics.fullscreen and graphics.has("resolution"):
		var resolution_parts = graphics.resolution.split("x")
		if resolution_parts.size() == 2:
			var width = resolution_parts[0].to_int()
			var height = resolution_parts[1].to_int()
			DisplayServer.window_set_size(Vector2i(width, height))

func apply_audio_settings():
	var audio = current_settings.audio
	
	# Volume master
	AudioServer.set_bus_volume_db(
		AudioServer.get_bus_index("Master"),
		linear_to_db(audio.master_volume)
	)
	
	# Volume música
	var music_bus = AudioServer.get_bus_index("Music")
	if music_bus != -1:
		AudioServer.set_bus_volume_db(music_bus, linear_to_db(audio.music_volume))
	
	# Volume SFX
	var sfx_bus = AudioServer.get_bus_index("SFX")
	if sfx_bus != -1:
		AudioServer.set_bus_volume_db(sfx_bus, linear_to_db(audio.sfx_volume))

func apply_input_settings():
	# Aplicar mapeamento de controles
	var controls = current_settings.controls
	for action in controls.keys():
		remap_input_action(action, controls[action])

func apply_single_setting(path: String, value: Variant):
	var parts = path.split(".")
	if parts.size() != 2:
		return
	
	var section = parts[0]
	var key = parts[1]
	
	match section:
		"graphics":
			apply_graphics_setting(key, value)
		"audio":
			apply_audio_setting(key, value)
		"controls":
			remap_input_action(key, value)

func apply_graphics_setting(key: String, value: Variant):
	match key:
		"fullscreen":
			if value:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			else:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		"vsync":
			DisplayServer.window_set_vsync_mode(
				DisplayServer.VSYNC_ENABLED if value else DisplayServer.VSYNC_DISABLED
			)

func apply_audio_setting(key: String, value: Variant):
	match key:
		"master_volume":
			AudioServer.set_bus_volume_db(
				AudioServer.get_bus_index("Master"),
				linear_to_db(value)
			)
		"music_volume":
			var bus = AudioServer.get_bus_index("Music")
			if bus != -1:
				AudioServer.set_bus_volume_db(bus, linear_to_db(value))
		"sfx_volume":
			var bus = AudioServer.get_bus_index("SFX")
			if bus != -1:
				AudioServer.set_bus_volume_db(bus, linear_to_db(value))

func remap_input_action(action: String, key_string: String):
	if not InputMap.has_action(action):
		return
	
	# Limpar eventos existentes
	InputMap.action_erase_events(action)
	
	# Adicionar novo evento
	var event = InputEventKey.new()
	event.keycode = OS.find_keycode_from_string(key_string.to_upper())
	InputMap.action_add_event(action, event)

func reset_to_defaults():
	current_settings = default_settings.duplicate(true)
	apply_settings()
	save_settings()
	print("Configurações resetadas para o padrão")

func get_graphics_setting(key: String) -> Variant:
	return get_setting("graphics." + key)

func get_audio_setting(key: String) -> Variant:
	return get_setting("audio." + key)

func get_gameplay_setting(key: String) -> Variant:
	return get_setting("gameplay." + key)
