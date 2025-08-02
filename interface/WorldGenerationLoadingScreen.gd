# =============================================================================
# WorldGenerationLoadingScreen - Tela de Loading para Geração de Mundo
# =============================================================================
# Interface moderna e responsiva para mostrar o progresso da geração de mundo
# em background. Inclui animações, estatísticas e feedback visual.
# =============================================================================

extends Control
class_name WorldGenerationLoadingScreen

# --- Nós da Interface ---
@onready var background: ColorRect = $Background
@onready var main_container: VBoxContainer = $MainContainer
@onready var title_label: Label = $MainContainer/TitleLabel
@onready var progress_container: VBoxContainer = $MainContainer/ProgressContainer
@onready var progress_bar: ProgressBar = $MainContainer/ProgressContainer/ProgressBar
@onready var progress_label: Label = $MainContainer/ProgressContainer/ProgressLabel
@onready var status_label: Label = $MainContainer/ProgressContainer/StatusLabel
@onready var stats_container: VBoxContainer = $MainContainer/StatsContainer
@onready var world_size_label: Label = $MainContainer/StatsContainer/WorldSizeLabel
@onready var chunks_label: Label = $MainContainer/StatsContainer/ChunksLabel
@onready var time_label: Label = $MainContainer/StatsContainer/TimeLabel
@onready var loading_animation: Control = $MainContainer/LoadingAnimation

# --- Estado da Tela ---
var world_backend: WorldGenerationBackend
var start_time: float
var is_connected: bool = false

# --- Animações ---
var title_tween: Tween
var progress_tween: Tween
var animation_tween: Tween

signal loading_completed()
signal loading_failed(error: String)

func _ready():
	setup_ui()
	setup_animations()

# =============================================================================
# SETUP E CONFIGURAÇÃO
# =============================================================================

func setup_ui():
	"""Configura a interface inicial"""
	# Configurar background
	background.color = Color(0.1, 0.1, 0.15, 0.95)
	
	# Configurar labels
	title_label.text = "🌍 GERANDO MUNDO GIGANTE"
	title_label.add_theme_font_size_override("font_size", 32)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	status_label.text = "Preparando geração..."
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	progress_label.text = "0%"
	progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	# Configurar progress bar
	progress_bar.min_value = 0
	progress_bar.max_value = 100
	progress_bar.value = 0
	progress_bar.custom_minimum_size = Vector2(400, 20)
	
	# Configurar estatísticas
	world_size_label.text = "Tamanho: Calculando..."
	chunks_label.text = "Chunks: 0/0"
	time_label.text = "Tempo: 0s"
	
	# Inicialmente invisível
	modulate.a = 0.0
	visible = false

func setup_animations():
	"""Configura as animações da interface"""
	# Animação do título (pulsação suave)
	title_tween = create_tween()
	title_tween.set_loops()
	title_tween.tween_property(title_label, "modulate:a", 0.7, 1.5)
	title_tween.tween_property(title_label, "modulate:a", 1.0, 1.5)
	
	# Animação de loading (rotação)
	if loading_animation:
		animation_tween = create_tween()
		animation_tween.set_loops()
		animation_tween.tween_property(loading_animation, "rotation_degrees", 360, 2.0)

# =============================================================================
# CONTROLE DA TELA
# =============================================================================

func show_loading_screen():
	"""Mostra a tela de loading com animação"""
	visible = true
	start_time = Time.get_time_dict_from_system().hour * 3600 + Time.get_time_dict_from_system().minute * 60 + Time.get_time_dict_from_system().second
	
	# Fade in
	var fade_tween = create_tween()
	fade_tween.tween_property(self, "modulate:a", 1.0, 0.5)

func hide_loading_screen():
	"""Esconde a tela de loading com animação"""
	# Fade out
	var fade_tween = create_tween()
	fade_tween.tween_property(self, "modulate:a", 0.0, 0.5)
	await fade_tween.finished
	visible = false

func connect_to_backend(backend: WorldGenerationBackend):
	"""Conecta aos sinais do backend de geração"""
	if is_connected or not backend:
		return
	
	world_backend = backend
	
	# Conectar sinais
	backend.generation_started.connect(_on_generation_started)
	backend.generation_progress_updated.connect(_on_progress_updated)
	backend.generation_completed.connect(_on_generation_completed)
	backend.generation_failed.connect(_on_generation_failed)
	
	is_connected = true
	print("🔗 Tela de loading conectada ao backend")

# =============================================================================
# CALLBACKS DO BACKEND
# =============================================================================

func _on_generation_started():
	"""Callback quando a geração inicia"""
	show_loading_screen()
	status_label.text = "🚀 Iniciando geração..."
	
	if world_backend:
		var progress_info = world_backend.get_generation_progress()
		chunks_label.text = "Chunks: 0/%d" % progress_info.total

func _on_progress_updated(progress: float, message: String):
	"""Callback para atualização de progresso"""
	# Atualizar progress bar com animação suave
	if progress_tween:
		progress_tween.kill()
	progress_tween = create_tween()
	progress_tween.tween_property(progress_bar, "value", progress, 0.2)
	
	# Atualizar labels
	progress_label.text = "%.1f%%" % progress
	status_label.text = message
	
	# Atualizar estatísticas
	if world_backend:
		var progress_info = world_backend.get_generation_progress()
		chunks_label.text = "Chunks: %d/%d" % [progress_info.completed, progress_info.total]
	
	# Atualizar tempo
	var elapsed = Time.get_time_dict_from_system().hour * 3600 + Time.get_time_dict_from_system().minute * 60 + Time.get_time_dict_from_system().second - start_time
	time_label.text = "Tempo: %ds" % elapsed

func _on_generation_completed(world_data: Dictionary):
	"""Callback quando a geração é concluída"""
	progress_bar.value = 100
	progress_label.text = "100%"
	status_label.text = "✅ Mundo gerado com sucesso!"
	
	# Atualizar estatísticas finais
	var total_chunks = world_data.chunks.size()
	chunks_label.text = "Chunks: %d/%d" % [total_chunks, total_chunks]
	
	var world_size = world_data.metadata.world_size
	world_size_label.text = "Tamanho: %.1fkm x %.1fkm" % [
		world_size.x / 1000.0, 
		world_size.y / 1000.0
	]
	
	# Aguardar um momento antes de esconder
	await get_tree().create_timer(2.0).timeout
	await hide_loading_screen()
	
	loading_completed.emit()

func _on_generation_failed(error_message: String):
	"""Callback quando a geração falha"""
	status_label.text = "❌ Erro na geração: %s" % error_message
	progress_label.text = "FALHA"
	
	await get_tree().create_timer(3.0).timeout
	await hide_loading_screen()
	
	loading_failed.emit(error_message)

# =============================================================================
# ATUALIZAÇÃO CONTÍNUA
# =============================================================================

func _process(_delta):
	"""Atualiza informações em tempo real"""
	if not visible or not world_backend:
		return
	
	# Atualizar tempo decorrido
	if world_backend.is_generating:
		var elapsed = Time.get_time_dict_from_system().hour * 3600 + Time.get_time_dict_from_system().minute * 60 + Time.get_time_dict_from_system().second - start_time
		time_label.text = "Tempo: %ds" % elapsed
		
		# Atualizar estatísticas se disponíveis
		var progress_info = world_backend.get_generation_progress()
		if progress_info.total > 0:
			world_size_label.text = "Tamanho: %.1fkm x %.1fkm" % [
				(progress_info.total ** 0.5) * 5.12,  # Estimativa baseada no CHUNK_SIZE
				(progress_info.total ** 0.5) * 5.12
			]

# =============================================================================
# FUNÇÕES UTILITÁRIAS
# =============================================================================

func set_custom_message(message: String):
	"""Define uma mensagem customizada"""
	status_label.text = message

func get_progress_percentage() -> float:
	"""Retorna a porcentagem atual de progresso"""
	return progress_bar.value

func is_loading_active() -> bool:
	"""Verifica se a tela de loading está ativa"""
	return visible and modulate.a > 0.5
