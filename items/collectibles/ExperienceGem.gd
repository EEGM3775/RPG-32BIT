extends "res://items/BaseItem.gd"
class_name ExperienceGem
# Item que concede experiência ao jogador

@export var experience_amount: int = 25

func _ready():
	super._ready()
	item_name = "Cristal de Experiência"
	item_id = "exp_gem"
	description = "Um cristal que brilha com energia mágica"
	value = experience_amount
	rarity = "common"
	
	# Setup visual com sprite 16-bit
	setup_retro_gem_visual()
	setup_collision(Vector2(20, 20))

func setup_retro_gem_visual():
	# Remover sprites existentes
	for child in get_children():
		if child is Sprite2D:
			child.queue_free()
	
	# Criar sprite 16-bit direto
	var sprite = Sprite2D.new()
	sprite.texture = create_simple_gem_texture()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2(3, 3)  # Aumentar para melhor visibilidade
	add_child(sprite)
	
	# Adicionar efeito de brilho
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(sprite, "modulate", Color(1.5, 1.5, 1.5, 1.0), 1.0)
	tween.tween_property(sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), 1.0)
	
	print("💎 Gema 16-bit criada!")

# Função para criar textura da gema
func create_simple_gem_texture() -> ImageTexture:
	var image = Image.create(12, 12, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Gema (ciano brilhante)
	var gem_pixels = [
		[0,0,1,1,1,1,0,0],
		[0,1,2,2,2,2,1,0],
		[1,2,3,3,3,3,2,1],
		[1,2,3,3,3,3,2,1],
		[0,1,2,2,2,2,1,0],
		[0,0,1,1,1,1,0,0]
	]
	
	var colors = [Color.TRANSPARENT, Color("#008B8B"), Color("#00CED1"), Color("#AFEEEE")]
	
	for y in range(6):
		for x in range(8):
			var color_index = gem_pixels[y][x]
			if x + 2 < 12 and y + 3 < 12:
				image.set_pixel(x + 2, y + 3, colors[color_index])
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

func on_collected(collector: Node):
	# Dar experiência ao jogador
	if collector.has_method("gain_experience"):
		collector.gain_experience(experience_amount)
	elif collector.has_meta("experience"):
		var current_exp = collector.get_meta("experience", 0)
		collector.set_meta("experience", current_exp + experience_amount)
	
	# Efeito visual específico
	create_exp_effect()
	
	print("💎 Cristal de XP coletado! +%d experiência" % experience_amount)

func create_exp_effect():
	# Criar texto flutuante
	var label = Label.new()
	label.text = "+%d XP" % experience_amount
	label.modulate = Color.GOLD
	label.position = global_position
	label.z_index = 100
	get_parent().add_child(label)
	
	# Animar texto
	var tween = create_tween()
	tween.parallel().tween_property(label, "position", global_position + Vector2(0, -50), 1.0)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 1.0)
	
	await tween.finished
	label.queue_free()
