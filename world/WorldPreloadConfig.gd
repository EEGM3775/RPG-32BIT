extends Resource
class_name WorldPreloadConfig

# 🗺️ Configurações de Pré-Geração de Mapa Gigante
# Arquivo de configuração para personalizar a geração de mundo

@export_group("Tamanho do Mundo")
@export var pregenerate_radius: int = 10  # Raio inicial (21x21 = 441 chunks)
@export var expansion_radius: int = 15     # Raio para expansão (31x31 = 961 chunks)
@export var chunk_size: int = 10240        # Tamanho de cada chunk (10km)

@export_group("Performance")
@export var chunks_per_frame_preload: int = 3  # Chunks gerados por frame na pré-geração
@export var chunks_per_frame_runtime: int = 1  # Chunks gerados por frame durante jogo
@export var preload_batch_size: int = 50       # Tamanho do lote para processamento

@export_group("Conteúdo")
@export var max_objects_per_chunk: int = 500   # Máximo de objetos por chunk
@export var density_multiplier: float = 1.0    # Multiplicador de densidade de objetos
@export var city_probability: float = 0.3      # Probabilidade de áreas urbanas

@export_group("Otimização")
@export var enable_chunk_caching: bool = true  # Cache de chunks em disco
@export var enable_background_generation: bool = true  # Geração em background
@export var max_memory_chunks: int = 100       # Máximo de chunks na memória

@export_group("Visual")
@export var show_progress_ui: bool = true      # Mostrar tela de progresso
@export var show_debug_info: bool = false     # Mostrar informações de debug
@export var progress_update_interval: int = 50 # Atualizar progresso a cada X chunks

func get_total_chunks() -> int:
	"""Calcula o total de chunks que serão pré-gerados"""
	var diameter = pregenerate_radius * 2 + 1
	return diameter * diameter

func get_world_size_km() -> Vector2:
	"""Retorna o tamanho do mundo em quilômetros"""
	var diameter = pregenerate_radius * 2 + 1
	var world_size_meters = diameter * chunk_size
	return Vector2(world_size_meters / 1000.0, world_size_meters / 1000.0)

func get_estimated_generation_time() -> float:
	"""Estima o tempo de geração em segundos (aproximado)"""
	var total_chunks = get_total_chunks()
	var chunks_per_second = chunks_per_frame_preload * 60.0  # Assumindo 60 FPS
	return total_chunks / chunks_per_second

func get_memory_estimate_mb() -> float:
	"""Estima o uso de memória em MB"""
	var total_chunks = get_total_chunks()
	var objects_per_chunk = max_objects_per_chunk * density_multiplier
	var estimated_mb_per_chunk = (objects_per_chunk * 0.5) / 1024.0  # ~0.5KB por objeto
	return total_chunks * estimated_mb_per_chunk

# Configurações predefinidas
static func get_small_world() -> WorldPreloadConfig:
	var config = WorldPreloadConfig.new()
	config.pregenerate_radius = 5      # 11x11 = 121 chunks
	config.expansion_radius = 10
	config.chunks_per_frame_preload = 5
	return config

static func get_medium_world() -> WorldPreloadConfig:
	var config = WorldPreloadConfig.new()
	config.pregenerate_radius = 10     # 21x21 = 441 chunks
	config.expansion_radius = 15
	config.chunks_per_frame_preload = 3
	return config

static func get_large_world() -> WorldPreloadConfig:
	var config = WorldPreloadConfig.new()
	config.pregenerate_radius = 20     # 41x41 = 1681 chunks
	config.expansion_radius = 30
	config.chunks_per_frame_preload = 2
	return config

static func get_massive_world() -> WorldPreloadConfig:
	var config = WorldPreloadConfig.new()
	config.pregenerate_radius = 50     # 101x101 = 10201 chunks
	config.expansion_radius = 75
	config.chunks_per_frame_preload = 1
	return config
