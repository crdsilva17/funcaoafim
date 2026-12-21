import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funcaoafim_app/core/validators.dart';

void main() {
  group('validarEmail', () {
    test('aceita e-mails válidos', () {
      expect(validarEmail('aluno@exemplo.com'), isNull);
      expect(validarEmail('  aluno@exemplo.com.br '), isNull);
    });

    test('rejeita vazio e formatos inválidos', () {
      expect(validarEmail(null), isNotNull);
      expect(validarEmail(''), isNotNull);
      expect(validarEmail('aluno'), isNotNull);
      expect(validarEmail('aluno@'), isNotNull);
      expect(validarEmail('aluno@exemplo'), isNotNull);
      expect(validarEmail('alu no@exemplo.com'), isNotNull);
    });
  });

  group('validarNovaSenha', () {
    test('exige de 6 a 72 caracteres', () {
      expect(validarNovaSenha('12345'), isNotNull);
      expect(validarNovaSenha('123456'), isNull);
      expect(validarNovaSenha('a' * 72), isNull);
      expect(validarNovaSenha('a' * 73), isNotNull);
      expect(validarNovaSenha(''), isNotNull);
    });
  });

  group('validarNome', () {
    test('exige nome não vazio de até 120 caracteres', () {
      expect(validarNome('  '), isNotNull);
      expect(validarNome('Ana'), isNull);
      expect(validarNome('a' * 121), isNotNull);
    });
  });

  test('validarConfirmacao compara com a senha digitada', () {
    final senha = TextEditingController(text: 'segredo1');
    final validar = validarConfirmacao(senha);
    expect(validar('segredo1'), isNull);
    expect(validar('outra'), isNotNull);
  });
}
