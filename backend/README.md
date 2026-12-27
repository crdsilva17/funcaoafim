# Back-end: plataforma gamificada de função afim

Spring Boot 4 + Java 21 + H2 (arquivo) + Flyway + JWT.

## Como usar

1. Copie a pasta `src/` deste zip para dentro do seu projeto (mesclando com a `src/` existente). O `pom.xml` e a classe `FuncaoafimApplication` continuam os seus.
2. Rode `./mvnw spring-boot:run` (ou pela IDE). A API sobe em `http://localhost:8080`.
3. No primeiro start o Flyway cria as tabelas e carrega 8 módulos, 32 questões, feedbacks de erros comuns, 13 conquistas e o conteúdo de revisão (23 seções). Quem já tinha o banco em `data/`: a migration `V3__revisao_conteudo.sql` é aplicada automaticamente no próximo start.
4. Os dados ficam em `./data/funcaoafim.mv.db`. Para recomeçar do zero, pare a aplicação e apague a pasta `data/`.
5. Console do banco: `http://localhost:8080/h2-console` (JDBC URL: `jdbc:h2:file:./data/funcaoafim;MODE=PostgreSQL`, usuário `sa`, senha vazia).

## Endpoints

Todos exigem `Authorization: Bearer <token>`, exceto `/api/auth/*`. Erros vêm como `{"erro": "mensagem"}`.

| Método | Rota | Descrição |
|---|---|---|
| POST | `/api/auth/register` | `{nome, email, senha}` → `{token, nome, email}` |
| POST | `/api/auth/login` | `{email, senha}` → `{token, nome, email}` |
| GET | `/api/modulos` | Módulos com progresso (%) e flag `desbloqueado` |
| GET | `/api/modulos/{id}/questoes` | Questões do módulo (sem gabarito); 403 se bloqueado |
| POST | `/api/questoes/{id}/responder` | `{resposta}` → correção, feedback, pontos, nível, conquistas novas |
| GET | `/api/revisao` | Índice da revisão: visão geral + resumo de cada módulo |
| GET | `/api/revisao/{id}` | Conteúdo de revisão do módulo (seções e blocos); `0` = visão geral. Sempre disponível, mesmo com o módulo bloqueado |
| GET | `/api/me` | Nome, pontos, nível, pontos para o próximo nível, acertos/total |
| GET | `/api/me/conquistas` | Todas as conquistas, com `conquistada` true/false |

### Formato da `resposta`

- `MULTIPLA_ESCOLHA`: índice da alternativa, começando em 0 (ex.: `"1"`).
- `NUMERICA`: número; aceita vírgula e fração (ex.: `"-2,5"`, `"1/2"`).
- `RETA`: coeficientes `"a;b"` (ex.: `"2;1"` para f(x) = 2x + 1). É o formato do desafio dos sliders no Flutter.

## Regras de gamificação

- Acerto de primeira: pontos da questão + 50%. Acerto após erro: pontos da questão. Erro ou repetição de questão já acertada: 0.
- Nível = 1 + pontos / 100.
- Um módulo é liberado quando o anterior tem pelo menos 70% das questões acertadas.
- Conquistas: primeiro acerto, sequências de 5 e 10 acertos, módulo completo (um por módulo), 100 e 500 pontos.
- Feedback: cada erro comum cadastrado em `feedback_erro` devolve uma mensagem específica; os demais recebem uma mensagem genérica. A explicação completa só vem após o acerto.

## Teste rápido (curl)

```bash
curl -s -X POST localhost:8080/api/auth/register -H 'Content-Type: application/json' \
  -d '{"nome":"Teste","email":"teste@exemplo.com","senha":"123456"}'
# copie o token e use nas chamadas seguintes:
TOKEN=...
curl -s localhost:8080/api/modulos -H "Authorization: Bearer $TOKEN"
curl -s localhost:8080/api/modulos/1/questoes -H "Authorization: Bearer $TOKEN"
curl -s -X POST localhost:8080/api/questoes/102/responder -H "Authorization: Bearer $TOKEN" \
  -H 'Content-Type: application/json' -d '{"resposta":"4"}'
```

## Se algo não subir

- **JWT + Jackson 3**: o Spring Boot 4 usa Jackson 3 e o `jjwt-jackson` traz o Jackson 2 como dependência transitiva. Os dois convivem, mas se aparecer conflito de versão no `mvn dependency:tree`, troque `jjwt-jackson` por `jjwt-gson`.
- **Erro de tipo de coluna no Hibernate**: o projeto usa `ddl-auto=none`. Se quiser que o Hibernate valide o esquema, use `validate` e ajuste o tipo apontado.
- **H2 Console bloqueado**: confira se `spring.h2.console.enabled=true` e se a rota `/h2-console/**` está liberada em `SecurityConfig`.

## Conteúdo de revisão

- Tabelas `secao_revisao` e `bloco_revisao` (migration `V3`); tipos de bloco: `TEXTO`, `FORMULA`, `EXEMPLO`, `DICA`, `GRAFICO`.
- Cada questão aponta para a seção relacionada em `questao.secao_revisao` (código da seção no mesmo módulo); o campo `secaoRevisao` vem em `GET /api/modulos/{id}/questoes`.
- Regra editorial: a revisão ensina o conceito e usa exemplos com valores **diferentes** dos das questões, para não entregar a resposta.
- Para editar um texto, crie uma nova migration (`V4__...sql`) com `UPDATE`; não altere migrations já aplicadas (o Flyway acusa erro de checksum).

## Erros que aparecem como "401"

`/error` está liberado no `SecurityConfig`: sem isso o Spring reescrevia qualquer 404 ou 500 como 401 e o app mostrava "Sessão expirada". Falhas inesperadas agora respondem 500 em JSON e o motivo real aparece no log do servidor. Se o app mostrar "Recurso não encontrado" em `/api/revisao`, o back-end em execução ainda é a versão antiga: pare, copie a `src/` nova e suba de novo.

## Deploy no Railway (PostgreSQL + front-end junto)

Veja a seção "Publicação" abaixo; arquivos: `Dockerfile`, `application-prod.properties`, `.dockerignore`.
No `pom.xml`, adicione:

```xml
<dependency>
    <groupId>org.postgresql</groupId>
    <artifactId>postgresql</artifactId>
    <scope>runtime</scope>
</dependency>
<dependency>
    <groupId>org.flywaydb</groupId>
    <artifactId>flyway-database-postgresql</artifactId>
</dependency>
```
O front-end (`flutter build web`) vai em `src/main/resources/static/`.
