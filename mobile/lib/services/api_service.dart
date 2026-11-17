import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/filme.dart';

/// Erro específico da API, com uma mensagem já pronta pra mostrar na tela.
class ApiException implements Exception {
  final String mensagem;
  ApiException(this.mensagem);
}

class ApiService {
  /// IMPORTANTE: esse endereço depende de onde o backend Django está
  /// rodando e de onde o app Flutter está sendo executado:
  /// - Rodando o app no Chrome, Windows, ou no emulador iOS: use 127.0.0.1.
  /// - Rodando no emulador Android: troque para 10.0.2.2 (é como o
  ///   emulador do Android enxerga o localhost da sua máquina).
  /// - Rodando num celular físico: troque pelo IP da sua máquina na rede
  ///   local (ex: 192.168.0.10) e garanta que o Django está rodando com
  ///   `python manage.py runserver 0.0.0.0:8000`.
  static const String _baseUrl = 'http://127.0.0.1:8000/api';

  static const _chaveAccessToken = 'access_token';
  static const _chaveRefreshToken = 'refresh_token';

  /// POST /api/token/ — autentica e guarda o token JWT no dispositivo.
  static Future<void> login(String username, String password) async {
    final resposta = await http.post(
      Uri.parse('$_baseUrl/token/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    if (resposta.statusCode == 200) {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_chaveAccessToken, dados['access']);
      await prefs.setString(_chaveRefreshToken, dados['refresh']);
    } else {
      throw ApiException('Usuário ou senha inválidos.');
    }
  }

  /// POST /api/usuarios/cadastro/ — cria um novo usuário.
  static Future<void> cadastrar({
    required String username,
    required String password,
    String? email,
  }) async {
    final resposta = await http.post(
      Uri.parse('$_baseUrl/usuarios/cadastro/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'password': password,
        'email': email ?? '',
      }),
    );

    if (resposta.statusCode != 201) {
      final dados = jsonDecode(utf8.decode(resposta.bodyBytes));
      throw ApiException(_extrairMensagemDeErro(dados));
    }
  }

  /// GET /api/filmes/ — exige o token JWT salvo no login.
  static Future<List<Filme>> getFilmes() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_chaveAccessToken);

    if (token == null) {
      throw ApiException('Sessão expirada. Faça login novamente.');
    }

    final resposta = await http.get(
      Uri.parse('$_baseUrl/filmes/'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (resposta.statusCode == 200) {
      final List<dynamic> dados = jsonDecode(utf8.decode(resposta.bodyBytes));
      return dados.map((item) => Filme.fromJson(item)).toList();
    } else if (resposta.statusCode == 401) {
      throw ApiException('Sessão expirada. Faça login novamente.');
    } else {
      throw ApiException('Não foi possível carregar o catálogo de filmes.');
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chaveAccessToken);
    await prefs.remove(_chaveRefreshToken);
  }

  /// O DRF devolve erros no formato {"campo": ["mensagem"]}.
  /// Essa função pega a primeira mensagem pra mostrar pro usuário.
  static String _extrairMensagemDeErro(dynamic dados) {
    try {
      final mapa = dados as Map<String, dynamic>;
      final primeiroValor = mapa.values.first;
      if (primeiroValor is List && primeiroValor.isNotEmpty) {
        return primeiroValor.first.toString();
      }
      return primeiroValor.toString();
    } catch (_) {
      return 'Não foi possível completar o cadastro.';
    }
  }
}
