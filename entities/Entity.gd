extends CharacterBody2D
class_name RPGEntity

# ===== CLASSE BASE ENTITY =====
# Classe base para todos os personagens do jogo

signal health_changed(new_health: int, max_health: int)
signal died

@export var entity_name: String = "Entity"
@export var max_health: int = 100 : set = set_max_health
@export var current_health: int = 100 : set = set_health

var is_alive: bool = true

func _ready():
	current_health = max_health
	print("Entity '", entity_name, "' inicializada!")

func set_max_health(value: int):
	max_health = max(1, value)
	
	# Ajustar health atual se necessário
	if current_health > max_health:
		current_health = max_health
	
	health_changed.emit(current_health, max_health)

func set_health(value: int):
	var old_health = current_health
	current_health = clamp(value, 0, max_health)
	
	if current_health != old_health:
		health_changed.emit(current_health, max_health)
		
		# Verificar morte
		if current_health <= 0 and is_alive:
			die()

func heal(amount: int):
	set_health(current_health + amount)
	print(entity_name, " curou ", amount, " HP (", current_health, "/", max_health, ")")

func take_damage(amount: int, _source: Node = null):
	var damage_taken = max(0, amount)
	set_health(current_health - damage_taken)
	print(entity_name, " recebeu ", damage_taken, " de dano (", current_health, "/", max_health, ")")

func die():
	if not is_alive:
		return
	
	is_alive = false
	died.emit()
	print(entity_name, " morreu!")

func revive(health_amount: int = -1):
	if is_alive:
		return
	
	is_alive = true
	
	if health_amount <= 0:
		health_amount = max_health
	
	set_health(health_amount)
	print(entity_name, " reviveu com ", current_health, " HP!")

# Métodos para salvar/carregar
func get_save_data() -> Dictionary:
	return {
		"entity_name": entity_name,
		"max_health": max_health,
		"current_health": current_health,
		"is_alive": is_alive,
		"position": {
			"x": position.x,
			"y": position.y
		}
	}

func load_save_data(data: Dictionary):
	if data.has("entity_name"):
		entity_name = data["entity_name"]
	
	if data.has("max_health"):
		max_health = data["max_health"]
	
	if data.has("current_health"):
		current_health = data["current_health"]
	
	if data.has("is_alive"):
		is_alive = data["is_alive"]
	
	if data.has("position"):
		var pos_data = data["position"]
		position = Vector2(pos_data["x"], pos_data["y"])

# Getters
func get_health_percentage() -> float:
	if max_health <= 0:
		return 0.0
	return float(current_health) / float(max_health)

func get_entity_name() -> String:
	return entity_name

func get_max_health() -> int:
	return max_health

func get_current_health() -> int:
	return current_health
