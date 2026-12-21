package br.com.rocha.funcaoafim.service;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

class PontuacaoTest {

    @Test
    void acertoDePrimeiraGanhaBonusDe50Porcento() {
        assertEquals(15, Pontuacao.calcular(10, true, true, false));
        assertEquals(37, Pontuacao.calcular(25, true, true, false));
    }

    @Test
    void acertoAposErroGanhaPontosBase() {
        assertEquals(10, Pontuacao.calcular(10, true, false, false));
    }

    @Test
    void erroNaoGanhaPontos() {
        assertEquals(0, Pontuacao.calcular(10, false, true, false));
    }

    @Test
    void repetirQuestaoJaAcertadaNaoGanhaPontos() {
        assertEquals(0, Pontuacao.calcular(10, true, false, true));
    }

    @Test
    void nivelSobeACada100Pontos() {
        assertEquals(1, Pontuacao.nivel(0));
        assertEquals(1, Pontuacao.nivel(99));
        assertEquals(2, Pontuacao.nivel(100));
        assertEquals(6, Pontuacao.nivel(500));
        assertEquals(100, Pontuacao.pontosParaProximoNivel(0));
        assertEquals(1, Pontuacao.pontosParaProximoNivel(99));
        assertEquals(100, Pontuacao.pontosParaProximoNivel(100));
    }
}
