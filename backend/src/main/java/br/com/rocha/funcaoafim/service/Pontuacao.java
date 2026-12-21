package br.com.rocha.funcaoafim.service;

/**
 * Regras de pontuação e nível. Classe pura (sem Spring), fácil de testar.
 *
 * - Acerto de primeira: pontos base + 50% de bônus.
 * - Acerto após erros: pontos base.
 * - Erro, ou acerto em questão já acertada antes: 0 (evita "farmar" pontos repetindo questões).
 * - Nível = 1 + (pontos totais / 100).
 */
public final class Pontuacao {

    public static final int PONTOS_POR_NIVEL = 100;

    private Pontuacao() {
    }

    public static int calcular(int pontosBase, boolean acertou, boolean primeiraTentativa, boolean jaAcertouAntes) {
        if (!acertou || jaAcertouAntes) {
            return 0;
        }
        return primeiraTentativa ? pontosBase + pontosBase / 2 : pontosBase;
    }

    public static int nivel(long pontosTotais) {
        return (int) (pontosTotais / PONTOS_POR_NIVEL) + 1;
    }

    public static int pontosParaProximoNivel(long pontosTotais) {
        return PONTOS_POR_NIVEL - (int) (pontosTotais % PONTOS_POR_NIVEL);
    }
}
