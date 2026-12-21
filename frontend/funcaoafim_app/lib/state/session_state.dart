import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import '../core/token_storage.dart';
import '../models/auth_response.dart';

enum SessionStatus {
  /// Ainda verificando se há um token salvo.
  desconhecido,
  autenticado,
  naoAutenticado,

  /// Havia token salvo, mas o servidor não respondeu (fora do ar, rede, timeout).
  semConexao,
}

/// Estado da sessão do usuário: quem está logado, login, cadastro e logout.
class SessionState extends ChangeNotifier {
  SessionState({required this.api, required this.storage}) {
    // Qualquer chamada autenticada que receba 401 derruba a sessão.
    api.onUnauthorized = () {
      _encerrar();
    };
  }

  final ApiClient api;
  final TokenStorage storage;

  SessionStatus status = SessionStatus.desconhecido;
  String? nome;
  String? email;

  /// Mensagem do último problema de conexão ao restaurar a sessão.
  String? mensagemErro;

  /// Chamado na abertura do app: se houver token salvo, valida no servidor (`GET /api/me`).
  Future<void> restaurarSessao() async {
    status = SessionStatus.desconhecido;
    mensagemErro = null;
    notifyListeners();

    final token = await storage.ler();
    if (token == null) {
      status = SessionStatus.naoAutenticado;
      notifyListeners();
      return;
    }

    api.token = token;
    try {
      final json = await api.get('/api/me') as Map<String, dynamic>;
      nome = json['nome'] as String;
      email = json['email'] as String;
      status = SessionStatus.autenticado;
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        return; // token inválido ou expirado: onUnauthorized já encerrou a sessão
      }
      status = SessionStatus.semConexao;
      mensagemErro = e.message;
    }
    notifyListeners();
  }

  /// Lança [ApiException] se as credenciais forem inválidas.
  Future<void> login(String email, String senha) async {
    final json = await api.post('/api/auth/login', body: {
      'email': email.trim(),
      'senha': senha,
    }) as Map<String, dynamic>;
    await _iniciar(AuthResponse.fromJson(json));
  }

  /// Lança [ApiException] se o e-mail já estiver cadastrado ou os dados forem inválidos.
  Future<void> registrar(String nome, String email, String senha) async {
    final json = await api.post('/api/auth/register', body: {
      'nome': nome.trim(),
      'email': email.trim(),
      'senha': senha,
    }) as Map<String, dynamic>;
    await _iniciar(AuthResponse.fromJson(json));
  }

  Future<void> sair() => _encerrar();

  Future<void> _iniciar(AuthResponse auth) async {
    await storage.salvar(auth.token);
    api.token = auth.token;
    nome = auth.nome;
    email = auth.email;
    mensagemErro = null;
    status = SessionStatus.autenticado;
    notifyListeners();
  }

  Future<void> _encerrar() async {
    api.token = null;
    nome = null;
    email = null;
    mensagemErro = null;
    status = SessionStatus.naoAutenticado;
    notifyListeners();
    await storage.limpar();
  }
}
