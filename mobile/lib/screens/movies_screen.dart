import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

/// Tela do catálogo de filmes.
///
/// Requisito M do enunciado: StatefulWidget chamado MoviesScreen,
/// responsável por consultar (GET /api/filmes/) e exibir os filmes.
class MoviesScreen extends StatefulWidget {
  const MoviesScreen({super.key});

  @override
  State<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends State<MoviesScreen> {
  late Future<List<Filme>> _futureFilmes;

  @override
  void initState() {
    super.initState();
    // Busca os filmes na API toda vez que a tela é construída — inclusive
    // depois do app ser reiniciado (requisito O).
    _futureFilmes = ApiService.getFilmes();
  }

  Future<void> _recarregar() async {
    setState(() {
      _futureFilmes = ApiService.getFilmes();
    });
    await _futureFilmes;
  }

  Future<void> _sair() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de Filmes'),
        actions: [
          IconButton(
            onPressed: _sair,
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _recarregar,
        child: FutureBuilder<List<Filme>>(
          future: _futureFilmes,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              final mensagem = snapshot.error is ApiException
                  ? (snapshot.error as ApiException).mensagem
                  : 'Erro ao carregar os filmes.';
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(mensagem, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _recarregar,
                        child: const Text('Tentar novamente'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final filmes = snapshot.data ?? [];
            if (filmes.isEmpty) {
              return const Center(child: Text('Nenhum filme encontrado.'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: filmes.length,
              itemBuilder: (context, index) {
                final filme = filmes[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  clipBehavior: Clip.antiAlias,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.network(
                        filme.imagemUrl,
                        width: 90,
                        height: 130,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 90,
                          height: 130,
                          color: Colors.grey[300],
                          child: const Icon(Icons.broken_image),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                filme.titulo,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text('Duração: ${filme.duracao}'),
                              Text('Ano: ${filme.anoLancamento}'),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(Icons.star, size: 16, color: Colors.amber),
                                  const SizedBox(width: 4),
                                  Text(filme.nota),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
