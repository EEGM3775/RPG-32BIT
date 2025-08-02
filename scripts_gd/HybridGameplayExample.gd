# Exemplo de script GDScript para mecânicas 2D e UI
# Demonstra a prototipagem rápida e flexível do GDScript
# 
# Use GDScript para:
# - Prototipagem rápida de mecânicas (Zelda/Terraria)
# - Sistema de UI e interface
# - Controle de Tilemap e renderização 2D
# - Lógica de gameplay simples

extends Node2D

# Referência ao gerador C# para tarefas pesadas
var world_generator

func _ready():
    print("=== ABORDAGEM HÍBRIDA GODOT ===")
    print("GDScript: Prototipagem rápida + Mecânicas 2D")
    print("C#: Geração processual + Performance")
    
    # Instanciar o gerador C# para tarefas computacionalmente intensivas
    world_generator = preload("res://scripts_cs/ProceduralWorldGenerator.cs").new()
    add_child(world_generator)
    
    # Exemplo: GDScript chama C# para gerar mundo
    generate_sample_world()

func generate_sample_world():
    print("\n--- Exemplo de Integração Híbrida ---")
    print("GDScript solicitando geração de chunk ao C#...")
    
    # C# faz o trabalho pesado de geração
    world_generator.GenerateAndPrintChunk(0, 0)
    
    print("GDScript pode agora usar os dados para renderizar no Tilemap!")
    print("Vantagem: Performance do C# + Flexibilidade do GDScript")

# Exemplo de mecânica 2D simples em GDScript (estilo Zelda/Terraria)
func handle_player_input():
    if Input.is_action_pressed("ui_right"):
        position.x += 100 * get_process_delta_time()
    if Input.is_action_pressed("ui_left"):
        position.x -= 100 * get_process_delta_time()
    # GDScript é perfeito para este tipo de lógica de gameplay

func _process(_delta):
    # Exemplo de lógica de game loop em GDScript
    handle_player_input()
