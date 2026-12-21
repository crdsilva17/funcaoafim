import 'package:flutter/widgets.dart' show TextEditingController;

/// Validadores dos formulários. Seguem as mesmas regras do back-end
/// (nome até 120 caracteres, senha de 6 a 72).

final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validarNome(String? valor) {
  final texto = valor?.trim() ?? '';
  if (texto.isEmpty) return 'Informe o nome.';
  if (texto.length > 120) return 'O nome deve ter no máximo 120 caracteres.';
  return null;
}

String? validarEmail(String? valor) {
  final texto = valor?.trim() ?? '';
  if (texto.isEmpty) return 'Informe o e-mail.';
  if (!_emailRegex.hasMatch(texto)) return 'E-mail inválido.';
  return null;
}

/// No login só exigimos que a senha não esteja vazia.
String? validarSenhaLogin(String? valor) {
  if (valor == null || valor.isEmpty) return 'Informe a senha.';
  return null;
}

String? validarNovaSenha(String? valor) {
  if (valor == null || valor.isEmpty) return 'Informe a senha.';
  if (valor.length < 6 || valor.length > 72) {
    return 'A senha deve ter de 6 a 72 caracteres.';
  }
  return null;
}

String? Function(String?) validarConfirmacao(TextEditingController senha) {
  return (valor) => valor == senha.text ? null : 'As senhas não conferem.';
}
