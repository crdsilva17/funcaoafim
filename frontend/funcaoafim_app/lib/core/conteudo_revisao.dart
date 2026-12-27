/// Conteúdo de revisão (texto didático) de cada módulo, sem depender do servidor.
/// Os ids dos módulos e das questões acompanham o conteúdo inicial do back-end (V2__conteudo_inicial.sql).
library;

enum TipoBloco { texto, formula, exemplo, dica, grafico }

class BlocoRevisao {
  const BlocoRevisao.texto(String this.texto)
      : tipo = TipoBloco.texto,
        titulo = null,
        a = null,
        b = null;

  const BlocoRevisao.formula(String this.texto)
      : tipo = TipoBloco.formula,
        titulo = null,
        a = null,
        b = null;

  /// [titulo] é o enunciado do exemplo; [texto] traz a resolução (uma linha por passo).
  const BlocoRevisao.exemplo(String this.titulo, String this.texto)
      : tipo = TipoBloco.exemplo,
        a = null,
        b = null;

  const BlocoRevisao.dica(String this.texto)
      : tipo = TipoBloco.dica,
        titulo = null,
        a = null,
        b = null;

  /// Gráfico ilustrativo de f(x) = [a]x + [b].
  const BlocoRevisao.grafico(double this.a, double this.b)
      : tipo = TipoBloco.grafico,
        titulo = null,
        texto = null;

  final TipoBloco tipo;
  final String? texto;
  final String? titulo;
  final double? a;
  final double? b;
}

class SecaoRevisao {
  const SecaoRevisao(this.id, this.titulo, this.blocos);

  final String id;
  final String titulo;
  final List<BlocoRevisao> blocos;
}

class ConteudoRevisao {
  const ConteudoRevisao({
    required this.moduloId,
    required this.titulo,
    required this.resumo,
    required this.secoes,
  });

  /// 0 = visão geral; 1 a 8 = módulos da trilha.
  final int moduloId;
  final String titulo;
  final String resumo;
  final List<SecaoRevisao> secoes;
}

const ConteudoRevisao visaoGeral = ConteudoRevisao(
  moduloId: 0,
  titulo: 'Visão geral da função afim',
  resumo: 'O essencial em uma tela: o que é, como é o gráfico e para que serve.',
  secoes: [
    SecaoRevisao('o-que-e', 'O que é uma função afim', [
      BlocoRevisao.texto(
          'Função afim é toda função que pode ser escrita como f(x) = ax + b, com a e b números reais. '
          'Ela descreve situações em que uma grandeza varia de forma constante em relação a outra.'),
      BlocoRevisao.formula('f(x) = ax + b'),
      BlocoRevisao.texto(
          'Exemplos do dia a dia: o valor da corrida de táxi (bandeirada + preço por km), '
          'o plano de celular (valor fixo + preço por GB) e o nível de água de uma caixa que esvazia.'),
    ]),
    SecaoRevisao('a-e-b', 'Os coeficientes a e b', [
      BlocoRevisao.texto(
          'b é o valor inicial: o valor de f(0), onde a reta cruza o eixo y. '
          'a é a taxa de variação: quanto f(x) muda quando x aumenta 1 unidade.'),
      BlocoRevisao.exemplo('f(x) = 3x + 1', 'b = 1: a reta cruza o eixo y em (0, 1).\na = 3: a cada 1 em x, f(x) aumenta 3.'),
    ]),
    SecaoRevisao('grafico', 'O gráfico é uma reta', [
      BlocoRevisao.texto('O gráfico de uma função afim é sempre uma reta. Dois pontos bastam para desenhá-la.'),
      BlocoRevisao.grafico(2, 1),
    ]),
    SecaoRevisao('zero-e-sinal', 'Zero e crescimento', [
      BlocoRevisao.texto(
          'O zero da função é o x em que f(x) = 0 (onde a reta cruza o eixo x): x = −b ÷ a. '
          'Se a > 0 a função é crescente; se a < 0, decrescente; se a = 0, constante.'),
    ]),
    SecaoRevisao('como-estudar', 'Como usar a trilha', [
      BlocoRevisao.dica(
          'Cada módulo tem sua própria revisão. Se errar uma questão, toque em "Revisar o conteúdo" '
          'para abrir a explicação do ponto certo e depois tente de novo.'),
    ]),
  ],
);

const List<ConteudoRevisao> conteudosDosModulos = [
  ConteudoRevisao(
    moduloId: 1,
    titulo: 'Conhecimentos prévios',
    resumo: 'Plano cartesiano e equação do 1º grau.',
    secoes: [
      SecaoRevisao('plano', 'O plano cartesiano', [
        BlocoRevisao.texto(
            'O plano cartesiano tem dois eixos perpendiculares: o eixo x (horizontal) e o eixo y (vertical). '
            'Eles se cruzam na origem, o ponto (0, 0). Cada ponto é um par ordenado (x, y).'),
        BlocoRevisao.texto(
            'Os eixos dividem o plano em 4 quadrantes:\n'
            '• 1º quadrante: x > 0 e y > 0\n'
            '• 2º quadrante: x < 0 e y > 0\n'
            '• 3º quadrante: x < 0 e y < 0\n'
            '• 4º quadrante: x > 0 e y < 0'),
        BlocoRevisao.texto(
            'Pontos com y = 0 estão sobre o eixo x; pontos com x = 0 estão sobre o eixo y.'),
        BlocoRevisao.exemplo('Em que quadrante está (−3, 2)?',
            'x = −3 (negativo) e y = 2 (positivo).\nLogo, está no 2º quadrante.'),
      ]),
      SecaoRevisao('equacao', 'Equação do 1º grau', [
        BlocoRevisao.texto(
            'Resolver 2x + 6 = 14 é descobrir o valor de x que torna a igualdade verdadeira. '
            'Para isolar x, usamos a operação inversa nos dois lados: o que está somando passa subtraindo, '
            'o que está multiplicando passa dividindo.'),
        BlocoRevisao.exemplo('Resolva 2x + 6 = 14',
            '2x = 14 − 6\n2x = 8\nx = 8 ÷ 2 = 4'),
        BlocoRevisao.dica('Confira sempre: substitua x = 4 na equação original, 2·4 + 6 = 14.'),
      ]),
    ],
  ),
  ConteudoRevisao(
    moduloId: 2,
    titulo: 'Conceito de função',
    resumo: 'Relação de dependência entre grandezas e cálculo de valores.',
    secoes: [
      SecaoRevisao('definicao', 'O que é uma função', [
        BlocoRevisao.texto(
            'Uma função de x em y associa cada valor de x a exatamente um valor de y. '
            'Escrevemos y = f(x): o valor de y depende do valor de x.'),
        BlocoRevisao.exemplo('(1, 2), (2, 4), (3, 6) é função?',
            'Cada x aparece uma só vez, com um único y. Sim, é função.'),
        BlocoRevisao.exemplo('(1, 2), (1, 3), (2, 4) é função?',
            'O x = 1 está associado a y = 2 e a y = 3. Não é função.'),
        BlocoRevisao.dica('Teste rápido: se um mesmo x aparece com dois y diferentes, a relação não é função. '
            'Já o mesmo y pode aparecer para vários x.'),
      ]),
      SecaoRevisao('valor-numerico', 'Valor numérico de uma função', [
        BlocoRevisao.texto(
            'Para calcular f(k), substitua x por k na lei da função e faça as contas.'),
        BlocoRevisao.exemplo('Dada f(x) = 2x + 1, calcule f(3)', 'f(3) = 2·3 + 1\nf(3) = 6 + 1 = 7'),
        BlocoRevisao.exemplo('Dada f(x) = 5 − x, calcule f(8)', 'f(8) = 5 − 8 = −3'),
      ]),
    ],
  ),
  ConteudoRevisao(
    moduloId: 3,
    titulo: 'Expressão da função afim',
    resumo: 'Reconhecer e escrever funções da forma f(x) = ax + b.',
    secoes: [
      SecaoRevisao('forma', 'A forma f(x) = ax + b', [
        BlocoRevisao.formula('f(x) = ax + b'),
        BlocoRevisao.texto(
            'a e b são números reais e x aparece elevado a 1. O número a multiplica x; '
            'o número b é o termo independente (sem x).'),
        BlocoRevisao.exemplo('Em f(x) = 4x − 7, quem são a e b?', 'a = 4 (multiplica x)\nb = −7 (termo sem x)'),
        BlocoRevisao.texto(
            'Não são afins: f(x) = x² + 1 (x ao quadrado), f(x) = 2 ÷ x (x no denominador) '
            'e f(x) = √x (x na raiz).'),
        BlocoRevisao.dica('Em geral exigimos a ≠ 0. Quando a = 0, a função é constante (veja o módulo 7).'),
      ]),
      SecaoRevisao('lei', 'Escrevendo a lei da função', [
        BlocoRevisao.texto(
            'Como f(0) = a·0 + b = b, o valor de f(0) é sempre o coeficiente b. '
            'Com a e b conhecidos, basta montar f(x) = ax + b.'),
        BlocoRevisao.exemplo('a = 2 e f(0) = 5. Qual é a lei?', 'b = f(0) = 5\nf(x) = 2x + 5'),
        BlocoRevisao.exemplo('a = 3 e b = −2. Calcule f(4)', 'f(x) = 3x − 2\nf(4) = 3·4 − 2 = 10'),
      ]),
    ],
  ),
  ConteudoRevisao(
    moduloId: 4,
    titulo: 'Coeficientes a e b',
    resumo: 'O que a inclinação e o valor inicial significam.',
    secoes: [
      SecaoRevisao('coef-b', 'Coeficiente b: o valor inicial', [
        BlocoRevisao.texto(
            'b é o valor de f(0). No gráfico, é o ponto onde a reta cruza o eixo y: (0, b).'),
        BlocoRevisao.exemplo('f(x) = −2x + 6. Quanto vale f(0)?', 'f(0) = −2·0 + 6 = 6'),
      ]),
      SecaoRevisao('coef-a', 'Coeficiente a: a taxa de variação', [
        BlocoRevisao.texto(
            'a diz quanto f(x) muda quando x aumenta 1 unidade. Com dois pontos (x₁, y₁) e (x₂, y₂) da reta:'),
        BlocoRevisao.formula('a = (y₂ − y₁) ÷ (x₂ − x₁)'),
        BlocoRevisao.exemplo('Em f(x) = 3x + 1, quanto aumenta f(x) quando x aumenta 1?',
            'a = 3: aumenta 3 unidades.'),
        BlocoRevisao.exemplo('A reta passa por (0, 2) e (1, 5). Qual é o a?',
            'a = (5 − 2) ÷ (1 − 0) = 3'),
      ]),
      SecaoRevisao('dois-pontos', 'Achando a lei com dois pontos', [
        BlocoRevisao.texto('1º) calcule a pela fórmula da taxa de variação.\n'
            '2º) use um dos pontos para achar b (se um dos pontos tem x = 0, o y dele já é o b).'),
        BlocoRevisao.exemplo('A reta passa por (0, 1) e (2, 5)',
            'b = 1 (ponto com x = 0)\na = (5 − 1) ÷ (2 − 0) = 2\nf(x) = 2x + 1'),
      ]),
    ],
  ),
  ConteudoRevisao(
    moduloId: 5,
    titulo: 'Gráficos da função afim',
    resumo: 'Construir e interpretar retas no plano cartesiano.',
    secoes: [
      SecaoRevisao('reta', 'O gráfico é uma reta', [
        BlocoRevisao.texto(
            'O gráfico de f(x) = ax + b é sempre uma reta (não vertical). '
            'Como uma reta fica definida por dois pontos, basta calcular f para dois valores de x.'),
        BlocoRevisao.grafico(2, 1),
        BlocoRevisao.texto('Acima: f(x) = 2x + 1. A reta cruza o eixo y em (0, 1).'),
      ]),
      SecaoRevisao('construir', 'Construindo o gráfico', [
        BlocoRevisao.texto(
            'Monte uma tabela com dois ou três valores de x, calcule f(x) e marque os pontos no plano. '
            'Depois, trace a reta passando por eles.'),
        BlocoRevisao.exemplo('f(x) = 2x + 3',
            'x = 0 → f(0) = 3, ponto (0, 3)\nx = 1 → f(1) = 5, ponto (1, 5)\nO gráfico cruza o eixo y em y = 3.'),
      ]),
      SecaoRevisao('ler-reta', 'Lendo a lei a partir da reta', [
        BlocoRevisao.texto('Pegue dois pontos da reta: com eles calcule a e depois b.'),
        BlocoRevisao.exemplo('A reta passa por (1, 3) e (3, 7). Quanto vale f(0)?',
            'a = (7 − 3) ÷ (3 − 1) = 2\nf(1) = 3 → 2·1 + b = 3 → b = 1\nf(0) = 1'),
        BlocoRevisao.exemplo('A reta passa por (0, 4) e (2, 0)',
            'b = 4\na = (0 − 4) ÷ (2 − 0) = −2\nf(x) = −2x + 4 (reta decrescente)'),
        BlocoRevisao.grafico(-2, 4),
      ]),
    ],
  ),
  ConteudoRevisao(
    moduloId: 6,
    titulo: 'Zero da função',
    resumo: 'Onde a reta cruza o eixo x.',
    secoes: [
      SecaoRevisao('zero-definicao', 'O que é o zero da função', [
        BlocoRevisao.texto(
            'O zero (ou raiz) de uma função é o valor de x que torna f(x) = 0. '
            'No gráfico, é o ponto onde a reta cruza o eixo x: (x, 0).'),
      ]),
      SecaoRevisao('zero-calculo', 'Como calcular', [
        BlocoRevisao.texto('Resolva a equação ax + b = 0:'),
        BlocoRevisao.formula('x = −b ÷ a'),
        BlocoRevisao.exemplo('Zero de f(x) = 2x − 8', '2x − 8 = 0\n2x = 8\nx = 4'),
        BlocoRevisao.exemplo('Zero de f(x) = −3x + 9', '−3x + 9 = 0\n−3x = −9\nx = (−9) ÷ (−3) = 3'),
        BlocoRevisao.exemplo('Onde a reta de f(x) = x + 5 cruza o eixo x?', 'x + 5 = 0\nx = −5'),
        BlocoRevisao.dica('Cuidado com os sinais ao dividir: negativo ÷ negativo dá positivo.'),
      ]),
    ],
  ),
  ConteudoRevisao(
    moduloId: 7,
    titulo: 'Crescimento e decrescimento',
    resumo: 'O sinal de a e o comportamento da função.',
    secoes: [
      SecaoRevisao('sinal-a', 'O sinal de a', [
        BlocoRevisao.texto(
            '• a > 0: função crescente (quanto maior x, maior f(x)).\n'
            '• a < 0: função decrescente (quanto maior x, menor f(x)).\n'
            '• a = 0: função constante, f(x) = b (reta horizontal).'),
        BlocoRevisao.exemplo('f(x) = 4x − 1', 'a = 4 > 0: crescente.'),
        BlocoRevisao.grafico(2, 1),
        BlocoRevisao.exemplo('f(x) = −x + 7', 'a = −1 < 0: decrescente.'),
        BlocoRevisao.grafico(-1, 7),
      ]),
      SecaoRevisao('parametro', 'Condições sobre um parâmetro', [
        BlocoRevisao.texto(
            'Quando o coeficiente a depende de uma letra (como k), aplique a condição do sinal a essa expressão.'),
        BlocoRevisao.exemplo('f(x) = (k − 2)x + 1 é crescente quando…',
            'Crescente exige a > 0.\nk − 2 > 0\nk > 2'),
      ]),
    ],
  ),
  ConteudoRevisao(
    moduloId: 8,
    titulo: 'Resolução de problemas',
    resumo: 'Modelar situações do cotidiano com função afim.',
    secoes: [
      SecaoRevisao('modelar', 'Transformando o problema em função', [
        BlocoRevisao.texto(
            '1) Identifique o valor fixo (vira o b).\n'
            '2) Identifique quanto muda por unidade (vira o a).\n'
            '3) Monte f(x) = ax + b e use a lei para responder.'),
        BlocoRevisao.exemplo(
            'Táxi: bandeirada de R\$ 5,00 mais R\$ 2,00 por km. Custo de 10 km?',
            'f(x) = 2x + 5\nf(10) = 2·10 + 5 = 25 reais'),
        BlocoRevisao.exemplo('Plano de celular: R\$ 30 fixos mais R\$ 0,50 por GB',
            'C(g) = 0,5g + 30'),
        BlocoRevisao.dica(
            'Se o problema dá dois valores (sem itens custa 10; com 4 itens custa 30), '
            'b é o valor sem itens (10) e a = (30 − 10) ÷ 4 = 5.'),
      ]),
      SecaoRevisao('inverso', 'Quando o resultado é dado', [
        BlocoRevisao.texto('Às vezes o problema informa o valor final e pergunta o x. '
            'Substitua o valor em f(x) e resolva a equação.'),
        BlocoRevisao.exemplo('Caixa-d\'água com 200 litros que perde 5 litros por hora. Quando terá 150?',
            'V(t) = 200 − 5t\n200 − 5t = 150\n5t = 50\nt = 10 horas'),
      ]),
    ],
  ),
];

ConteudoRevisao? conteudoDoModulo(int moduloId) {
  for (final c in conteudosDosModulos) {
    if (c.moduloId == moduloId) return c;
  }
  return null;
}

/// Qual seção revisar quando o aluno erra cada questão (id da questão → id da seção).
const Map<int, String> secaoDaQuestao = {
  101: 'plano', 102: 'equacao', 103: 'equacao', 104: 'plano',
  201: 'definicao', 202: 'valor-numerico', 203: 'valor-numerico', 204: 'definicao',
  301: 'forma', 302: 'forma', 303: 'lei', 304: 'lei',
  401: 'coef-b', 402: 'coef-a', 403: 'coef-a', 404: 'dois-pontos',
  501: 'reta', 502: 'construir', 503: 'ler-reta', 504: 'ler-reta',
  601: 'zero-calculo', 602: 'zero-calculo', 603: 'zero-definicao', 604: 'zero-calculo',
  701: 'sinal-a', 702: 'sinal-a', 703: 'parametro', 704: 'sinal-a',
  801: 'modelar', 802: 'modelar', 803: 'inverso', 804: 'modelar',
};
