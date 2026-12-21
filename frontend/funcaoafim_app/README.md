# Front-end Flutter: etapas 2 a 6

Cobre dependências, estrutura de pastas, cliente da API, modelos e autenticação (login, cadastro, token salvo, entrada automática e sair).

## Como instalar

1. Crie o projeto (se ainda não criou) e entre na pasta:
   ```
   flutter create --platforms=web,android funcaoafim_app
   cd funcaoafim_app
   ```
   O nome `funcaoafim_app` é usado nos imports dos testes. Se escolher outro nome, troque `package:funcaoafim_app/` nos arquivos de `test/`.
2. Adicione as dependências (o comando escolhe as versões atuais):
   ```
   flutter pub add http provider shared_preferences
   ```
3. Copie **`lib/`** e **`test/`** deste zip por cima das pastas do projeto, substituindo `main.dart` e `test/widget_test.dart`.
4. Suba o back-end (`http://localhost:8080`) e rode:
   ```
   flutter run -d chrome
   ```

## URL do back-end

| Onde o app roda | Comando |
|---|---|
| Chrome (padrão) | `flutter run -d chrome` |
| Emulador Android | `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080` |
| Celular na mesma rede | `flutter run --dart-define=API_BASE_URL=http://<IP-do-PC>:8080` |

No Android, também é preciso liberar HTTP em `android/app/src/main/AndroidManifest.xml`, na tag `<application ...>`: `android:usesCleartextTraffic="true"`.

## O que testar na mão

1. Abrir o app: aparece o login.
2. Criar conta: entra direto na tela inicial provisória, com a lista dos 8 módulos (módulos 2 a 8 com cadeado).
3. Recarregar a página (F5): continua logado, sem pedir senha.
4. Sair e entrar de novo com a mesma conta.
5. Errar a senha: aparece "E-mail ou senha inválidos.".
6. Parar o back-end e recarregar: aparece "Não foi possível conectar..." com o botão "Tentar de novo".

## Testes automáticos

```
flutter test
```

São validadores, leitura dos JSONs dos modelos e três cenários de tela (login aberto, login recusado, campos inválidos).

## Estrutura

```
lib/
  main.dart, app.dart
  core/      config.dart, api_client.dart, token_storage.dart, validators.dart
  models/    auth_response, modulo_resumo, questao, resposta_resultado, conquista, perfil
  state/     session_state.dart   (login, cadastro, sair, restaurar sessão)
  screens/   auth_gate, login_screen, register_screen, home_screen (provisória)
  widgets/   auth_layout, mensagem_erro
```

## Se algo der errado

- **"Não foi possível conectar ao servidor" no Chrome com o back-end no ar:** quase sempre é CORS. O back-end só libera `http://localhost:*` e `http://127.0.0.1:*`. Abra o app por `localhost`, não pelo IP da máquina.
- **Erro de compilação em `switch` com `=>`:** exige Dart 3 (Flutter 3.10 ou mais novo). Rode `flutter upgrade`.
- **Token guardado no navegador:** na web o `shared_preferences` usa o localStorage. É suficiente para o protótipo e vale citar como limitação no TCC.
