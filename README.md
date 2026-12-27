# EixoLab: plataforma gamificada para revisar função afim

Aplicação desenvolvida como Trabalho de Conclusão de Curso (Engenharia de Software, UNINTER). Ajuda calouros de graduação a revisar **função afim** (f(x) = ax + b) com uma trilha de 8 módulos, questões com feedback, pontos, níveis, conquistas e telas de revisão de conteúdo.

> EixoLab: *Aprenda. Pratique. Evolua.*

## Estrutura do repositório

```
funcaoafim/
├─ README.md                     ← este arquivo
├─ backend/                      API REST (Java 21 + Spring Boot 4)
│  └─ README.md                  endpoints, regras, banco e deploy
└─ frontend/
   └─ funcaoafim_app/            app Flutter (web e Android)
      └─ README.md               instalação, testes e identidade visual
```

## Tecnologias

| Camada | Tecnologia |
|---|---|
| Back-end | Java 21, Spring Boot 4.2, Spring Security (JWT), JPA/Hibernate, Flyway |
| Banco | H2 em arquivo (desenvolvimento) e PostgreSQL (produção) |
| Front-end | Flutter 3.41 (Dart 3), `provider`, `http`, `shared_preferences`, `material_ui` |
| Hospedagem | Railway (back-end, banco e front-end web no mesmo serviço) |

## Como rodar localmente

1. **Back-end**: em `backend/`, rode `./mvnw spring-boot:run`. A API sobe em `http://localhost:8080` com o banco H2 em `backend/data/`.
2. **Front-end**: em `frontend/funcaoafim_app/`, rode `flutter pub get` e `flutter run -d chrome`.
3. Crie uma conta na tela inicial e comece pelo módulo 1.

Detalhes, variações (emulador Android, celular na rede) e testes estão nos READMEs de cada pasta.

## Como publicar (Railway)

O front-end web é compilado e servido pelo próprio Spring Boot, então há um único serviço, mais o PostgreSQL.

1. Compile o front-end apontando para a mesma origem:
   ```
   cd frontend/funcaoafim_app
   flutter build web --dart-define=API_BASE_URL=same-origin
   ```
2. Apague o conteúdo de `backend/src/main/resources/static/` e copie para lá o **conteúdo** de `frontend/funcaoafim_app/build/web` (o `index.html` deve ficar direto em `static/`).
3. Envie o repositório ao GitHub (a pasta `data/` é ignorada pelo `.gitignore`).
4. No Railway: novo projeto a partir do repositório, com **Root Directory** `/backend`. Adicione o banco PostgreSQL e defina as variáveis `JWT_SECRET` e `PG*`.
5. Gere o domínio público em *Settings → Networking*.

Passo a passo completo e variáveis em [`backend/README.md`](backend/README.md).

## Regras de gamificação (resumo)

- Acerto de primeira: pontos da questão + 50%. Acerto após erro: pontos da questão. Erro ou repetição: 0.
- Nível = 1 + pontos / 100.
- O módulo seguinte é liberado com pelo menos 70% de acertos no anterior.
- 13 conquistas (primeiro acerto, sequências, módulos concluídos, marcos de pontos).
- Ao errar, o aluno pode abrir a revisão do conceito relacionado. A revisão usa valores diferentes dos das questões, para não entregar a resposta.

## Testes e avaliação

- Front-end: `flutter test` (validadores, modelos, login, trilha, revisão, gráfico e tema).
- Plano de testes funcionais (CT-01 a CT-30) e avaliação de usabilidade com SUS: documento "Plano de testes e avaliação de usabilidade".
