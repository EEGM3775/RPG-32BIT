extends Node2D

# Script de teste para verificar o sistema de geração de personagens integrado com o mundo

var world_generator: ProceduralWorldGenerator
var test_world_node: Node2D

func _ready():
	print("🧪 Iniciando teste do sistema de personagens integrado com geração de mundo...")
	
	# Criar nó do mundo
	test_world_node = Node2D.new()
	test_world_node.name = "TestWorld"
	add_child(test_world_node)
	
	# Inicializar gerador de mundo
	world_generator = ProceduralWorldGenerator.new()
	world_generator.world_size = Vector2(800, 600)
	
	# Configurar para teste
	world_generator.tree_count = 10
	world_generator.rock_count = 5
	world_generator.gem_count = 3
	world_generator.base_npc_density = 5
	world_generator.base_enemy_density = 3
	
	# Testar diferentes ambientes
	test_environment("city")
	await get_tree().create_timer(2.0).timeout
	
	test_environment("forest")
	await get_tree().create_timer(2.0).timeout
	
	test_environment("dungeon")
	await get_tree().create_timer(2.0).timeout
	
	test_environment("swamp")
	
	print("✅ Teste completo!")

func test_environment(environment: String):
	print("\n🌍 Testando ambiente: %s" % environment)
	
	# Limpar mundo anterior
	for child in test_world_node.get_children():
		child.queue_free()
	
	# Aguardar limpeza
	await get_tree().process_frame
	
	# Configurar novo ambiente
	world_generator.current_environment = environment
	world_generator.generate_world(test_world_node)
	
	# Verificar resultados
	var stats = world_generator.get_generation_stats()
	print("📊 Estatísticas de geração:")
	print("  - Total de objetos: %d" % stats.total_objects)
	print("  - NPCs: %d" % stats.npcs)
	print("  - Árvores: %d" % stats.trees)
	print("  - Rochas: %d" % stats.rocks)
	print("  - Itens: %d" % stats.items)
	
	# Verificar tipos de personagens criados
	verify_character_types()

func verify_character_types():
	print("🔍 Verificando tipos de personagens criados:")
	
	var npc_count = 0
	var enemy_count = 0
	var boss_count = 0
	var creature_count = 0
	
	for child in test_world_node.get_children():
		if child is CityNPC:
			npc_count += 1
			print("  👤 NPC: %s (tipo: %s)" % [child.name, child.npc_type])
		elif child is ForestEnemy:
			enemy_count += 1
			print("  👹 Inimigo: %s (tipo: %s)" % [child.name, child.enemy_type])
		elif child is DungeonBoss:
			boss_count += 1
			print("  👑 Chefe: %s (tipo: %s)" % [child.name, child.boss_type])
		elif child is SwampCreature:
			creature_count += 1
			print("  🐸 Criatura: %s (tipo: %s)" % [child.name, child.creature_type])
	
	print("📈 Resumo de personagens:")
	print("  - NPCs: %d" % npc_count)
	print("  - Inimigos: %d" % enemy_count)
	print("  - Chefes: %d" % boss_count)
	print("  - Criaturas: %d" % creature_count)

func _input(event):
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_1:
				test_environment("city")
			KEY_2:
				test_environment("forest")
			KEY_3:
				test_environment("dungeon")
			KEY_4:
				test_environment("swamp")
			KEY_R:
				get_tree().reload_current_scene()
