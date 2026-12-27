# Front-end: EixoLab (Flutter)

App Flutter (web e Android) da plataforma gamificada de função afim. Fica em `frontend/funcaoafim_app/` do repositório `funcaoafim`; visão geral do projeto em [`../../README.md`](../../README.md).

Telas: login e cadastro, mapa do conhecimento (trilha de 8 módulos), questões (múltipla escolha, numérica e reta com gráfico), perfil e conquistas, e revisão de conteúdo.

## Como instalar

1. Requisitos: Flutter 3.41 (Dart 3). Dentro de `frontend/funcaoafim_app/` (onde está o `pubspec.yaml`):
   ```
   flutter pub get
   ```
   Dependências usadas: `http`, `provider`, `shared_preferences` e `material_ui`.
2. Com o back-end no ar em `http://localhost:8080` (veja `backend/README.md`):
   ```
   flutter run -d chrome
   ```

## URL do back-end

A URL vem de `API_BASE_URL` (`lib/core/config.dart`; padrão `http://localhost:8080`).

| Onde o app roda | Comando |
|---|---|
| Chrome (padrão) | `flutter run -d chrome` |
| Emulador Android | `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080` |
| Celular na mesma rede | `flutter run --dart-define=API_BASE_URL=http://<IP-do-PC>:8080` |
| Web servida pelo próprio Spring (produção) | `flutter build web --dart-define=API_BASE_URL=same-origin` |
| APK apontando para o Railway | `flutter build apk --dart-define=API_BASE_URL=https://SEU-APP.up.railway.app` |

`same-origin` usa o endereço de onde a página foi aberta; só vale na web.

No Android com HTTP (desenvolvimento), libere o tráfego sem criptografia em `android/app/src/main/AndroidManifest.xml`, na tag `<application ...>`: `android:usesCleartextTraffic="true"`.

## Publicação

1. `flutter build web --dart-define=API_BASE_URL=same-origin`
2. Apague o conteúdo de `backend/src/main/resources/static/` e copie para lá o **conteúdo** de `build/web` (o `index.html` deve ficar direto em `static/`, não em `static/web/`).
3. Siga a seção "Publicação no Railway" de [`backend/README.md`](../../backend/README.md).

Refaça os passos 1 e 2 a cada nova versão, pois os nomes dos arquivos gerados mudam entre builds.

## O que testar na mão

1. Entrar (ou criar conta): aparece a trilha com os 8 módulos. Só o primeiro está liberado; os outros têm cadeado.
2. Tocar em um módulo bloqueado: aparece um aviso dizendo que é preciso acertar 70% do anterior.
3. Abrir o módulo 1 e responder:
   - Errando: o painel explica o erro, e há "Tentar de novo" e "Pular".
   - Acertando de primeira: o painel mostra os pontos (valor da questão + 50%), a explicação e, quando for o caso, subida de nível, módulo concluído e conquistas.
   - Repetir uma questão já acertada: não soma pontos, e o painel avisa.
4. Chegar ao fim do módulo: o resumo mostra o percentual e se o próximo módulo foi liberado.
5. Voltar à trilha: o progresso do módulo já está atualizado.
6. Nas questões de reta (módulos 4, 5 e 8):
   - O gráfico mostra os pontos do enunciado, e a reta se move conforme os sliders de `a` e `b`.
   - Um ponto fica verde quando a reta passa por ele. Com todos verdes, aparece "A reta passa por todos os pontos. Confirme a resposta."
   - Questão 404 (módulo 4): acerte com a = 2 e b = 1. Questão 504 (módulo 5): a = −2 e b = 4. Questão 804 (módulo 8): a = 5 e b = 10, com eixos "itens" e "R$".
   - Os pontos de cada questão ficam em `lib/core/desafios_reta.dart`, indexados pelo id da questão. Se criar uma nova questão de reta no banco, cadastre os pontos lá. Sem cadastro, o gráfico aparece só com a reta.

## Testes automáticos

```
flutter test
```

Todos os testes passam na última execução. Cobrem validadores, leitura dos JSONs, login (3 cenários), trilha com módulo bloqueado, fluxo completo de resposta com feedback e resumo, a formatação da resposta e da lei da reta, e o gráfico (os gabaritos das 3 questões passam pelos pontos, região visível, escala da grade e o widget com slider).

## Estrutura de código

```
lib/
  main.dart, app.dart
  core/      config, api_client, conteudo_api, token_storage, validators, regras,
             desafios_reta, grafico_utils
  models/    auth_response, modulo_resumo, questao, resposta_resultado, conquista, perfil
  state/     session_state
  screens/   auth_gate, login_screen, register_screen, home_screen (trilha), modulo_screen
  widgets/   auth_layout, mensagem_erro, mapa_conhecimento, feedback_panel,
             resposta_multipla, resposta_numerica, resposta_reta, grafico_reta
```

## Se algo der errado

- **"Não foi possível conectar ao servidor" no Chrome com o back-end no ar:** em desenvolvimento, quase sempre é CORS. O back-end só libera `http://localhost:*` e `http://127.0.0.1:*`; abra o app por `localhost`. Em produção com `same-origin` não há CORS, então confira se o `API_BASE_URL` do build é `same-origin`.
- **"Sessão expirada" ao abrir uma tela:** o app trata todo 401 como sessão vencida. Se acontecer logo após atualizar o app, confirme que o back-end em execução é a versão nova (ex.: `/api/revisao` existe).
- **Módulo abre com erro 403:** a trilha e o back-end discordam sobre o bloqueio. Recarregue a trilha; se persistir, confira `percentualParaLiberar` em `lib/core/regras.dart` (70) contra o `ModuloService` do back-end.
- **Tela em branco na web publicada:** confira se `static/index.html` existe no back-end (e não `static/web/index.html`).
- **Erro de compilação em `switch` com `=>`:** exige Dart 3 (Flutter 3.10 ou mais novo). Rode `flutter upgrade`.

## Flutter com `material_ui` (erro "No Material widget found")

Se o app abrir com `No Material widget found` (TextField vindo de `material_ui`),
o projeto está misturando `package:flutter/material.dart` com `package:material_ui`.
Use um único: este código usa `package:material_ui/material_ui.dart` em todos os arquivos.
Garanta a dependência: `flutter pub add material_ui` e depois `flutter clean && flutter pub get`.

## Etapa 10: progresso compartilhado, placar e perfil

- `lib/state/progresso_state.dart`: trilha + pontuação em um só lugar. Cada resposta atualiza o
  placar na hora e recarrega a trilha em segundo plano; a Home só lê esse estado, então não precisa de refresh manual.
- `PlacarPontos` (nível + pontos) fica na barra superior da Home e dos módulos; tocar abre `PerfilScreen`
  (nível, "faltam X pontos", questões acertadas e conquistas).
- Na Home também dá para puxar a lista para baixo para atualizar.
- Teste manual: concluir o módulo 1 e tocar em "Voltar à trilha" → módulo 1 com ✔, módulo 2 sem cadeado, pontos atualizados.

## Identidade visual EixoLab

- Design system em `lib/theme/`: `eixolab_cores.dart` (paleta), `eixolab_tema.dart` (ThemeData, botões, cartões, campos, progresso, tipografia Roboto), `eixolab_marca.dart` (nome e slogan). Nenhuma tela declara cor própria.
- Logotipo desenhado em código (`lib/widgets/eixolab_logo.dart`): `LogoEixoLab` (completo, claro/escuro, com slogan) e `SimboloEixoLab`.
- Recursos gráficos em `design/marca/` (SVG e PNG); `python design/marca/gerar_marca.py` (Pillow) regenera tudo, inclusive `web/icons/*`, `web/favicon.png` e `android/.../mipmap-*/ic_launcher.png`.
- Passos manuais (arquivos que o `flutter create` gerou):
  1. `web/index.html`: `<title>EixoLab</title>` e `apple-mobile-web-app-title` = `EixoLab`.
  2. `web/manifest.json`: `name`/`short_name` = `EixoLab`, `background_color` = `#F3F6FA`, `theme_color` = `#173B67`.
  3. `android/app/src/main/AndroidManifest.xml`: `android:label="EixoLab"`.

## Etapa 11: comemorações e fim da trilha

- `celebracao_dialog.dart`: diálogo (ícone com animação discreta) para fatos novos: módulo concluído, nível, conquistas e trilha concluída. Revisões de questões já acertadas não comemoram nada.
- `ProgressoState.trilhaConcluida` (todos os módulos em 100%): a Home troca "Escolha um módulo" por um aviso de trilha concluída, a barra de nível mostra "Pontuação final", o placar ganha um troféu, os módulos dizem "revisar não soma pontos" e a questão já acertada mostra "Revisão • sem pontos".
- Barras de progresso e o contador de pontos animam a mudança (`barra_progresso.dart`, `placar_pontos.dart`).
- Teste manual: concluir o último módulo → diálogo "Trilha concluída!" → trilha com o aviso e sem "faltam X pontos".

## Mapa do conhecimento (tela principal)

A trilha agora é um mapa sinuoso (`lib/widgets/mapa_conhecimento.dart`): "Início da jornada" no topo, os módulos em zigue-zague e a "Chegada" no fim. Cada parada mostra cadeado (bloqueado), halo turquesa (onde o aluno está), anel de progresso (em andamento) ou check verde (concluído); os trechos já liberados do caminho ficam turquesa. Em telas pequenas a lista rola até a parada atual. Substitui o antigo `modulo_card.dart`.

## Revisão de conteúdo

- O conteúdo vem do back-end (`GET /api/revisao` e `GET /api/revisao/{id}`; id 0 = visão geral), então pode ser corrigido sem publicar uma versão nova do app. Modelos em `lib/models/revisao.dart`.
- Entradas: botão de livro na barra e cartão "Relembre o conteúdo" na trilha (`RevisaoScreen`: visão geral + um tópico por módulo); ícone de livro na tela das questões (conteúdo do módulo); e, ao errar, o botão "Revisar o conteúdo", que abre o módulo já rolado até a seção que a questão indica (`secaoRevisao`), com "Voltar para a questão".
- A revisão ensina o conceito com exemplos de valores diferentes dos das questões, para não entregar a resposta.
- Precisa do back-end atualizado (migration `V3__revisao_conteudo.sql`).
