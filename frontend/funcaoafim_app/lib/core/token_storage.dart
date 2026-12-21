import 'package:shared_preferences/shared_preferences.dart';

/// Guarda o token JWT entre execuções do app.
///
/// Na web isso vai para o localStorage do navegador, o que é aceitável para o
/// protótipo, mas não é o armazenamento mais seguro (vale citar como limitação).
class TokenStorage {
  static const String _chave = 'auth_token';

  Future<String?> ler() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_chave);
  }

  Future<void> salvar(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_chave, token);
  }

  Future<void> limpar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chave);
  }
}
