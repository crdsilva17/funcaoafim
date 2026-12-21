package br.com.rocha.funcaoafim.domain;

public enum TipoConquista {
    /** Primeira questão acertada. */
    PRIMEIRO_ACERTO,
    /** N acertos seguidos (N = parametro). */
    SEQUENCIA_ACERTOS,
    /** Todas as questões de um módulo acertadas (moduloId). */
    MODULO_COMPLETO,
    /** Pontuação total mínima (parametro). */
    PONTOS
}
