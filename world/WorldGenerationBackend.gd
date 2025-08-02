# =============================================================================
# WorldGenerationBackend - Sistema de Geração de Mundo em Background
# =============================================================================
# Este sistema move a geração inicial do mundo para um thread separado,
# proporcionando uma experiência mais suave com tela de loading.
# =============================================================================

extends Node
class_name WorldGenerationBackend

signal generation_started()
signal generation_progress_updated(progress: float, message: String)
signal generation_completed(world_data: Dictionary)
signal generation_failed(error_message: String)

# --- Configurações ---
const WORLD_SEED = 12345
const PREGENERATE_RADIUS = 5
const CHUNK_SIZE = 1024 * 5

# --- Estado da Geração ---
var is_generating: bool = false
var generation_thread: Thread
var generation_mutex: Mutex
var generation_data: Dictionary = {}

# --- Dados de Progresso (thread-safe) ---
var progress_mutex: Mutex
var current_progress: float = 0.0
var current_message: String = ""
var total_chunks: int = 0
var completed_chunks: int = 0

func _ready():
	generation_mutex = Mutex.new()
	progress_mutex = Mutex.new()
	add_to_group("world_backend")

func _exit_tree():
	# Limpar thread se estiver rodando
	if generation_thread and generation_thread.is_alive():
		generation_thread.wait_to_finish()

# =============================================================================
# API PÚBLICA
# =============================================================================

func start_world_generation(world_seed: int = WORLD_SEED) -> void:
	"""Inicia a geração do mundo em background"""
	if is_generating:
		print("⚠️ Geração já está em andamento!")
		return
	
	print("🌍 Iniciando geração de mundo em background...")
	is_generating = true
	
	# Configurar dados da geração
	_setup_generation_data(world_seed)
	
	# Criar e iniciar thread
	generation_thread = Thread.new()
	generation_thread.start(_generate_world_in_thread)
	
	generation_started.emit()

func get_generation_progress() -> Dictionary:
	"""Retorna o progresso atual da geração (thread-safe)"""
	progress_mutex.lock()
	var result = {
		"progress": current_progress,
		"message": current_message,
		"completed": completed_chunks,
		"total": total_chunks,
		"is_generating": is_generating
	}
	progress_mutex.unlock()
	return result

func is_generation_complete() -> bool:
	"""Verifica se a geração foi concluída"""
	return not is_generating and generation_data.has("chunks")

func get_world_data() -> Dictionary:
	"""Retorna os dados do mundo gerado"""
	generation_mutex.lock()
	var result = generation_data.duplicate(true)
	generation_mutex.unlock()
	return result

# =============================================================================
# SETUP E CONFIGURAÇÃO
# =============================================================================

func _setup_generation_data(world_seed: int):
	"""Configura os dados iniciais para a geração"""
	generation_mutex.lock()
	
	generation_data = {
		"seed": world_seed,
		"chunks": {},
		"metadata": {
			"generation_start": Time.get_unix_time_from_system(),
			"world_size": Vector2(
				(PREGENERATE_RADIUS * 2 + 1) * CHUNK_SIZE,
				(PREGENERATE_RADIUS * 2 + 1) * CHUNK_SIZE
			)
		}
	}
	
	# Calcular total de chunks
	total_chunks = (PREGENERATE_RADIUS * 2 + 1) * (PREGENERATE_RADIUS * 2 + 1)
	completed_chunks = 0
	
	generation_mutex.unlock()
	
	_update_progress(0.0, "Preparando geração...")

# =============================================================================
# THREAD DE GERAÇÃO
# =============================================================================

func _generate_world_in_thread():
	"""Função principal executada no thread de geração"""
	print("🧵 Thread de geração iniciada")
	
	var noise = FastNoiseLite.new()
	noise.seed = generation_data.seed
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.05
	noise.fractal_octaves = 2
	
	var chunks_generated = {}
	var chunk_count = 0
	
	# Gerar todos os chunks
	for x in range(-PREGENERATE_RADIUS, PREGENERATE_RADIUS + 1):
		for y in range(-PREGENERATE_RADIUS, PREGENERATE_RADIUS + 1):
			var chunk_pos = Vector2i(x, y)
			
			# Atualizar progresso
			var progress = float(chunk_count) / float(total_chunks) * 100.0
			var stage_message = _get_generation_stage_message(progress)
			_update_progress(progress, stage_message)
			
			# Gerar dados do chunk
			var chunk_data = _generate_chunk_data(chunk_pos, noise)
			chunks_generated[chunk_pos] = chunk_data
			
			chunk_count += 1
			completed_chunks = chunk_count
			
			# Pequena pausa para não sobrecarregar o sistema
			OS.delay_msec(1)
	
	# Finalizar geração
	generation_mutex.lock()
	generation_data.chunks = chunks_generated
	generation_data.metadata.generation_end = Time.get_unix_time_from_system()
	generation_data.metadata.total_chunks = chunks_generated.size()
	generation_mutex.unlock()
	
	_update_progress(100.0, "Mundo pronto!")
	
	# Notificar conclusão na thread principal
	call_deferred("_on_generation_completed")
	
	print("✅ Thread de geração concluída - %d chunks gerados" % chunks_generated.size())

func _generate_chunk_data(chunk_pos: Vector2i, noise: FastNoiseLite) -> Dictionary:
	"""Gera os dados de um chunk (versão simplificada para thread)"""
	var chunk_data = {
		"terrain_type": "grass",
		"objects": [],
		"position": chunk_pos
	}
	
	# 1. Gerar tipo de terreno
	var terrain_noise = noise.get_noise_2d(chunk_pos.x, chunk_pos.y)
	chunk_data.terrain_type = _get_terrain_type_from_noise(terrain_noise)
	
	# 2. Gerar objetos
	var rng = RandomNumberGenerator.new()
	rng.seed = (chunk_pos.x * 1000 + chunk_pos.y) + generation_data.seed
	
	var object_count = rng.randi_range(10, 25)
	
	for i in range(object_count):
		var obj_type_roll = rng.randf()
		var object_type: String
		
		if obj_type_roll < 0.6: object_type = "tree"
		elif obj_type_roll < 0.9: object_type = "rock"
		else: object_type = "building"
		
		# Escolher variante
		var variant: String = ""
		match object_type:
			"tree":
				var tree_types = ["oak", "pine", "birch", "willow"]
				variant = tree_types[rng.randi() % tree_types.size()]
			"rock":
				var rock_types = ["boulder", "crystal", "small", "granite"]
				variant = rock_types[rng.randi() % rock_types.size()]
			"building":
				variant = "cottage"
		
		var object_data = {
			"type": object_type,
			"position": Vector2(
				rng.randf_range(32, CHUNK_SIZE - 32), 
				rng.randf_range(32, CHUNK_SIZE - 32)
			),
			"variant": variant
		}
		chunk_data.objects.append(object_data)
	
	return chunk_data

# =============================================================================
# FUNÇÕES AUXILIARES
# =============================================================================

func _update_progress(progress: float, message: String):
	"""Atualiza o progresso de forma thread-safe"""
	progress_mutex.lock()
	current_progress = progress
	current_message = message
	progress_mutex.unlock()
	
	# Emitir sinal na thread principal
	call_deferred("_emit_progress_signal", progress, message)

func _emit_progress_signal(progress: float, message: String):
	"""Emite o sinal de progresso na thread principal"""
	generation_progress_updated.emit(progress, message)

func _get_generation_stage_message(progress: float) -> String:
	"""Retorna mensagem baseada no estágio da geração"""
	if progress < 25:
		return "🏗️ Moldando terreno..."
	elif progress < 50:
		return "🌱 Plantando vegetação..."
	elif progress < 75:
		return "🏢 Construindo estruturas..."
	else:
		return "✨ Finalizando detalhes..."

func _get_terrain_type_from_noise(noise_value: float) -> String:
	"""Converte valor de ruído em tipo de terreno"""
	if noise_value > 0.4: return "stone"
	if noise_value > 0.1: return "dirt"
	if noise_value < -0.2: return "water"
	return "grass"

func _on_generation_completed():
	"""Callback executado na thread principal quando a geração termina"""
	is_generating = false
	
	if generation_thread and generation_thread.is_alive():
		generation_thread.wait_to_finish()
	
	var world_data = get_world_data()
	generation_completed.emit(world_data)
	
	print("🌍 Geração de mundo concluída!")
	print("   - Chunks gerados: %d" % world_data.chunks.size())
	print("   - Tamanho do mundo: %.1fkm x %.1fkm" % [
		world_data.metadata.world_size.x / 1000.0,
		world_data.metadata.world_size.y / 1000.0
	])

# =============================================================================
# INTEGRAÇÃO COM CHUNK MANAGER
# =============================================================================

func apply_to_chunk_manager(chunk_manager: ChunkManager):
	"""Aplica os dados gerados ao ChunkManager"""
	if not is_generation_complete():
		print("❌ Geração ainda não foi concluída!")
		return false
	
	var world_data = get_world_data()
	
	print("🔄 Aplicando dados do mundo ao ChunkManager...")
	
	# Transferir dados para o ChunkManager
	chunk_manager.world_seed = world_data.seed
	
	for chunk_pos in world_data.chunks:
		var chunk_data = world_data.chunks[chunk_pos]
		
		# Registrar no histórico
		chunk_manager.generated_chunks_history[chunk_pos] = {
			"generated_at": world_data.metadata.generation_start,
			"terrain_type": chunk_data.terrain_type
		}
		
		# Salvar no cache
		chunk_manager.chunk_cache[chunk_pos] = chunk_data
	
	print("✅ %d chunks transferidos para o ChunkManager" % world_data.chunks.size())
	return true
