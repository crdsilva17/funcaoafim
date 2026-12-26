import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/session_state.dart';
import '../widgets/eixolab_logo.dart';
import 'home_screen.dart';
import 'login_screen.dart';

/// Decide qual tela mostrar conforme a sessão: carregando, login, tela inicial ou erro de conexão.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final sessao = context.watch<SessionState>();
    return switch (sessao.status) {
      SessionStatus.desconhecido => const Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LogoEixoLab(tamanhoSimbolo: 80, vertical: true, mostrarSlogan: true),
                SizedBox(height: 32),
                CircularProgressIndicator(),
              ],
            ),
          ),
        ),
      SessionStatus.autenticado => const HomeScreen(),
      SessionStatus.naoAutenticado => const LoginScreen(),
      SessionStatus.semConexao => _SemConexao(
          mensagem: sessao.mensagemErro ?? 'Não foi possível conectar ao servidor.',
          aoTentarDeNovo: sessao.restaurarSessao,
          aoSair: sessao.sair,
        ),
    };
  }
}

class _SemConexao extends StatelessWidget {
  const _SemConexao({
    required this.mensagem,
    required this.aoTentarDeNovo,
    required this.aoSair,
  });

  final String mensagem;
  final VoidCallback aoTentarDeNovo;
  final VoidCallback aoSair;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off, size: 56),
                const SizedBox(height: 16),
                Text(mensagem, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: aoTentarDeNovo,
                  child: const Text('Tentar de novo'),
                ),
                TextButton(onPressed: aoSair, child: const Text('Sair')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
