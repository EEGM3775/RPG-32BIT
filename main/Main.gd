# Main Game Controller - RPG 32BIT
# Sistema principal do jogo com Player funcional e Backgrounds 2.5D

extends Node2D

# Classes já disponíveis globalmente via class_name:
# - MainCharacter (characters/main/MainCharacter.gd)
# - WorldObjectFactory (objects/WorldObjectFactory.gd)
# - ExperienceGem (items/collectibles/ExperienceGem.gd)
# - ParticleSystem (effects/particles/ParticleSystem.gd)
# - BackgroundGenerator (graphics/backgrounds/BackgroundGenerator.gd)
# - Background2D5System (graphics/backgrounds/Background2D5System.gd)
# - CityBackgroundGenerator (graphics/backgrounds/CityBackgroundGenerator.gd)
# - ForestBackgroundGenerator (graphics/backgrounds/ForestBackgroundGenerator.gd)
# - SwampBackgroundGenerator (graphics/backgrounds/SwampBackgroundGenerator.gd)
# - CaveBackgroundGenerator (graphics/backgrounds/CaveBackgroundGenerator.gd)
# - DesertBackgroundGenerator (graphics/backgrounds/DesertBackgroundGenerator.gd)
# - DungeonBackgroundGenerator (graphics/backgrounds/DungeonBackgroundGenerator.gd)
# - ExtremeBackgroundGenerator (graphics/backgrounds/ExtremeBackgroundGenerator.gd)
# - CharacterManager (core/CharacterManager.gd)

# Referências aos elementos da cena
@onready var camera: Camera2D = $Camera2D
@onready var world: Node2D = $World

# Player e sistema de jogo
var player: MainCharacter
var chunk_manager: ChunkManager
var game_started: bool = false

func _ready():
	print("=== RPG 32BIT INICIADO ===")
	print("🎨 Sistema de Backgrounds 2.5D Ativo!")
	print("🌍 9 Biomas com Elevações Dinâmicas!")
	print("👥 Sistema de Personagens Integrado!")
	
	# DEBUG: Verificar câmera e posição inicial
	print("🎥 Câmera posição inicial: ", camera.position)
	print("🎥 Câmera zoom: ", camera.zoom)
	
	setup_game()
	# Player será spawned após a pré-geração ser concluída
	setup_ui()
	print("=== SISTEMA INICIADO! Aguardando pré-geração... ===")
	print("\n🎮 COMANDOS ESPECIAIS:")
	print("   ESC+B - Testar Backgrounds 2.5D")
	print("   ESC+M - Demonstração de Biomas")
	print("   ESC+S - Estatísticas de Biomas")
	print("   ESC+I - Informações do Bioma Atual")
	print("   ESC+P - Teste de Persistência")
	print("   ESC+D - Debug de Chunks")
	print("   ESC+G - Teste de Regiões")
	print("   ESC+C - Teste do Sistema de Personagens\n")

func setup_ui():
	# Configurar grupos para a UI
	await get_tree().process_frame  # Aguardar um frame para elementos estarem prontos
	
	var health_bar = get_node_or_null("UI/GameUI/HealthBar")
	if health_bar:
		health_bar.add_to_group("ui_elements")
	
	var health_label = get_node_or_null("UI/GameUI/HealthLabel")
	if health_label:
		health_label.add_to_group("ui_elements")
	
	var level_label = get_node_or_null("UI/GameUI/LevelLabel")
	if level_label:
		level_label.add_to_group("ui_elements")
	
	# Atualizar UI inicial
	update_ui()

func update_ui():
	# Atualizar barra de vida
	var health_bar = get_node_or_null("UI/GameUI/HealthBar")
	if health_bar and player:
		var health = player.current_health
		var max_health = player.max_health
		health_bar.value = (float(health) / float(max_health)) * 100
	
	# Atualizar label de vida
	var health_label = get_node_or_null("UI/GameUI/HealthLabel")
	if health_label and player:
		var health = player.current_health
		var max_health = player.max_health
		health_label.text = "%d/%d HP" % [health, max_health]
	
	# Atualizar label de level
	var level_label = get_node_or_null("UI/GameUI/LevelLabel")
	if level_label and player:
		var level = player.level
		var experience = player.experience
		var exp_to_next = player.experience_to_next_level
		level_label.text = "Level %d (%d/%d XP)" % [level, experience, exp_to_next]
	
	# NOVO: Atualizar informações do bioma no minimapa
	show_current_biome_info()

func setup_game():
	name = "Main"
	
	# DEBUG: Verificar se o world existe
	print("🌍 World node existe: ", (world != null))
	if world:
		print("🌍 World posição: ", world.position)
		print("🌍 World filhos existentes: ", world.get_child_count())
	
	# Configurar sistema de chunks para geração procedural
	setup_chunk_system()
	
	# 🗺️ Adicionar tela de progresso de pré-geração
	add_preload_progress_ui()
	
	print("Sistema principal inicializado com geração procedural de chunks")

func add_preload_progress_ui():
	"""Adiciona a tela de progresso da pré-geração"""
	# Aguardar chunk_manager estar pronto
	await get_tree().process_frame
	
	var preload_ui_scene = preload("res://interface/PreloadProgressUI.tscn")
	var preload_ui = preload_ui_scene.instantiate()
	add_child(preload_ui)
	
	# Conectar manualmente ao chunk_manager se necessário
	if chunk_manager and preload_ui.has_method("connect_to_chunk_manager"):
		preload_ui.connect_to_chunk_manager(chunk_manager)
	
	print("📊 Tela de progresso de pré-geração adicionada")

func setup_chunk_system():
	"""Configura o sistema de geração procedural por chunks"""
	print("🌍 Configurando sistema de chunks procedurais...")
	
	# Criar o gerenciador de chunks
	chunk_manager = ChunkManager.new()
	chunk_manager.name = "ChunkManager"
	world.add_child(chunk_manager)
	
	# Conectar sinais do chunk manager
	chunk_manager.chunk_generated.connect(_on_chunk_generated)
	chunk_manager.chunk_unloaded.connect(_on_chunk_unloaded)
	chunk_manager.pregeneration_started.connect(_on_pregeneration_started)
	chunk_manager.pregeneration_completed.connect(_on_pregeneration_completed)
	
	# Iniciar a pré-geração da cidade
	chunk_manager.start_world_pregeneration()
	
	print("✅ Sistema de chunks configurado e pré-geração iniciada!")

func _on_chunk_generated(chunk_pos: Vector2):
	"""Callback quando um novo chunk é gerado"""
	print("🗺️ Chunk gerado em: ", chunk_pos)

func _on_chunk_unloaded(chunk_pos: Vector2):
	"""Callback quando um chunk é descarregado"""
	print("🗑️ Chunk descarregado em: ", chunk_pos)

func _on_pregeneration_started():
	"""Callback quando a pré-geração é iniciada"""
	print("🏙️ Pré-geração da cidade iniciada!")

func _on_pregeneration_completed():
	"""Callback quando a pré-geração é concluída"""
	print("✅ Pré-geração da cidade concluída!")
	print("🎮 O jogador pode ser spawned agora.")
	
	# Agora que a pré-geração está completa, spawnar o player
	spawn_player_after_pregeneration()

func regenerate_world():
	"""Regenera todo o mundo com nova seed - COM PROTEÇÃO"""
	if not chunk_manager:
		print("❌ ChunkManager não encontrado!")
		return
	
	print("🌍 === REGENERAÇÃO DE MUNDO SOLICITADA ===")
	print("⚠️ AVISO: Isso vai limpar chunks carregados!")
	print("🔒 Chunks persistentes serão mantidos no histórico")
	
	var new_seed = randi()
	chunk_manager.regenerate_world(new_seed)
	
	# Mostrar informações do chunk
	var chunk_info = chunk_manager.get_chunk_info()
	print("📊 Status após regeneração:")
	print("   Nova seed: %d" % chunk_info.world_seed)
	print("   Chunks carregados: %d" % chunk_info.loaded_chunks)
	print("   Histórico total: %d" % chunk_info.generated_chunks_total)
	print("   Chunk do player: %s" % str(chunk_info.player_chunk))
	print("🌍 === REGENERAÇÃO CONCLUÍDA ===")

func setup_procedural_generation():
	# Criar gerador procedural
	var generator = ProceduralWorldGenerator.new()
	generator.name = "WorldGenerator"
	
	# Configurar parâmetros do mundo
	generator.world_size = Vector2(1600, 1200)
	generator.tree_density = 0.025  # 2.5% chance
	generator.rock_density = 0.015  # 1.5% chance
	generator.item_density = 0.008  # 0.8% chance
	generator.npc_count = 4
	generator.seed_value = randi()  # Seed aleatória ou fixar para teste
	
	add_child(generator)
	
	# Conectar sinal de geração completa
	generator.world_generated.connect(_on_world_generated)
	
	# Gerar mundo procedural
	generator.generate_world(world)
	
	print("🌍 Sistema procedural iniciado com gráficos 16-bit")

func _on_world_generated():
	var generator = get_node("WorldGenerator")
	var stats = generator.get_generation_stats()
	
	print("🌍 MUNDO PROCEDURAL CRIADO!")
	print("📊 Seed: %d" % stats.seed)
	print("🌳 Árvores: %d" % stats.trees)
	print("🪨 Pedras: %d" % stats.rocks)
	print("💎 Itens: %d" % stats.items)
	print("👥 NPCs: %d" % stats.npcs)
	print("📏 Total de objetos: %d" % stats.total_objects)
	
	# Conectar eventos dos itens criados proceduralmente
	connect_procedural_items()

func connect_procedural_items():
	# Conectar eventos de todos os itens coletáveis criados proceduralmente
	var gems = get_tree().get_nodes_in_group("collectibles")
	for gem in gems:
		if gem.has_signal("item_collected") and not gem.item_collected.is_connected(_on_gem_collected):
			gem.item_collected.connect(_on_gem_collected)
	
	print("📡 Eventos de %d itens procedurais conectados" % gems.size())

func spawn_npcs():
	# Esta função ainda será usada por compatibilidade
	# mas pode ser removida quando o sistema procedural estiver completo
	var npc_positions = [
		Vector2(1000, 400), Vector2(400, 800)
	]
	
	for i in range(npc_positions.size()):
		var npc = CharacterBody2D.new()
		npc.name = "NPC_" + str(i)
		npc.position = npc_positions[i]
		
		# Sprite do NPC
		var sprite = Sprite2D.new()
		sprite.texture = preload("res://icon.svg")
		sprite.modulate = Color.PURPLE
		sprite.scale = Vector2(0.45, 0.45)
		npc.add_child(sprite)
		
		# Colisão do NPC
		var collision = CollisionShape2D.new()
		var shape = RectangleShape2D.new()
		shape.size = Vector2(32, 48)
		collision.shape = shape
		npc.add_child(collision)
		
		world.add_child(npc)

func spawn_player():
	# Usar a classe MainCharacter com gráficos 16-bit avançados
	player = MainCharacter.new()
	player.name = "Player"
	player.position = Vector2(256, 256)  # Posição inicial no chunk (0,0)
	
	# Criar collision shape para o player
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = Vector2(32, 48)
	collision.shape = shape
	player.add_child(collision)
	
	# Adicionar ao mundo
	world.add_child(player)
	
	# Conectar camera ao player
	camera.position = player.position
	
	print("🎮 Player com gráficos 16-bit criado na posição: ", player.position)

func spawn_player_after_pregeneration():
	"""Spawna o player após a pré-geração estar completa"""
	spawn_player()
	
	# Conectar eventos do player APÓS criar o player
	connect_events()
	
	# Conectar player ao sistema de chunks SOMENTE após a pré-geração
	if chunk_manager and player:
		chunk_manager.set_player_reference(player)
		print("🗺️ Player conectado ao sistema de chunks")
	
	print("=== JOGO PRONTO! Use WASD para mover ===")

func connect_events():
	# Conectar eventos do player
	if player:
		player.experience_gained.connect(_on_experience_gained)
		player.level_up.connect(_on_level_up)
		player.health_changed.connect(_on_health_changed)
	print("Eventos do player conectados")

func _on_experience_gained(amount: int):
	print("💎 Experiência ganha: +%d" % amount)
	update_ui()

func _on_level_up(new_level: int):
	print("🎉 Level Up! Novo level: %d" % new_level)
	update_ui()

func _on_health_changed(new_health: int, max_health: int):
	print("❤️ Vida alterada: %d/%d" % [new_health, max_health])
	update_ui()

func _on_gem_collected(_gem: Node, collector: Node):
	if collector == player:
		print("💎 Gema de experiência coletada!")
		update_ui()

func _on_item_collected(item: Area2D, body: Node2D):
	if body == player:
		# Efeito visual de coleta
		var tween = create_tween()
		tween.parallel().tween_property(item, "scale", Vector2.ZERO, 0.3)
		tween.parallel().tween_property(item, "modulate:a", 0.0, 0.3)
		
		# Incrementar estatísticas do player
		var current_exp = player.get_meta("experience", 0)
		player.set_meta("experience", current_exp + 25)
		
		print("💰 Item coletado! +25 XP")
		
		# Efeito visual de texto flutuante
		create_floating_text(item.global_position, "+25 XP", Color.GOLD)
		
		update_ui()
		
		# Remover item após animação
		await tween.finished
		item.queue_free()

func create_floating_text(pos: Vector2, text: String, color: Color):
	var label = Label.new()
	label.text = text
	label.modulate = color
	label.position = pos
	label.z_index = 100
	world.add_child(label)
	
	# Animar texto flutuante
	var tween = create_tween()
	tween.parallel().tween_property(label, "position", pos + Vector2(0, -50), 1.0)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 1.0)
	
	await tween.finished
	label.queue_free()

func _process(_delta):
	# A câmera é movida automaticamente pelo Player
	# Atualizar informações do bioma na UI periodicamente (sem spam)
	if player and chunk_manager:
		# Atualizar apenas quando necessário - quando o chunk mudar
		var current_chunk = chunk_manager.world_to_chunk_pos(player.global_position)
		if current_chunk != chunk_manager.player_current_chunk:
			show_current_biome_info()

func _input(event):
	if not player:
		return
	
	# Ganhar experiência com ENTER
	if event.is_action_pressed("ui_accept"):
		gain_experience(50)
	
	# Interagir com NPCs com SPACE
	if event.is_action_pressed("ui_select"):
		interact_with_nearby_npcs()
	
	# Regenerar mundo com R - COM PROTEÇÃO ANTI-ACIDENTAL
	if event.is_action_pressed("regenerate_world"):
		print("⚠️ TECLA R PRESSIONADA - Regenerando mundo!")
		regenerate_world()
	
	# NOVO: Testar sistema de persistência com P
	if event.is_action_pressed("ui_cancel") and Input.is_key_pressed(KEY_P):
		test_persistence_system()
	
	# NOVO: Debug de chunks com Shift+D
	if event.is_action_pressed("ui_cancel") and Input.is_key_pressed(KEY_D):
		if chunk_manager:
			chunk_manager.debug_chunk_status()
	
	# NOVO: Testar sistema de regiões com G
	if event.is_action_pressed("ui_cancel") and Input.is_key_pressed(KEY_G):
		test_region_system()
	
	# NOVO: Testar sistema de backgrounds 2.5D com B
	if event.is_action_pressed("ui_cancel") and Input.is_key_pressed(KEY_B):
		test_background_2d5_system()
	
	# NOVO: Mostrar demonstração de biomas com M
	if event.is_action_pressed("ui_cancel") and Input.is_key_pressed(KEY_M):
		cycle_biome_examples()
	
	# NOVO: Mostrar estatísticas de biomas com S
	if event.is_action_pressed("ui_cancel") and Input.is_key_pressed(KEY_S):
		if chunk_manager:
			chunk_manager.print_biome_statistics()
	
	# NOVO: Atualizar informações do bioma atual com I
	if event.is_action_pressed("ui_cancel") and Input.is_key_pressed(KEY_I):
		show_current_biome_info()
	
	# NOVO: Testar sistema de personagens com C
	if event.is_action_pressed("ui_cancel") and Input.is_key_pressed(KEY_C):
		test_character_system()

func gain_experience(amount: int):
	if player and player.has_method("add_experience"):
		player.add_experience(amount)
	else:
		print("❌ Player não tem método add_experience!")
	
	update_ui()

func level_up():
	# O level up agora é gerenciado pela classe Player
	print("🎉 Level up gerenciado pela classe Player!")
	update_ui()

func create_level_up_effect():
	var sprite = player.get_child(0)
	if sprite:
		# Efeito visual de level up
		var tween = create_tween()
		tween.tween_property(sprite, "modulate", Color.YELLOW, 0.2)
		tween.tween_property(sprite, "modulate", Color.CYAN, 0.2)
		tween.tween_property(sprite, "scale", Vector2(0.7, 0.7), 0.1)
		tween.tween_property(sprite, "scale", Vector2(0.5, 0.5), 0.1)
		
		# Usar sistema de partículas modular
		RetroParticleSystem.emit_particles(world, player.global_position, RetroParticleSystem.ParticleEffect.LEVEL_UP, 1.0)

func interact_with_nearby_npcs():
	var npcs = get_tree().get_nodes_in_group("npcs")
	for npc in npcs:
		if player.global_position.distance_to(npc.global_position) < 80:
			show_npc_dialogue(npc)
			break

func show_npc_dialogue(_npc: Node2D):
	var dialogues = [
		"Olá, aventureiro! Bem-vindo ao RPG 32BIT!",
		"Colete os itens dourados para ganhar experiência!",
		"Use WASD para se mover e ENTER para ganhar XP!",
		"Pressione SPACE para falar comigo novamente!"
	]
	
	var dialogue = dialogues[randi() % dialogues.size()]
	print("💬 NPC: " + dialogue)

# ===========================================
# SISTEMA DE DEMONSTRAÇÃO DE PERSISTÊNCIA
# ===========================================

func test_persistence_system():
	"""Demonstra o sistema de persistência das áreas geradas"""
	if not chunk_manager:
		return
	
	print("\n🧪 === TESTE DO SISTEMA DE PERSISTÊNCIA ===")
	
	# Listar chunks já gerados
	chunk_manager.list_generated_chunks()
	
	# Listar chunks em cache
	var cache_data = chunk_manager.get_persistence_data()
	print("\n💾 Chunks em cache: %d" % cache_data.chunk_cache.size())
	
	# Tentar regenerar um chunk existente
	var current_chunk = chunk_manager.world_to_chunk_pos(player.global_position)
	print("\n⚠️ Tentando regenerar chunk atual: %s" % current_chunk)
	var regeneration_allowed = chunk_manager.attempt_chunk_regeneration(current_chunk)
	
	if not regeneration_allowed:
		print("✅ Sistema de persistência funcionando corretamente!")
		print("🔒 Chunk protegido contra regeneração")
	
	# Simular saída e retorno para um chunk
	print("\n🔄 Simulando saída e retorno...")
	var test_chunk = Vector2(current_chunk.x + 1, current_chunk.y)
	
	# Forçar carregamento do chunk vizinho
	chunk_manager.generate_chunk(test_chunk)
	await get_tree().process_frame
	
	# Descarregar chunk
	chunk_manager.unload_chunk(test_chunk)
	await get_tree().process_frame
	
	# Recarregar chunk
	print("🔄 Recarregando chunk para testar persistência...")
	chunk_manager.generate_chunk(test_chunk)
	
	print("=== FIM DO TESTE ===\n")

# ===========================================
# SISTEMA DE TESTE DE REGIÕES
# ===========================================

func test_region_system():
	"""Testa o sistema de regiões e cache visual"""
	print("\n🧪 === TESTE DO SISTEMA DE REGIÕES ===")
	
	# Verificar se existe RegionManager
	var region_manager = get_node_or_null("/root/RegionManager")
	if not region_manager:
		print("❌ RegionManager não encontrado!")
		print("=== FIM DO TESTE ===\n")
		return
	
	# Mostrar região atual
	print("📍 Região atual: %s" % region_manager.current_region)
	
	# Listar regiões geradas
	region_manager.list_generated_regions()
	
	# Listar cache visual
	region_manager.list_cached_regions()
	
	# Testar mudança de região
	print("\n🔄 Testando persistência entre regiões...")
	
	# Mudar para floresta e voltar para cidade
	var current = region_manager.current_region
	if current == "cidade":
		print("➡️ Mudando para floresta...")
		region_manager.load_region("floresta")
		await get_tree().process_frame
		print("⬅️ Voltando para cidade...")
		region_manager.load_region("cidade")
	else:
		print("➡️ Mudando para cidade...")
		region_manager.load_region("cidade")
	
	print("=== FIM DO TESTE ===\n")

# ===========================================
# SISTEMA DE TESTE DE BACKGROUNDS 2.5D
# ===========================================

func test_background_2d5_system():
	"""Testa o sistema de backgrounds 2.5D e estatísticas de biomas"""
	if not chunk_manager:
		print("❌ ChunkManager não encontrado!")
		return
	
	print("\n🎨 === TESTE DO SISTEMA DE BACKGROUNDS 2.5D ===")
	
	# Mostrar estatísticas do cache de componentes
	var cache_stats = chunk_manager.get_cache_statistics()
	print("📊 Estatísticas do Cache:")
	print("  - Inicializado: %s" % ("Sim" if cache_stats.initialized else "Não"))
	print("  - Variações de background: %d" % cache_stats.background_variants)
	print("  - Variações de objetos: %d" % cache_stats.object_variants)
	print("  - Configurações de terreno: %d" % cache_stats.terrain_configs)
	print("  - Templates de chunks: %d" % cache_stats.chunk_templates)
	
	# Mostrar estatísticas de biomas gerados
	chunk_manager.print_biome_statistics()
	
	# Testar geração forçada de todos os biomas
	print("🧪 Testando geração forçada de todos os biomas...")
	chunk_manager.generate_test_biomes()
	
	# Mostrar informações do chunk atual do player
	if player:
		var player_chunk = chunk_manager.world_to_chunk_pos(player.global_position)
		var chunk_history = chunk_manager.generated_chunks_history
		
		if chunk_history.has(player_chunk):
			var chunk_data = chunk_history[player_chunk]
			print("\n📍 Chunk Atual do Player (%s):" % player_chunk)
			print("  - Bioma: %s" % chunk_data.terrain_type.capitalize())
			print("  - Elevação: %s" % chunk_data.elevation_name)
			print("  - Transição: %s" % chunk_data.transition_name)
			print("  - Objetos: %d" % chunk_data.object_count)
			print("  - Gerado em: %s" % Time.get_datetime_string_from_unix_time(chunk_data.generated_at))
	
	print("🎨 === FIM DO TESTE DE BACKGROUNDS 2.5D ===\n")

func show_current_biome_info():
	"""Exibe informações do bioma atual na UI"""
	if not player or not chunk_manager:
		return
	
	var player_chunk = chunk_manager.world_to_chunk_pos(player.global_position)
	var chunk_history = chunk_manager.generated_chunks_history
	
	if chunk_history.has(player_chunk):
		var chunk_data = chunk_history[player_chunk]
		var biome_text = "🌍 Bioma: %s | ⛰️ Elevação: %s" % [
			chunk_data.terrain_type.capitalize(),
			chunk_data.elevation_name
		]
		
		# Atualizar o MiniMapLabel com informações do bioma
		var minimap_label = get_node_or_null("UI/GameUI/MiniMap/MiniMapLabel")
		if minimap_label:
			minimap_label.text = biome_text
		
		# Também exibir no console para debug
		if is_debug_mode():
			print("📍 Player no chunk %s: %s" % [player_chunk, biome_text])

func is_debug_mode() -> bool:
	"""Verifica se o modo debug está ativo"""
	return chunk_manager and chunk_manager.is_debug_mode

func cycle_biome_examples():
	"""Força a geração de chunks com biomas específicos para demonstração"""
	if not chunk_manager:
		print("❌ ChunkManager não encontrado!")
		return
	
	print("\n🎪 === DEMONSTRAÇÃO DE BIOMAS 2.5D ===")
	
	var biome_examples = [
		{"name": "Cidade", "terrain": "city"},
		{"name": "Floresta", "terrain": "forest"}, 
		{"name": "Pântano", "terrain": "swamp"},
		{"name": "Caverna", "terrain": "cave"},
		{"name": "Deserto", "terrain": "desert"},
		{"name": "Masmorra", "terrain": "dungeon"},
		{"name": "Montanha", "terrain": "mountain"},
		{"name": "Neve", "terrain": "snow"},
		{"name": "Lava", "terrain": "lava"}
	]
	
	for i in range(biome_examples.size()):
		var biome = biome_examples[i]
		print("🎨 %d. %s (%s)" % [i + 1, biome.name, biome.terrain])

func test_character_system():
	"""Carrega a cena de teste do sistema de personagens"""
	print("👥 Carregando teste do sistema de personagens...")
	get_tree().change_scene_to_file("res://scenes/CharacterSystemTest.tscn")
	
	print("\n💡 Use as teclas 1-9 para testar cada bioma específico!")
	print("🎪 === FIM DA DEMONSTRAÇÃO ===\n")
