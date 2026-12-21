package br.com.rocha.funcaoafim.domain;

/**
 * Formato da resposta esperada em uma questão.
 *
 * MULTIPLA_ESCOLHA: resposta = índice da alternativa (0, 1, 2...).
 * NUMERICA: resposta = número (aceita vírgula e fração, ex.: "1,5" ou "3/2").
 * RETA: resposta = "a;b" (coeficientes da reta, ex.: "2;1" para f(x) = 2x + 1).
 */
public enum TipoQuestao {
    MULTIPLA_ESCOLHA,
    NUMERICA,
    RETA
}
