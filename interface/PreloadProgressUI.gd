extends Control
class_name PreloadProgressUI

# Tela de progresso para pré-geração de mapa

@onready var progress_bar: ProgressBar = $VBoxContainer/ProgressBar
@onready var progress_label: Label = $VBoxContainer/ProgressLabel
@onready var status_label: Label = $VBoxContainer/StatusLabel
@onready var world_info_label: Label = $VBoxContainer/WorldInfoLabel

var chunk_manager: ChunkManager
var signals_connected: bool = false  # Flag para evitar conexões duplicadas

func _ready():
	# Aguardar um frame para garantir que o ChunkManager foi criado
	await get_tree().process_frame
	
	# Tentar encontrar o ChunkManager de várias formas
	chunk_manager = find_chunk_manager()
	
	if chunk_manager:
		print("📊 UI de progresso conectada ao ChunkManager")
		_connect_signals()
	else:
		print("❌ ChunkManager não encontrado - UI de progresso não será exibida")
		visible = false
		return
	
	# Configurar interface
	setup_ui()

func find_chunk_manager() -> ChunkManager:
	# Método 1: Caminho direto
	var cm = get_node_or_null("/root/Main/ChunkManager")
	if cm:
		return cm
	
	# Método 2: Buscar no Main
	var main = get_node_or_null("/root/Main")
	if main:
		for child in main.get_children():
			if child is ChunkManager:
				return child
	
	# Método 3: Buscar em todo o tree
	var nodes = get_tree().get_nodes_in_group("chunk_managers")
	if nodes.size() > 0:
		return nodes[0]
	
	# Método 4: Buscar por tipo
	return get_tree().get_first_node_in_group("chunk_manager")

func _connect_signals():
	"""Conecta aos sinais do ChunkManager, evitando conexões duplicadas"""
	if not chunk_manager or signals_connected:
		return
		
	chunk_manager.pregeneration_started.connect(_on_pregeneration_started)
	chunk_manager.pregeneration_progress_updated.connect(_on_progress_updated)
	chunk_manager.pregeneration_completed.connect(_on_pregeneration_completed)
	signals_connected = true
	print("� Sinais conectados ao ChunkManager")

func connect_to_chunk_manager(cm: ChunkManager):
	"""Conecta aos sinais do ChunkManager externamente"""
	chunk_manager = cm
	_connect_signals()

func setup_ui():
	# Configurar visibilidade inicial
	visible = false
	
	# Configurar labels
	status_label.text = "Preparando mundo gigante..."
	progress_label.text = "0%"
	world_info_label.text = ""
	
	# Configurar progress bar
	progress_bar.min_value = 0
	progress_bar.max_value = 100
	progress_bar.value = 0

func _on_pregeneration_started():
	visible = true
	status_label.text = "🗺️ Gerando mapa gigante..."
	
	if chunk_manager:
		var progress_info = chunk_manager.get_pregeneration_progress()
		world_info_label.text = "Mundo: %.1fkm x %.1fkm" % [
			progress_info.world_size.x / 1000.0,
			progress_info.world_size.y / 1000.0
		]

func _on_progress_updated(current: int, total: int):
	var percentage = (float(current) / float(total)) * 100.0
	
	progress_bar.value = percentage
	progress_label.text = "%.1f%% (%d/%d chunks)" % [percentage, current, total]
	
	# Atualizar status baseado no progresso
	if percentage < 25:
		status_label.text = "🏗️ Construindo fundações..."
	elif percentage < 50:
		status_label.text = "🏢 Criando edifícios..."
	elif percentage < 75:
		status_label.text = "🌳 Adicionando natureza..."
	else:
		status_label.text = "✨ Finalizando detalhes..."

func _on_pregeneration_completed():
	status_label.text = "✅ Mundo gigante pronto!"
	progress_label.text = "100% - Completo!"
	
	# Fade out após 2 segundos
	await get_tree().create_timer(2.0).timeout
	
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.0)
	await tween.finished
	
	visible = false
	# Não destruir a UI, apenas esconder para possível reutilização

func _process(_delta):
	# Se não tem chunk_manager, tentar encontrar novamente
	if not chunk_manager and not signals_connected:
		chunk_manager = find_chunk_manager()
		if chunk_manager:
			print("📊 ChunkManager encontrado tardiamente - conectando...")
			_connect_signals()
	
	# Atualizar progresso continuamente se o chunk manager estiver ativo
	if chunk_manager and chunk_manager.pregeneration_active:
		var progress_info = chunk_manager.get_pregeneration_progress()
		if progress_info.total > 0:
			progress_bar.value = progress_info.percentage
			progress_label.text = "%.1f%% (%d/%d chunks)" % [
				progress_info.percentage, 
				progress_info.progress, 
				progress_info.total
			]
