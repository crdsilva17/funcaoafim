package br.com.rocha.funcaoafim.service;

import br.com.rocha.funcaoafim.domain.TipoQuestao;

import java.util.OptionalDouble;

/**
 * Regras de correção das respostas. Classe pura (sem Spring), fácil de testar.
 */
public final class Correcao {

    /** Diferença máxima aceita entre resposta e gabarito em questões numéricas. */
    public static final double TOLERANCIA = 0.01;

    private static final String NUMERO = "[+-]?\\d+(\\.\\d+)?";
    private static final String NUMERO_OU_FRACAO = NUMERO + "(/" + NUMERO + ")?";

    private Correcao() {
    }

    /** A resposta tem o formato esperado para o tipo da questão? (se não, não conta como tentativa) */
    public static boolean formatoValido(TipoQuestao tipo, String resposta) {
        if (resposta == null || resposta.isBlank()) {
            return false;
        }
        return switch (tipo) {
            case MULTIPLA_ESCOLHA -> resposta.trim().matches("\\d+");
            case NUMERICA -> parseNumero(resposta).isPresent();
            case RETA -> {
                String[] p = partesReta(resposta);
                yield p != null && parseNumero(p[0]).isPresent() && parseNumero(p[1]).isPresent();
            }
        };
    }

    /** As duas respostas são equivalentes para o tipo da questão? Usada para o gabarito e para erros comuns. */
    public static boolean equivalentes(TipoQuestao tipo, String esperada, String recebida) {
        if (esperada == null || recebida == null) {
            return false;
        }
        return switch (tipo) {
            case MULTIPLA_ESCOLHA -> esperada.trim().equals(recebida.trim());
            case NUMERICA -> iguais(esperada, recebida);
            case RETA -> {
                String[] e = partesReta(esperada);
                String[] r = partesReta(recebida);
                yield e != null && r != null && iguais(e[0], r[0]) && iguais(e[1], r[1]);
            }
        };
    }

    /** Converte "3", "-2,5", "−2.5" (menos tipográfico) ou "1/2" em número. */
    public static OptionalDouble parseNumero(String texto) {
        if (texto == null) {
            return OptionalDouble.empty();
        }
        String t = texto.trim().replace('−', '-').replace(" ", "").replace(',', '.');
        if (!t.matches(NUMERO_OU_FRACAO)) {
            return OptionalDouble.empty();
        }
        try {
            int barra = t.indexOf('/');
            double valor;
            if (barra >= 0) {
                double numerador = Double.parseDouble(t.substring(0, barra));
                double denominador = Double.parseDouble(t.substring(barra + 1));
                if (denominador == 0) {
                    return OptionalDouble.empty();
                }
                valor = numerador / denominador;
            } else {
                valor = Double.parseDouble(t);
            }
            return OptionalDouble.of(valor);
        } catch (NumberFormatException e) {
            return OptionalDouble.empty();
        }
    }

    private static boolean iguais(String a, String b) {
        OptionalDouble x = parseNumero(a);
        OptionalDouble y = parseNumero(b);
        return x.isPresent() && y.isPresent() && Math.abs(x.getAsDouble() - y.getAsDouble()) <= TOLERANCIA;
    }

    private static String[] partesReta(String texto) {
        String[] partes = texto.split(";", -1);
        return partes.length == 2 ? partes : null;
    }
}
