# ===== NPCS DA CIDADE - PERSONAGENS AMIGÁVEIS =====
# Sistema de NPCs urbanos com diálogos, lojas e missões

extends RetroCharacterBase
class_name CityNPC

# ===== TIPOS DE NPCS DA CIDADE =====
enum CityNPCType {
	GUARD,       # Guarda da cidade
	MERCHANT,    # Comerciante
	NOBLE,       # Nobre
	BEGGAR,      # Mendigo
	CHILD,       # Criança
	ELDER,       # Ancião
	BLACKSMITH,  # Ferreiro
	PRIEST       # Sacerdote
}

# ===== SINAIS ESPECÍFICOS =====
signal dialogue_started(npc: CityNPC, dialogue: Array[String])
signal dialogue_ended(npc: CityNPC)
signal shop_opened(npc: CityNPC, items: Array[Dictionary])
signal quest_offered(npc: CityNPC, quest: Dictionary)
signal service_requested(npc: CityNPC, service: String)

# ===== PROPRIEDADES EXPORTADAS =====
@export_group("🏛️ Tipo de NPC")
@export var npc_type: CityNPCType = CityNPCType.GUARD
@export var npc_occupation: String = "Guarda"
@export var npc_description: String = "Um guarda dedicado da cidade."

@export_group("💬 Sistema de Diálogo")
@export var dialogue_lines: Array[String] = [
	"Olá, aventureiro!",
	"Bem-vindo à nossa cidade!",
	"Posso ajudá-lo em algo?"
]
@export var has_random_dialogues: bool = true
@export var dialogue_cooldown: float = 3.0

@export_group("🛒 Loja (se aplicável)")
@export var is_merchant: bool = false
@export var shop_name: String = "Loja Geral"
@export var shop_items: Array[Dictionary] = []
@export var buy_rate: float = 0.5  # Taxa de compra (50% do valor)
@export var sell_rate: float = 1.2  # Taxa de venda (120% do valor base)

@export_group("📜 Missões (se aplicável)")
@export var has_quest: bool = false
@export var quest_data: Dictionary = {}
@export var quest_completed: bool = false

@export_group("🔧 Serviços (se aplicável)")
@export var provides_service: bool = false
@export var service_type: String = ""  # "repair", "enchant", "heal", "info"
@export var service_cost: int = 10

# ===== VARIÁVEIS INTERNAS =====
var current_dialogue_index: int = 0
var is_player_nearby: bool = false
var last_interaction_time: float = 0.0
var interaction_area: Area2D
var dialogue_timer: Timer

# Sistema de atributos e inventário
var equipment_slots: Dictionary = {}
var gold: int = 0
var wisdom: int = 0
var strength: int = 0

# Comportamento específico
var patrol_points: Array[Vector2] = []
var current_patrol_index: int = 0
var idle_actions: Array[String] = ["look_around", "stretch", "check_equipment"]
var current_idle_action: String = ""

# ===== INICIALIZAÇÃO =====
func _ready():
	character_category = CharacterCategory.NPC_FRIENDLY
	spawn_environment = "city"
	setup_city_npc()
	setup_interaction_system()
	setup_npc_behavior()
	apply_npc_type_settings()
	super._ready()

func setup_city_npc():
	# Configurações básicas para NPCs urbanos
	base_speed = 50.0  # NPCs mais lentos
	detection_range = 80.0
	can_climb = false
	can_swim = false
	can_fly = false
	
	# NPCs são mais resistentes em suas cidades
	max_health += 20
	
	# Inicializar slots de equipamento
	equipment_slots = {
		"weapon": {},
		"armor": {},
		"helmet": {},
		"boots": {},
		"gloves": {},
		"ring1": {},
		"ring2": {},
		"amulet": {}
	}

func setup_interaction_system():
	# Área de interação
	interaction_area = Area2D.new()
	interaction_area.name = "InteractionArea"
	
	var area_collision = CollisionShape2D.new()
	var area_shape = CircleShape2D.new()
	area_shape.radius = 48.0
	area_collision.shape = area_shape
	interaction_area.add_child(area_collision)
	add_child(interaction_area)
	
	# Conectar sinais
	interaction_area.body_entered.connect(_on_interaction_area_entered)
	interaction_area.body_exited.connect(_on_interaction_area_exited)
	
	# Timer para diálogo
	dialogue_timer = Timer.new()
	dialogue_timer.name = "DialogueTimer"
	dialogue_timer.wait_time = dialogue_cooldown
	dialogue_timer.one_shot = true
	add_child(dialogue_timer)

func setup_npc_behavior():
	# Configurar patrulhamento se for guarda
	if npc_type == CityNPCType.GUARD:
		setup_guard_patrol()
	
	# Timer para ações idle
	var idle_timer = Timer.new()
	idle_timer.name = "IdleTimer"
	idle_timer.wait_time = randf_range(5.0, 15.0)
	idle_timer.timeout.connect(_on_idle_timer_timeout)
	add_child(idle_timer)
	idle_timer.start()

func apply_npc_type_settings():
	match npc_type:
		CityNPCType.GUARD:
			apply_guard_settings()
		CityNPCType.MERCHANT:
			apply_merchant_settings()
		CityNPCType.NOBLE:
			apply_noble_settings()
		CityNPCType.BEGGAR:
			apply_beggar_settings()
		CityNPCType.CHILD:
			apply_child_settings()
		CityNPCType.ELDER:
			apply_elder_settings()
		CityNPCType.BLACKSMITH:
			apply_blacksmith_settings()
		CityNPCType.PRIEST:
			apply_priest_settings()

func apply_guard_settings():
	character_name = "Guarda da Cidade"
	max_health = 120
	base_damage = 15
	base_defense = 8
	base_speed = 70.0
	
	# Equipar com lança e armadura
	equipment_slots["weapon"] = {"name": "Lança da Guarda", "damage": 12, "type": "spear"}
	equipment_slots["armor"] = {"name": "Armadura da Guarda", "defense": 5, "type": "armor"}
	
	dialogue_lines = [
		"Alto! Estado o vosso negócio na cidade.",
		"Mantenham a ordem e sigam as leis.",
		"Esta cidade está sob nossa proteção.",
		"Relatem qualquer atividade suspeita."
	]

func apply_merchant_settings():
	character_name = "Comerciante"
	max_health = 80
	base_speed = 60.0
	is_merchant = true
	shop_name = "Mercadorias Gerais"
	
	# Inventário básico
	shop_items = [
		{"name": "Poção de Vida", "price": 25, "type": "consumable", "effect": "heal", "power": 50},
		{"name": "Poção de Mana", "price": 30, "type": "consumable", "effect": "restore_mana", "power": 40},
		{"name": "Espada de Ferro", "price": 150, "type": "weapon", "damage": 18, "durability": 100},
		{"name": "Armadura de Couro", "price": 100, "type": "armor", "defense": 6, "durability": 80},
		{"name": "Anel de Força", "price": 200, "type": "accessory", "strength": 2}
	]
	
	dialogue_lines = [
		"Bem-vindo à minha loja!",
		"Tenho os melhores produtos da região!",
		"Que tal dar uma olhada nas minhas mercadorias?",
		"Preços justos e qualidade garantida!"
	]

func apply_noble_settings():
	character_name = "Nobre"
	max_health = 70
	base_speed = 40.0  # Nobres caminham devagar
	gold = 500  # Nobres têm mais dinheiro
	
	dialogue_lines = [
		"Ah, um aventureiro... Interessante.",
		"Esta cidade prospera sob nossa liderança.",
		"Esperamos que aprecie nossa hospitalidade.",
		"Mantenham-se dignos em nossa presença."
	]

func apply_beggar_settings():
	character_name = "Mendigo"
	max_health = 40
	base_speed = 30.0
	
	dialogue_lines = [
		"Por favor, uma moeda para um pobre?",
		"Não tenho onde dormir hoje...",
		"Os tempos estão difíceis para os necessitados.",
		"Que os deuses abençoem vossa bondade."
	]

func apply_child_settings():
	character_name = "Criança"
	max_health = 30
	base_speed = 90.0  # Crianças são rápidas
	sprite_scale = Vector2(1.5, 1.5)  # Menor que adultos
	
	dialogue_lines = [
		"Olá! Você é um aventureiro de verdade?",
		"Wow! Você tem uma espada!",
		"Minha mãe disse para não falar com estranhos...",
		"Você já lutou contra um dragão?"
	]

func apply_elder_settings():
	character_name = "Ancião"
	max_health = 60
	base_speed = 25.0  # Muito lento
	wisdom += 10  # Anciãos são sábios
	has_quest = true
	
	quest_data = {
		"title": "Memórias Perdidas",
		"description": "Encontre um item perdido há muito tempo.",
		"reward_gold": 100,
		"reward_exp": 150
	}
	
	dialogue_lines = [
		"Ah, jovem aventureiro... Aproxime-se.",
		"Já vi muitas coisas em meus longos anos...",
		"Talvez possa me ajudar com algo importante.",
		"A sabedoria vem com a experiência."
	]

func apply_blacksmith_settings():
	character_name = "Ferreiro"
	max_health = 100
	base_damage = 20
	strength += 5
	provides_service = true
	service_type = "repair"
	service_cost = 15
	
	dialogue_lines = [
		"Bem-vindo à minha forja!",
		"Posso reparar seus equipamentos.",
		"Trabalho apenas com os melhores metais.",
		"Uma arma bem cuidada salva vidas."
	]

func apply_priest_settings():
	character_name = "Sacerdote"
	max_health = 90
	max_mana = 100
	wisdom += 8
	provides_service = true
	service_type = "heal"
	service_cost = 20
	
	dialogue_lines = [
		"Que a luz dos deuses vos proteja.",
		"Posso curar vossas feridas, se necessário.",
		"A fé é a maior proteção do aventureiro.",
		"Rezemos pela vossa jornada segura."
	]

# ===== SISTEMA DE IA =====
func update_ai_behavior():
	if is_player_nearby:
		handle_player_interaction()
	else:
		handle_normal_behavior()

func handle_normal_behavior():
	match npc_type:
		CityNPCType.GUARD:
			handle_guard_patrol()
		CityNPCType.MERCHANT:
			handle_merchant_behavior()
		CityNPCType.CHILD:
			handle_child_behavior()
		_:
			handle_generic_behavior()

func handle_guard_patrol():
	if patrol_points.size() > 0:
		var target_point = patrol_points[current_patrol_index]
		var distance = global_position.distance_to(target_point)
		
		if distance > 16:
			# Mover em direção ao ponto de patrulha
			var direction = (target_point - global_position).normalized()
			velocity = direction * base_speed
			current_animation_state = "walk"
		else:
			# Chegou ao ponto, ir para o próximo
			current_patrol_index = (current_patrol_index + 1) % patrol_points.size()
			velocity = Vector2.ZERO
			current_animation_state = "idle"

func handle_merchant_behavior():
	# Comerciantes ficam próximos às suas lojas
	var distance_from_spawn = global_position.distance_to(spawn_position)
	
	if distance_from_spawn > 32:
		# Voltar para a loja
		var direction = (spawn_position - global_position).normalized()
		velocity = direction * base_speed * 0.5
		current_animation_state = "walk"
	else:
		velocity = Vector2.ZERO
		current_animation_state = "idle"

func handle_child_behavior():
	# Crianças correm aleatoriamente
	if randf() < 0.02:  # 2% de chance por frame
		var random_direction = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
		velocity = random_direction * base_speed
		current_animation_state = "run"
	elif velocity.length() > 0:
		velocity = velocity.move_toward(Vector2.ZERO, base_speed * 2 * get_process_delta_time())

func handle_generic_behavior():
	# Comportamento padrão - ficar parado ou andar um pouco
	if velocity.length() > 0:
		velocity = velocity.move_toward(Vector2.ZERO, base_speed * get_process_delta_time())
	else:
		current_animation_state = "idle"

func handle_player_interaction():
	# Virar para o jogador quando próximo
	var player = get_tree().get_first_node_in_group("players")
	if player:
		facing_direction = (player.global_position - global_position).normalized()

# ===== SISTEMA DE INTERAÇÃO =====
func _on_interaction_area_entered(body):
	if body.is_in_group("players"):
		is_player_nearby = true
		# Mostrar indicador de interação
		show_interaction_indicator(true)

func _on_interaction_area_exited(body):
	if body.is_in_group("players"):
		is_player_nearby = false
		show_interaction_indicator(false)

func show_interaction_indicator(show: bool):
	# Sistema de indicadores visuais será implementado separadamente
	if show:
		print("💬 Pressione E para interagir com %s" % character_name)

func interact(player: Node2D):
	if dialogue_timer.time_left > 0:
		return
	
	dialogue_timer.start()
	last_interaction_time = Time.get_ticks_msec() / 1000.0
	
	# Parar movimento durante interação
	velocity = Vector2.ZERO
	current_animation_state = "interact"
	
	# Virar para o jogador
	facing_direction = (player.global_position - global_position).normalized()
	
	# Determinar tipo de interação
	if is_merchant and Input.is_action_pressed("ui_select"):
		open_shop(player)
	elif has_quest and not quest_completed:
		offer_quest(player)
	elif provides_service:
		offer_service(player)
	else:
		start_dialogue(player)

func start_dialogue(player: Node2D):
	var dialogue = get_current_dialogue()
	dialogue_started.emit(self, dialogue)
	
	# Avançar índice do diálogo
	if has_random_dialogues:
		current_dialogue_index = randi() % dialogue_lines.size()
	else:
		current_dialogue_index = (current_dialogue_index + 1) % dialogue_lines.size()
	
	# Timer para encerrar diálogo
	get_tree().create_timer(3.0).timeout.connect(func(): dialogue_ended.emit(self))

func get_current_dialogue() -> Array[String]:
	if dialogue_lines.is_empty():
		return ["..."]
	
	return [dialogue_lines[current_dialogue_index]]

func open_shop(player: Node2D):
	if not is_merchant:
		return
	
	shop_opened.emit(self, shop_items)
	print("🛒 Loja '%s' aberta!" % shop_name)

func offer_quest(player: Node2D):
	if not has_quest or quest_completed:
		return
	
	quest_offered.emit(self, quest_data)
	print("📜 Missão oferecida: %s" % quest_data.get("title", "Missão Sem Nome"))

func offer_service(player: Node2D):
	if not provides_service:
		return
	
	service_requested.emit(self, service_type)
	
	match service_type:
		"repair":
			print("🔧 Serviço de reparo disponível por %d moedas" % service_cost)
		"heal":
			print("❤️ Serviço de cura disponível por %d moedas" % service_cost)
		"enchant":
			print("✨ Serviço de encantamento disponível por %d moedas" % service_cost)

func provide_service(player: Node2D, service: String) -> bool:
	if not provides_service or service != service_type:
		return false
	
	# Verificar se o jogador tem dinheiro
	if player.gold < service_cost:
		start_dialogue_line("Você não tem moedas suficientes.")
		return false
	
	player.gold -= service_cost
	
	match service:
		"heal":
			player.heal(player.max_health)
			start_dialogue_line("Que a luz cure vossas feridas!")
			return true
		"repair":
			repair_player_equipment(player)
			start_dialogue_line("Seus equipamentos estão como novos!")
			return true
		"enchant":
			# Sistema de encantamento será implementado
			start_dialogue_line("Magia antiga flui por vossa arma!")
			return true
	
	return false

func repair_player_equipment(player: Node2D):
	# Reparar todos os equipamentos do jogador
	for slot in player.equipment_slots:
		var item = player.equipment_slots[slot]
		if item and "durability" in item:
			item["durability"] = item.get("max_durability", 100)

func start_dialogue_line(text: String):
	dialogue_started.emit(self, [text])
	get_tree().create_timer(2.0).timeout.connect(func(): dialogue_ended.emit(self))

# ===== CONFIGURAÇÃO DE PATRULHA =====
func setup_guard_patrol():
	# Criar pontos de patrulha em volta da posição inicial
	var base_pos = spawn_position
	patrol_points = [
		base_pos + Vector2(50, 0),
		base_pos + Vector2(50, 50),
		base_pos + Vector2(0, 50),
		base_pos + Vector2(-50, 50),
		base_pos + Vector2(-50, 0),
		base_pos + Vector2(-50, -50),
		base_pos + Vector2(0, -50),
		base_pos + Vector2(50, -50)
	]

func set_patrol_route(points: Array[Vector2]):
	patrol_points = points
	current_patrol_index = 0

# ===== AÇÕES IDLE =====
func _on_idle_timer_timeout():
	if not is_player_nearby and current_animation_state == "idle":
		perform_idle_action()
	
	# Reiniciar timer com tempo aleatório
	var idle_timer = get_node("IdleTimer")
	idle_timer.wait_time = randf_range(5.0, 15.0)
	idle_timer.start()

func perform_idle_action():
	if idle_actions.is_empty():
		return
	
	current_idle_action = idle_actions[randi() % idle_actions.size()]
	
	match current_idle_action:
		"look_around":
			# Virar para direções aleatórias
			facing_direction = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
		"stretch":
			# Animação de alongamento
			current_animation_state = "interact"
			get_tree().create_timer(2.0).timeout.connect(func(): current_animation_state = "idle")
		"check_equipment":
			# Verificar equipamentos
			current_animation_state = "interact"
			get_tree().create_timer(1.5).timeout.connect(func(): current_animation_state = "idle")

# ===== OVERRIDE DA CLASSE BASE =====
func get_character_type_enum():
	match npc_type:
		CityNPCType.GUARD:
			return 4  # CITY_GUARD
		CityNPCType.MERCHANT:
			return 5  # CITY_MERCHANT
		CityNPCType.NOBLE:
			return 6  # CITY_NOBLE
		CityNPCType.BEGGAR:
			return 7  # CITY_BEGGAR
		CityNPCType.CHILD:
			return 8  # CITY_CHILD
		CityNPCType.ELDER:
			return 9  # CITY_ELDER
		CityNPCType.BLACKSMITH:
			return 10 # CITY_BLACKSMITH
		CityNPCType.PRIEST:
			return 11 # CITY_PRIEST
		_:
			return 4

func handle_death():
	print("💔 NPC %s foi morto! Isto pode ter consequências..." % character_name)
	# NPCs mortos podem afetar a reputação do jogador

func get_character_info() -> Dictionary:
	var base_info = super.get_character_info()
	base_info.merge({
		"npc_type": CityNPCType.keys()[npc_type],
		"occupation": npc_occupation,
		"is_merchant": is_merchant,
		"has_quest": has_quest,
		"provides_service": provides_service,
		"service_type": service_type,
		"shop_items": shop_items.size() if is_merchant else 0,
		"dialogue_lines": dialogue_lines.size()
	})
	return base_info
