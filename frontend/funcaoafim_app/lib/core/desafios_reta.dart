/// Ponto do plano cartesiano mostrado no desafio da reta.
class PontoReta {
  const PontoReta(this.x, this.y);

  final double x;
  final double y;
}

/// Dados visuais de uma questão do tipo RETA: pontos que a reta deve atravessar
/// e os nomes dos eixos (para problemas de contexto, como itens e reais).
class DesafioReta {
  const DesafioReta({
    required this.pontos,
    this.rotuloX = 'x',
    this.rotuloY = 'y',
  });

  final List<PontoReta> pontos;
  final String rotuloX;
  final String rotuloY;
}

/// Desafios por id de questão. Os pontos precisam concordar com o enunciado e com o gabarito
/// cadastrado no back-end (V2__conteudo_inicial.sql). Uma questão de reta que não esteja aqui
/// continua funcionando: o gráfico aparece só com a reta, sem pontos.
const Map<int, DesafioReta> desafiosDeReta = {
  // Módulo 4: pontos (0, 1) e (2, 5). Gabarito 2;1.
  404: DesafioReta(pontos: [PontoReta(0, 1), PontoReta(2, 5)]),
  // Módulo 5: pontos (0, 4) e (2, 0). Gabarito -2;4.
  504: DesafioReta(pontos: [PontoReta(0, 4), PontoReta(2, 0)]),
  // Módulo 8: entrega com 0 itens custa 10 e com 4 itens custa 30. Gabarito 5;10.
  804: DesafioReta(
    pontos: [PontoReta(0, 10), PontoReta(4, 30)],
    rotuloX: 'itens',
    rotuloY: 'R\$',
  ),
};

/// A reta y = a·x + b passa pelo ponto? (valores dos sliders são múltiplos de 0,5, então a conta é exata)
bool retaPassaPeloPonto(double a, double b, PontoReta ponto) {
  return (a * ponto.x + b - ponto.y).abs() < 1e-6;
}
