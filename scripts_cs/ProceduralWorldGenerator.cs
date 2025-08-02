using Godot;
using System;

/// <summary>
/// Exemplo de uso de C# para geração processual de mundos (estilo Minecraft)
/// Demonstra o poder do C# para algoritmos complexos e tarefas intensivas
/// </summary>
public partial class ProceduralWorldGenerator : Node
{
    private Random random = new Random();
    
    /// <summary>
    /// Gera um chunk de mundo proceduralmente
    /// C# é ideal para este tipo de tarefa computacionalmente intensiva
    /// </summary>
    public int[,] GenerateChunk(int chunkX, int chunkY, int chunkSize = 16)
    {
        int[,] chunk = new int[chunkSize, chunkSize];
        
        for (int x = 0; x < chunkSize; x++)
        {
            for (int y = 0; y < chunkSize; y++)
            {
                // Algoritmo simplificado de geração processual
                float worldX = chunkX * chunkSize + x;
                float worldY = chunkY * chunkSize + y;
                
                // Usar noise para gerar terreno
                float noiseValue = (float)GD.Randf() * 0.5f + (float)Math.Sin(worldX * 0.1f) * (float)Math.Cos(worldY * 0.1f) * 0.5f;
                
                if (noiseValue > 0.5f)
                    chunk[x, y] = 1; // Grama
                else if (noiseValue > 0.3f)
                    chunk[x, y] = 2; // Terra
                else
                    chunk[x, y] = 3; // Pedra
            }
        }
        
        return chunk;
    }
    
    /// <summary>
    /// Exemplo de como o GDScript pode chamar este método C#
    /// para obter dados de geração processual
    /// </summary>
    public void GenerateAndPrintChunk(int x, int y)
    {
        int[,] chunk = GenerateChunk(x, y);
        GD.Print($"Chunk ({x}, {y}) gerado com C# - Performance otimizada!");
        GD.Print("Use GDScript para renderizar este chunk no Tilemap!");
    }
}
