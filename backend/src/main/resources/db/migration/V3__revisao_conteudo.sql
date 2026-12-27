-- Revisão de conteúdo: seções e blocos de texto por módulo (módulo NULL = visão geral)

CREATE TABLE secao_revisao (
    id        BIGINT PRIMARY KEY,
    modulo_id BIGINT REFERENCES modulo (id),
    codigo    VARCHAR(40)  NOT NULL,
    ordem     INT          NOT NULL,
    titulo    VARCHAR(120) NOT NULL
);

CREATE TABLE bloco_revisao (
    id        BIGINT PRIMARY KEY,
    secao_id  BIGINT NOT NULL REFERENCES secao_revisao (id),
    ordem     INT    NOT NULL,
    tipo      VARCHAR(20) NOT NULL,
    titulo    VARCHAR(300),
    texto     VARCHAR(2000),
    coef_a    DOUBLE PRECISION,
    coef_b    DOUBLE PRECISION
);

CREATE INDEX idx_secao_revisao_modulo ON secao_revisao (modulo_id);
CREATE INDEX idx_bloco_revisao_secao ON bloco_revisao (secao_id);

-- Seção da revisão relacionada a cada questão (código da seção, no módulo da questão)
ALTER TABLE questao ADD COLUMN secao_revisao VARCHAR(40);

INSERT INTO secao_revisao (id, modulo_id, codigo, ordem, titulo) VALUES
(1, NULL, 'o-que-e', 1, 'O que é uma função afim'),
(2, NULL, 'a-e-b', 2, 'Os coeficientes a e b'),
(3, NULL, 'grafico', 3, 'O gráfico é uma reta'),
(4, NULL, 'zero-e-sinal', 4, 'Zero e crescimento'),
(5, NULL, 'como-estudar', 5, 'Como usar a trilha'),
(11, 1, 'plano', 1, 'O plano cartesiano'),
(12, 1, 'equacao', 2, 'Equação do 1º grau'),
(21, 2, 'definicao', 1, 'O que é uma função'),
(22, 2, 'valor-numerico', 2, 'Valor numérico de uma função'),
(31, 3, 'forma', 1, 'A forma f(x) = ax + b'),
(32, 3, 'lei', 2, 'Escrevendo a lei da função'),
(41, 4, 'coef-b', 1, 'Coeficiente b: o valor inicial'),
(42, 4, 'coef-a', 2, 'Coeficiente a: a taxa de variação'),
(43, 4, 'dois-pontos', 3, 'Achando a lei com dois pontos'),
(51, 5, 'reta', 1, 'O gráfico é uma reta'),
(52, 5, 'construir', 2, 'Construindo o gráfico'),
(53, 5, 'ler-reta', 3, 'Lendo a lei a partir da reta'),
(61, 6, 'zero-definicao', 1, 'O que é o zero da função'),
(62, 6, 'zero-calculo', 2, 'Como calcular o zero'),
(71, 7, 'sinal-a', 1, 'O sinal de a'),
(72, 7, 'parametro', 2, 'Condições sobre um parâmetro'),
(81, 8, 'modelar', 1, 'Transformando o problema em função'),
(82, 8, 'inverso', 2, 'Quando o resultado é dado');

INSERT INTO bloco_revisao (id, secao_id, ordem, tipo, titulo, texto, coef_a, coef_b) VALUES
(101, 1, 1, 'TEXTO', NULL, 'Função afim é toda função que pode ser escrita como f(x) = ax + b, com a e b números reais. Ela descreve situações em que uma grandeza varia de forma constante em relação a outra: a cada unidade a mais em x, o resultado muda sempre na mesma quantidade.', NULL, NULL),
(102, 1, 2, 'FORMULA', NULL, 'f(x) = ax + b', NULL, NULL),
(103, 1, 3, 'TEXTO', NULL, 'No dia a dia: o aluguel de equipamento (taxa fixa mais um valor por hora de uso), uma mensalidade com valor por serviço extra, a distância percorrida por um carro em velocidade constante.', NULL, NULL),
(201, 2, 1, 'TEXTO', NULL, 'b é o valor inicial: o valor de f(0), onde a reta cruza o eixo y. a é a taxa de variação: quanto f(x) muda quando x aumenta 1 unidade.', NULL, NULL),
(202, 2, 2, 'EXEMPLO', 'g(x) = 5x + 7', 'b = 7: a reta cruza o eixo y no ponto (0, 7).
a = 5: a cada 1 unidade a mais em x, g(x) aumenta 5.', NULL, NULL),
(301, 3, 1, 'TEXTO', NULL, 'O gráfico de uma função afim é sempre uma reta. Dois pontos bastam para desenhá-la. Abaixo, o gráfico de f(x) = x − 2: cruza o eixo y em −2 e sobe 1 unidade a cada 1 unidade para a direita.', NULL, NULL),
(302, 3, 2, 'GRAFICO', NULL, NULL, 1.0, -2.0),
(401, 4, 1, 'TEXTO', NULL, 'O zero da função é o valor de x em que f(x) = 0, ou seja, onde a reta cruza o eixo x: x = −b ÷ a. Se a > 0 a função é crescente; se a < 0, decrescente; se a = 0, constante.', NULL, NULL),
(501, 5, 1, 'DICA', NULL, 'Cada módulo tem sua própria revisão. Se errar uma questão, toque em "Revisar o conteúdo" para abrir a explicação do ponto certo e depois tente de novo.', NULL, NULL),
(1101, 11, 1, 'TEXTO', NULL, 'O plano cartesiano tem dois eixos perpendiculares: o eixo x (horizontal) e o eixo y (vertical). Eles se cruzam na origem, o ponto (0, 0). Cada ponto é um par ordenado (x, y): primeiro a posição no eixo x, depois no eixo y.', NULL, NULL),
(1102, 11, 2, 'TEXTO', NULL, 'Os eixos dividem o plano em 4 quadrantes:
• 1º quadrante: x > 0 e y > 0
• 2º quadrante: x < 0 e y > 0
• 3º quadrante: x < 0 e y < 0
• 4º quadrante: x > 0 e y < 0', NULL, NULL),
(1103, 11, 3, 'TEXTO', NULL, 'Um ponto sobre um eixo não pertence a nenhum quadrante. Pontos com uma coordenada igual a zero estão sobre um dos eixos: descubra qual olhando para a coordenada que NÃO é zero.', NULL, NULL),
(1104, 11, 4, 'EXEMPLO', 'Em que quadrante está o ponto (5, −4)?', 'x = 5 (positivo) e y = −4 (negativo).
Logo, o ponto está no 4º quadrante.', NULL, NULL),
(1105, 11, 5, 'EXEMPLO', 'Onde está o ponto (0, 6)?', 'Como x = 0, o ponto não se afasta do eixo y: está sobre o eixo y, 6 unidades acima da origem.', NULL, NULL),
(1201, 12, 1, 'TEXTO', NULL, 'Resolver uma equação do 1º grau é descobrir o valor de x que torna a igualdade verdadeira. Para isolar x, aplique a operação inversa nos dois lados: o que está somando passa subtraindo, e o que está multiplicando passa dividindo.', NULL, NULL),
(1202, 12, 2, 'EXEMPLO', 'Resolva 6x − 5 = 13', '6x = 13 + 5
6x = 18
x = 18 ÷ 6 = 3', NULL, NULL),
(1203, 12, 3, 'EXEMPLO', 'Resolva 7 + 2x = 1', '2x = 1 − 7
2x = −6
x = −6 ÷ 2 = −3', NULL, NULL),
(1204, 12, 4, 'DICA', NULL, 'Confira sempre: substitua o valor encontrado na equação original e veja se a igualdade se confirma.', NULL, NULL),
(2101, 21, 1, 'TEXTO', NULL, 'Uma função de x em y associa cada valor de x a exatamente um valor de y. Escrevemos y = f(x): o valor de y depende do valor de x. O conjunto dos valores de x é o domínio.', NULL, NULL),
(2102, 21, 2, 'EXEMPLO', 'A relação (0, 5), (1, 7), (2, 9) é função?', 'Cada x aparece uma só vez, com um único y. É função.', NULL, NULL),
(2103, 21, 3, 'EXEMPLO', 'A relação (4, 1), (4, 6), (5, 2) é função?', 'O x = 4 está associado a dois valores de y (1 e 6). Não é função.', NULL, NULL),
(2104, 21, 4, 'DICA', NULL, 'Teste prático: um mesmo x não pode ter dois y diferentes. Já o mesmo y pode aparecer para vários valores de x.', NULL, NULL),
(2201, 22, 1, 'TEXTO', NULL, 'Para calcular f(k), substitua x por k na lei da função e efetue as operações, respeitando a ordem: primeiro multiplicações, depois somas e subtrações.', NULL, NULL),
(2202, 22, 2, 'EXEMPLO', 'Dada g(x) = 4x − 3, calcule g(5)', 'g(5) = 4·5 − 3
g(5) = 20 − 3 = 17', NULL, NULL),
(2203, 22, 3, 'EXEMPLO', 'Dada h(x) = 10 − 2x, calcule h(−3)', 'h(−3) = 10 − 2·(−3)
h(−3) = 10 + 6 = 16', NULL, NULL),
(2204, 22, 4, 'DICA', NULL, 'Ao substituir um número negativo, use parênteses para não errar o sinal.', NULL, NULL),
(3101, 31, 1, 'FORMULA', NULL, 'f(x) = ax + b', NULL, NULL),
(3102, 31, 2, 'TEXTO', NULL, 'a e b são números reais e x aparece elevado a 1. O número a multiplica x; o número b é o termo independente (o que não tem x).', NULL, NULL),
(3103, 31, 3, 'EXEMPLO', 'Em f(x) = −6x + 2, quem são a e b?', 'a = −6 (multiplica x)
b = 2 (termo sem x)', NULL, NULL),
(3104, 31, 4, 'EXEMPLO', 'Em f(x) = x − 9, quem são a e b?', 'Como x = 1·x, temos a = 1.
b = −9.', NULL, NULL),
(3105, 31, 5, 'TEXTO', NULL, 'Não são funções afins aquelas em que x tem expoente diferente de 1 (como x³), aparece no denominador (como 8 ÷ x) ou dentro de uma raiz.', NULL, NULL),
(3106, 31, 6, 'DICA', NULL, 'Em geral exigimos a ≠ 0. Quando a = 0, a função é constante (veja o módulo 7).', NULL, NULL),
(3201, 32, 1, 'TEXTO', NULL, 'Como f(0) = a·0 + b = b, o valor de f(0) é sempre o coeficiente b. Conhecendo a e b, basta montar f(x) = ax + b. Depois, qualquer valor da função se calcula por substituição.', NULL, NULL),
(3202, 32, 2, 'EXEMPLO', 'Uma função afim tem a = 6 e f(0) = −1. Qual é a lei?', 'b = f(0) = −1
f(x) = 6x − 1', NULL, NULL),
(3203, 32, 3, 'EXEMPLO', 'Dada f(x) = −3x + 8, calcule f(2)', 'f(2) = −3·2 + 8
f(2) = −6 + 8 = 2', NULL, NULL),
(4101, 41, 1, 'TEXTO', NULL, 'b é o valor de f(0). No gráfico, é o ponto onde a reta cruza o eixo y: (0, b). É o "ponto de partida" da situação que a função descreve.', NULL, NULL),
(4102, 41, 2, 'EXEMPLO', 'Para g(x) = 5x − 8, quanto vale g(0)?', 'g(0) = 5·0 − 8 = −8
A reta cruza o eixo y em (0, −8).', NULL, NULL),
(4201, 42, 1, 'TEXTO', NULL, 'a diz quanto f(x) muda quando x aumenta 1 unidade. Dados dois pontos (x₁, y₁) e (x₂, y₂) da reta:', NULL, NULL),
(4202, 42, 2, 'FORMULA', NULL, 'a = (y₂ − y₁) ÷ (x₂ − x₁)', NULL, NULL),
(4203, 42, 3, 'EXEMPLO', 'Em g(x) = −4x + 1, o que acontece com g(x) quando x aumenta 1?', 'a = −4: g(x) diminui 4 unidades.', NULL, NULL),
(4204, 42, 4, 'EXEMPLO', 'Uma reta passa por (1, 1) e (3, 9). Qual é o a?', 'a = (9 − 1) ÷ (3 − 1)
a = 8 ÷ 2 = 4', NULL, NULL),
(4205, 42, 5, 'DICA', NULL, 'Subtraia as coordenadas sempre na mesma ordem: y do 2º ponto menos y do 1º, e x do 2º ponto menos x do 1º.', NULL, NULL),
(4301, 43, 1, 'TEXTO', NULL, '1º) Calcule a pela fórmula da taxa de variação.
2º) Substitua um dos pontos em f(x) = ax + b para achar b. Se um dos pontos tem x = 0, o y dele já é o b.', NULL, NULL),
(4302, 43, 2, 'EXEMPLO', 'Uma reta passa por (−1, 6) e (2, −3). Qual é a lei?', 'a = (−3 − 6) ÷ (2 − (−1)) = −9 ÷ 3 = −3
Usando (2, −3): −3 = −3·2 + b, então b = 3
f(x) = −3x + 3', NULL, NULL),
(4303, 43, 3, 'DICA', NULL, 'No desafio de ajustar a reta com os controles, b desloca a reta para cima ou para baixo e a muda a inclinação. Veja onde ela deve passar e ajuste um coeficiente de cada vez.', NULL, NULL),
(5101, 51, 1, 'TEXTO', NULL, 'O gráfico de f(x) = ax + b é sempre uma reta (não vertical). Como uma reta fica definida por dois pontos, basta calcular f para dois valores de x e ligar os pontos.', NULL, NULL),
(5102, 51, 2, 'GRAFICO', NULL, NULL, 1.0, -2.0),
(5103, 51, 3, 'TEXTO', NULL, 'Acima: f(x) = x − 2. A reta cruza o eixo y em (0, −2) e sobe 1 unidade a cada 1 unidade para a direita.', NULL, NULL),
(5201, 52, 1, 'TEXTO', NULL, 'Monte uma tabela com dois ou três valores de x, calcule f(x) e marque os pontos no plano. Depois, trace a reta passando por eles. O ponto de x = 0 mostra onde a reta cruza o eixo y.', NULL, NULL),
(5202, 52, 2, 'EXEMPLO', 'Gráfico de g(x) = −x + 6', 'x = 0 → g(0) = 6, ponto (0, 6)
x = 2 → g(2) = 4, ponto (2, 4)
A reta passa por esses pontos e cruza o eixo y em y = 6.', NULL, NULL),
(5301, 53, 1, 'TEXTO', NULL, 'Escolha dois pontos da reta. Com eles calcule a e depois descubra b substituindo um dos pontos. Se a reta desce da esquerda para a direita, o a sai negativo.', NULL, NULL),
(5302, 53, 2, 'EXEMPLO', 'A reta passa por (2, 9) e (5, 18)', 'a = (18 − 9) ÷ (5 − 2) = 3
9 = 3·2 + b, então b = 3
f(x) = 3x + 3', NULL, NULL),
(5303, 53, 3, 'EXEMPLO', 'A reta passa por (2, 2) e (4, −4)', 'a = (−4 − 2) ÷ (4 − 2) = −3
2 = −3·2 + b, então b = 8
f(x) = −3x + 8 (reta decrescente)', NULL, NULL),
(5304, 53, 4, 'GRAFICO', NULL, NULL, -3.0, 8.0),
(6101, 61, 1, 'TEXTO', NULL, 'O zero (ou raiz) de uma função é o valor de x que faz a função valer zero. No gráfico, é o ponto onde a reta cruza o eixo x, que tem a forma (x, 0).', NULL, NULL),
(6102, 61, 2, 'DICA', NULL, 'Não confunda: o ponto onde a reta cruza o eixo y é o b, e o ponto onde cruza o eixo x é o zero da função.', NULL, NULL),
(6201, 62, 1, 'TEXTO', NULL, 'Iguale a lei a zero e resolva a equação ax + b = 0:', NULL, NULL),
(6202, 62, 2, 'FORMULA', NULL, 'x = −b ÷ a', NULL, NULL),
(6203, 62, 3, 'EXEMPLO', 'Zero de f(x) = 4x − 20', '4x − 20 = 0
4x = 20
x = 5', NULL, NULL),
(6204, 62, 4, 'EXEMPLO', 'Zero de f(x) = −5x + 10', '−5x + 10 = 0
−5x = −10
x = (−10) ÷ (−5) = 2', NULL, NULL),
(6205, 62, 5, 'EXEMPLO', 'Zero de f(x) = 2x + 9', '2x + 9 = 0
2x = −9
x = −9 ÷ 2 = −4,5
O zero pode ser negativo ou fracionário.', NULL, NULL),
(6206, 62, 6, 'DICA', NULL, 'Cuidado com os sinais ao dividir: negativo dividido por negativo dá positivo.', NULL, NULL),
(7101, 71, 1, 'TEXTO', NULL, 'O sinal do coeficiente a define o comportamento da função:
• a > 0: crescente (quanto maior x, maior f(x)).
• a < 0: decrescente (quanto maior x, menor f(x)).
• a = 0: constante, f(x) = b para qualquer x (reta horizontal).', NULL, NULL),
(7102, 71, 2, 'EXEMPLO', 'f(x) = 2x − 3', 'a = 2 > 0: a função é crescente.', NULL, NULL),
(7103, 71, 3, 'GRAFICO', NULL, NULL, 2.0, -3.0),
(7104, 71, 4, 'EXEMPLO', 'h(x) = −3x + 4', 'a = −3 < 0: a função é decrescente.', NULL, NULL),
(7105, 71, 5, 'GRAFICO', NULL, NULL, -3.0, 4.0),
(7106, 71, 6, 'EXEMPLO', 'p(x) = 0x + 9', 'a = 0: p(x) = 9 para todo x. A função é constante.', NULL, NULL),
(7201, 72, 1, 'TEXTO', NULL, 'Quando o coeficiente a depende de uma letra (como m), aplique a condição do sinal à expressão inteira que multiplica x e resolva a inequação.', NULL, NULL),
(7202, 72, 2, 'EXEMPLO', 'g(x) = (m + 3)x − 5 é decrescente quando…', 'Decrescente exige a < 0.
m + 3 < 0
m < −3', NULL, NULL),
(7203, 72, 3, 'DICA', NULL, 'Se a expressão de a for igual a zero, a função fica constante: nem crescente, nem decrescente.', NULL, NULL),
(8101, 81, 1, 'TEXTO', NULL, '1) Identifique o valor fixo (cobrado mesmo sem usar nada): ele vira o b.
2) Identifique quanto muda a cada unidade: vira o a.
3) Monte f(x) = ax + b e use a lei para responder.', NULL, NULL),
(8102, 81, 2, 'EXEMPLO', 'Aluguel de bicicleta: taxa de R$ 12 mais R$ 4 por hora. Quanto custa usar por 3 horas?', 'C(h) = 4h + 12
C(3) = 4·3 + 12 = 24 reais', NULL, NULL),
(8103, 81, 3, 'EXEMPLO', 'Um serviço custa R$ 14 por 2 horas e R$ 26 por 5 horas. Qual é a lei?', 'a = (26 − 14) ÷ (5 − 2) = 4
b = 14 − 4·2 = 6
C(h) = 4h + 6', NULL, NULL),
(8104, 81, 4, 'DICA', NULL, 'Quando o problema dá dois valores em vez do fixo, calcule a pela taxa de variação e depois descubra b substituindo um deles.', NULL, NULL),
(8201, 82, 1, 'TEXTO', NULL, 'Às vezes o problema informa o valor final e pergunta o x. Substitua o valor em f(x) e resolva a equação para x.', NULL, NULL),
(8202, 82, 2, 'EXEMPLO', 'Academia: matrícula de R$ 80 mais R$ 90 por mês. Em quantos meses o total pago chega a R$ 440?', 'T(m) = 90m + 80
90m + 80 = 440
90m = 360
m = 4 meses', NULL, NULL);

UPDATE questao SET secao_revisao = 'plano' WHERE id = 101;
UPDATE questao SET secao_revisao = 'equacao' WHERE id = 102;
UPDATE questao SET secao_revisao = 'equacao' WHERE id = 103;
UPDATE questao SET secao_revisao = 'plano' WHERE id = 104;
UPDATE questao SET secao_revisao = 'definicao' WHERE id = 201;
UPDATE questao SET secao_revisao = 'valor-numerico' WHERE id = 202;
UPDATE questao SET secao_revisao = 'valor-numerico' WHERE id = 203;
UPDATE questao SET secao_revisao = 'definicao' WHERE id = 204;
UPDATE questao SET secao_revisao = 'forma' WHERE id = 301;
UPDATE questao SET secao_revisao = 'forma' WHERE id = 302;
UPDATE questao SET secao_revisao = 'lei' WHERE id = 303;
UPDATE questao SET secao_revisao = 'lei' WHERE id = 304;
UPDATE questao SET secao_revisao = 'coef-b' WHERE id = 401;
UPDATE questao SET secao_revisao = 'coef-a' WHERE id = 402;
UPDATE questao SET secao_revisao = 'coef-a' WHERE id = 403;
UPDATE questao SET secao_revisao = 'dois-pontos' WHERE id = 404;
UPDATE questao SET secao_revisao = 'reta' WHERE id = 501;
UPDATE questao SET secao_revisao = 'construir' WHERE id = 502;
UPDATE questao SET secao_revisao = 'ler-reta' WHERE id = 503;
UPDATE questao SET secao_revisao = 'ler-reta' WHERE id = 504;
UPDATE questao SET secao_revisao = 'zero-calculo' WHERE id = 601;
UPDATE questao SET secao_revisao = 'zero-calculo' WHERE id = 602;
UPDATE questao SET secao_revisao = 'zero-definicao' WHERE id = 603;
UPDATE questao SET secao_revisao = 'zero-calculo' WHERE id = 604;
UPDATE questao SET secao_revisao = 'sinal-a' WHERE id = 701;
UPDATE questao SET secao_revisao = 'sinal-a' WHERE id = 702;
UPDATE questao SET secao_revisao = 'parametro' WHERE id = 703;
UPDATE questao SET secao_revisao = 'sinal-a' WHERE id = 704;
UPDATE questao SET secao_revisao = 'modelar' WHERE id = 801;
UPDATE questao SET secao_revisao = 'modelar' WHERE id = 802;
UPDATE questao SET secao_revisao = 'inverso' WHERE id = 803;
UPDATE questao SET secao_revisao = 'modelar' WHERE id = 804;
