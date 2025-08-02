extends "res://objects/WorldObject.gd"
class_name Obstacle
# Classe específica para obstáculos

@export var obstacle_type: String = "generic"
@export var damage_on_touch: int = 0
@export var can_be_destroyed: bool = false
@export var destruction_health: int = 100

var current_health: int

func _ready():
	super._ready()
	current_health = destruction_health
	object_name = "Obstacle"
	is_interactive = can_be_destroyed

func setup_visual(sprite_texture: Texture2D, sprite_color: Color, sprite_scale: Vector2):
	var sprite = Sprite2D.new()
	sprite.texture = sprite_texture
	sprite.modulate = sprite_color
	sprite.scale = sprite_scale
	add_child(sprite)

func setup_collision(collision_size: Vector2):
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = collision_size
	collision.shape = shape
	add_child(collision)

func take_damage(amount: int):
	if can_be_destroyed:
		current_health -= amount
		if current_health <= 0:
			destroy_obstacle()

func destroy_obstacle():
	# Efeito de destruição
	create_destruction_effect()
	queue_free()

func create_destruction_effect():
	# Criar partículas de destruição
	for i in range(5):
		var particle = Sprite2D.new()
		particle.texture = preload("res://icon.svg")
		particle.modulate = Color.GRAY
		particle.scale = Vector2(0.1, 0.1)
		particle.position = global_position
		get_parent().add_child(particle)
		
		# Animar partícula
		var tween = create_tween()
		var random_dir = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
		tween.parallel().tween_property(particle, "position", global_position + random_dir * 100, 1.0)
		tween.parallel().tween_property(particle, "modulate:a", 0.0, 1.0)
		
		await tween.finished
		particle.queue_free()

func on_interact():
	if can_be_destroyed:
		take_damage(25)
		print("Atacando obstáculo! Vida: %d/%d" % [current_health, destruction_health])
