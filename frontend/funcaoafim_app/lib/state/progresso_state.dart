import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import '../core/conteudo_api.dart';
import '../core/regras.dart';
import '../models/modulo_resumo.dart';
import '../models/perfil.dart';
import '../models/resposta_resultado.dart';
import 'session_state.dart';

/// Progresso do aluno (trilha de módulos + pontuação), compartilhado entre as telas.
///
/// Todas as telas leem daqui, então qualquer atualização (ex.: uma resposta certa)
/// aparece na trilha e no placar sem precisar "puxar para atualizar".
class ProgressoState extends ChangeNotifier {
  ProgressoState({required this.api, required this.session}) {
    session.addListener(_aoMudarSessao);
  }

  final ConteudoApi api;
  final SessionState session;

  List<ModuloResumo>? modulos;
  Perfil? perfil;

  /// Mensagem de erro do último carregamento completo (null se deu certo).
  String? erro;
  bool carregando = false;

  int _versao = 0;
  bool _descartado = false;

  /// Carrega módulos e perfil. Com [silencioso], não mostra o indicador de carregamento
  /// e não troca a tela por uma mensagem de erro (usado para atualizar em segundo plano).
  Future<void> carregar({bool silencioso = false}) async {
    final minhaVersao = ++_versao;
    if (!silencioso) {
      carregando = true;
      erro = null;
      notifyListeners();
    }
    try {
      final resultados = await Future.wait<Object>([api.modulos(), api.perfil()]);
      if (_descartado || minhaVersao != _versao) return; // chegou uma carga mais nova
      modulos = resultados[0] as List<ModuloResumo>;
      perfil = resultados[1] as Perfil;
      erro = null;
    } on ApiException catch (e) {
      if (_descartado || minhaVersao != _versao) return;
      if (!silencioso) erro = e.message;
    } catch (_) {
      if (_descartado || minhaVersao != _versao) return;
      if (!silencioso) erro = 'Não foi possível carregar seu progresso.';
    }
    carregando = false;
    notifyListeners();
  }

  /// Chamado a cada resposta enviada: atualiza o placar na hora e busca a trilha de novo
  /// em segundo plano (percentuais e módulos liberados).
  void aplicarResultado(RespostaResultado r) {
    final atual = perfil;
    if (atual != null) {
      perfil = atual.comPontos(
        r.pontosTotais,
        r.nivel,
        pontosPorNivel - (r.pontosTotais % pontosPorNivel),
      );
      notifyListeners();
    }
    carregar(silencioso: true);
  }

  void limpar() {
    _versao++;
    modulos = null;
    perfil = null;
    erro = null;
    carregando = false;
    notifyListeners();
  }

  void _aoMudarSessao() {
    if (session.status != SessionStatus.autenticado) limpar();
  }

  @override
  void dispose() {
    _descartado = true;
    session.removeListener(_aoMudarSessao);
    super.dispose();
  }
}
