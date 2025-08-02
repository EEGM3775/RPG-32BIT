# =============================================================================
# WorldGenerationOrchestrator - Orquestrador da Geração de Mundo
# =============================================================================
# Sistema principal que coordena a geração de mundo em backend com a interface
# de loading. Gerencia o fluxo completo da experiência do usuário.
# =============================================================================

extends Node
class_name WorldGenerationOrchestrator

signal world_ready()
signal generation_failed(error: String)

# --- Componentes do Sistema ---
var chunk_manager: ChunkManager
var loading_screen: WorldGenerationLoadingScreen
var world_backend: WorldGenerationBackend

# --- Estado da Orquestração ---
var is_generating: bool = false
var generation_started: bool = false

func _ready():
	add_to_group("world_orchestrator")

# =============================================================================
# API PÚBLICA
# =============================================================================

func setup_world_generation(cm: ChunkManager, loading_ui: WorldGenerationLoadingScreen):
	"""Configura os componentes do sistema de geração"""
	chunk_manager = cm
	loading_screen = loading_ui
	world_backend = chunk_manager.world_backend
	
	# Conectar sinais
	if loading_screen:
		loading_screen.connect_to_backend(world_backend)
		loading_screen.loading_completed.connect(_on_loading_completed)
		loading_screen.loading_failed.connect(_on_loading_failed)
	
	if world_backend:
		world_backend.generation_completed.connect(_on_world_generation_completed)
		world_backend.generation_failed.connect(_on_world_generation_failed)
	
	print("🎭 Orquestrador configurado com sucesso")

func start_world_generation_process():
	"""Inicia o processo completo de geração de mundo"""
	if is_generating:
		print("⚠️ Geração já está em andamento!")
		return
	
	if not chunk_manager or not world_backend:
		print("❌ Componentes necessários não estão configurados!")
		return
	
	print("🎬 Iniciando processo de geração de mundo...")
	is_generating = true
	generation_started = true
	
	# Iniciar geração em backend
	chunk_manager.start_initial_world_generation()

func is_world_ready() -> bool:
	"""Verifica se o mundo está pronto para uso"""
	return chunk_manager and chunk_manager.initial_generation_complete

func get_generation_progress() -> Dictionary:
	"""Retorna informações sobre o progresso da geração"""
	if world_backend:
		return world_backend.get_generation_progress()
	else:
		return {"progress": 0.0, "message": "Backend não disponível", "is_generating": false}

# =============================================================================
# CALLBACKS DOS COMPONENTES
# =============================================================================

func _on_world_generation_completed(world_data: Dictionary):
	"""Callback quando a geração do backend é concluída"""
	print("🌍 Geração de mundo concluída pelo backend")
	# A tela de loading será automaticamente atualizada via sinais do backend

func _on_world_generation_failed(error_message: String):
	"""Callback quando a geração do backend falha"""
	print("❌ Falha na geração de mundo: %s" % error_message)
	is_generating = false
	generation_failed.emit(error_message)

func _on_loading_completed():
	"""Callback quando a tela de loading é concluída"""
	print("✅ Tela de loading concluída - mundo pronto!")
	is_generating = false
	world_ready.emit()

func _on_loading_failed(error: String):
	"""Callback quando a tela de loading falha"""
	print("❌ Falha na tela de loading: %s" % error)
	is_generating = false
	generation_failed.emit(error)

# =============================================================================
# FUNÇÕES UTILITÁRIAS
# =============================================================================

func force_complete_generation():
	"""Força a conclusão da geração (para debug)"""
	if world_backend and world_backend.is_generating:
		print("🔨 Forçando conclusão da geração...")
		# Aguardar a conclusão da thread
		while world_backend.is_generating:
			await get_tree().process_frame
		print("✅ Geração forçada concluída")

func restart_generation():
	"""Reinicia o processo de geração"""
	if is_generating:
		print("⚠️ Cancelando geração em andamento...")
		is_generating = false
	
	if chunk_manager:
		# Limpar dados existentes
		chunk_manager.generated_chunks_history.clear()
		chunk_manager.chunk_cache.clear()
		chunk_manager.initial_generation_complete = false
		
		print("🔄 Reiniciando geração de mundo...")
		start_world_generation_process()

func get_world_statistics() -> Dictionary:
	"""Retorna estatísticas do mundo gerado"""
	if not chunk_manager:
		return {}
	
	var stats = {
		"chunks_generated": chunk_manager.generated_chunks_history.size(),
		"chunks_cached": chunk_manager.chunk_cache.size(),
		"chunks_loaded": chunk_manager.loaded_chunks.size(),
		"generation_complete": chunk_manager.initial_generation_complete,
		"world_seed": chunk_manager.world_seed
	}
	
	if world_backend:
		var progress = world_backend.get_generation_progress()
		stats.merge(progress)
	
	return stats

# =============================================================================
# DEBUG E MONITORAMENTO
# =============================================================================

func _process(_delta):
	"""Monitoramento contínuo do sistema"""
	# Debug apenas quando necessário
	if generation_started and not is_generating and chunk_manager:
		if chunk_manager.initial_generation_complete:
			if chunk_manager.is_debug_mode:
				print("📊 Status: Mundo pronto, %d chunks disponíveis" % chunk_manager.generated_chunks_history.size())
			generation_started = false

func print_system_status():
	"""Imprime o status atual do sistema (para debug)"""
	print("=== STATUS DO SISTEMA DE GERAÇÃO ===")
	print("Gerando: %s" % is_generating)
	print("ChunkManager: %s" % ("Disponível" if chunk_manager else "Não disponível"))
	print("Backend: %s" % ("Disponível" if world_backend else "Não disponível"))
	print("Loading Screen: %s" % ("Disponível" if loading_screen else "Não disponível"))
	
	if chunk_manager:
		print("Mundo pronto: %s" % chunk_manager.initial_generation_complete)
		print("Chunks gerados: %d" % chunk_manager.generated_chunks_history.size())
	
	if world_backend:
		var progress = world_backend.get_generation_progress()
		print("Progresso backend: %.1f%%" % progress.progress)
	
	print("=====================================")

func enable_debug_mode():
	"""Ativa o modo debug em todos os componentes"""
	if chunk_manager:
		chunk_manager.is_debug_mode = true
	print("🐛 Modo debug ativado")
