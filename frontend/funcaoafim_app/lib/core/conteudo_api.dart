import '../models/conquista.dart';
import '../models/modulo_resumo.dart';
import '../models/perfil.dart';
import '../models/questao.dart';
import '../models/resposta_resultado.dart';
import '../models/revisao.dart';
import 'api_client.dart';

/// Chamadas tipadas aos endpoints de conteúdo do back-end.
/// Todas lançam [ApiException] com mensagem pronta para o usuário.
class ConteudoApi {
  ConteudoApi(this._api);

  final ApiClient _api;

  Future<List<ModuloResumo>> modulos() async {
    final json = await _api.get('/api/modulos') as List<dynamic>;
    return json.map((e) => ModuloResumo.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Questao>> questoes(int moduloId) async {
    final json = await _api.get('/api/modulos/$moduloId/questoes') as List<dynamic>;
    return json.map((e) => Questao.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<RespostaResultado> responder(int questaoId, String resposta) async {
    final json = await _api.post(
      '/api/questoes/$questaoId/responder',
      body: {'resposta': resposta},
    ) as Map<String, dynamic>;
    return RespostaResultado.fromJson(json);
  }

  Future<IndiceRevisao> revisaoIndice() async {
    final json = await _api.get('/api/revisao') as Map<String, dynamic>;
    return IndiceRevisao.fromJson(json);
  }

  /// [moduloId] 0 = visão geral.
  Future<ConteudoRevisao> revisao(int moduloId) async {
    final json = await _api.get('/api/revisao/$moduloId') as Map<String, dynamic>;
    return ConteudoRevisao.fromJson(json);
  }

  Future<Perfil> perfil() async {
    final json = await _api.get('/api/me') as Map<String, dynamic>;
    return Perfil.fromJson(json);
  }

  Future<List<Conquista>> conquistas() async {
    final json = await _api.get('/api/me/conquistas') as List<dynamic>;
    return json.map((e) => Conquista.fromJson(e as Map<String, dynamic>)).toList();
  }
}
