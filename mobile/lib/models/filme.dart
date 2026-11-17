/// Representa um filme vindo da API Django (GET /api/filmes/).
class Filme {
  final int id;
  final String titulo;
  final String imagemUrl;
  final String duracao;
  final int anoLancamento;
  final String nota;

  Filme({
    required this.id,
    required this.titulo,
    required this.imagemUrl,
    required this.duracao,
    required this.anoLancamento,
    required this.nota,
  });

  factory Filme.fromJson(Map<String, dynamic> json) {
    return Filme(
      id: json['id'] as int,
      titulo: json['titulo'] as String,
      imagemUrl: json['imagem_url'] as String,
      duracao: json['duracao'] as String,
      anoLancamento: json['ano_lancamento'] as int,
      // "nota" vem como string do DRF (DecimalField), ex: "5.0"
      nota: json['nota'].toString(),
    );
  }
}
