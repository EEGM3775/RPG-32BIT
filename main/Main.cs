using Godot;

/// <summary>
/// Recomendação Primária: Godot Engine com uma Abordagem Híbrida GDScript/C#
/// 
/// A combinação de um design superior focado em 2D, sistemas de Tilemap e UI excecionalmente 
/// capazes e a flexibilidade estratégica do modelo de linguagem híbrida torna o Godot Engine 
/// a escolha ideal para os requisitos complexos e variados deste projeto.
/// 
/// Justificação: O Godot oferece o caminho mais rápido para a prototipagem das mecânicas de 
/// Zelda e Terraria através do GDScript, ao mesmo tempo que fornece o poder bruto do C# para 
/// a exigente tarefa da geração processual de mundos ao estilo de Minecraft. O seu sistema 
/// de cenas como tiles é uma vantagem única para a criação de mundos interativos. O custo 
/// da publicação em consolas é uma despesa conhecida e orçamentável, tornando-o competitivo 
/// com outras opções profissionais e permitindo que a decisão seja baseada no mérito técnico 
/// superior do motor para este tipo específico de jogo.
/// </summary>
public partial class Main : Node
{
	public override void _Ready()
	{
		GD.Print("C# script pronto para geração processual e algoritmos complexos!");
		GD.Print("Godot híbrido: GDScript para prototipagem + C# para performance!");
	}

	public void CallCSharpMethod()
	{
		GD.Print("Método C# chamado pelo GDScript - exemplo de integração híbrida!");
		GD.Print("Use C# para: Geração de mundos, algoritmos complexos, performance crítica");
		GD.Print("Use GDScript para: Prototipagem rápida, UI, mecânicas 2D, Tilemap");
	}
}
