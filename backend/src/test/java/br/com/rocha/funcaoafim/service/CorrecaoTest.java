package br.com.rocha.funcaoafim.service;

import br.com.rocha.funcaoafim.domain.TipoQuestao;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class CorrecaoTest {

    @Test
    void multiplaEscolhaComparaIndiceExato() {
        assertTrue(Correcao.equivalentes(TipoQuestao.MULTIPLA_ESCOLHA, "2", " 2 "));
        assertFalse(Correcao.equivalentes(TipoQuestao.MULTIPLA_ESCOLHA, "2", "1"));
    }

    @Test
    void numericaAceitaVirgulaFracaoEMenosTipografico() {
        assertTrue(Correcao.equivalentes(TipoQuestao.NUMERICA, "-3", "−3"));
        assertTrue(Correcao.equivalentes(TipoQuestao.NUMERICA, "1.5", "1,5"));
        assertTrue(Correcao.equivalentes(TipoQuestao.NUMERICA, "0.5", "1/2"));
        assertTrue(Correcao.equivalentes(TipoQuestao.NUMERICA, "5/3", "1,67"));
    }

    @Test
    void numericaRejeitaValorDiferente() {
        assertFalse(Correcao.equivalentes(TipoQuestao.NUMERICA, "4", "10"));
        assertFalse(Correcao.equivalentes(TipoQuestao.NUMERICA, "3", "-3"));
    }

    @Test
    void retaExigeOsDoisCoeficientesNaOrdemCerta() {
        assertTrue(Correcao.equivalentes(TipoQuestao.RETA, "2;1", "2; 1"));
        assertTrue(Correcao.equivalentes(TipoQuestao.RETA, "-2;4", "−2;4"));
        assertFalse(Correcao.equivalentes(TipoQuestao.RETA, "2;1", "1;2"));
    }

    @Test
    void formatoValidoRejeitaLixo() {
        assertFalse(Correcao.formatoValido(TipoQuestao.NUMERICA, "abc"));
        assertFalse(Correcao.formatoValido(TipoQuestao.NUMERICA, "5f"));
        assertFalse(Correcao.formatoValido(TipoQuestao.NUMERICA, "NaN"));
        assertFalse(Correcao.formatoValido(TipoQuestao.NUMERICA, "1/0"));
        assertFalse(Correcao.formatoValido(TipoQuestao.NUMERICA, "  "));
        assertFalse(Correcao.formatoValido(TipoQuestao.MULTIPLA_ESCOLHA, "a"));
        assertFalse(Correcao.formatoValido(TipoQuestao.RETA, "2"));
        assertFalse(Correcao.formatoValido(TipoQuestao.RETA, "2;1;3"));
        assertTrue(Correcao.formatoValido(TipoQuestao.RETA, "2;-1"));
        assertTrue(Correcao.formatoValido(TipoQuestao.NUMERICA, "-2,5"));
    }
}
