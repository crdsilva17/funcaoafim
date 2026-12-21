package br.com.rocha.funcaoafim.web.dto;

import br.com.rocha.funcaoafim.domain.TipoQuestao;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

import java.util.List;

/** Todos os DTOs da API em um só arquivo, para facilitar a leitura. */
public final class Dtos {

    private Dtos() {
    }

    // ---- Autenticação ----

    public record RegistroRequest(
            @NotBlank(message = "Informe o nome.") @Size(max = 120) String nome,
            @NotBlank(message = "Informe o e-mail.") @Email(message = "E-mail inválido.") @Size(max = 160) String email,
            @NotBlank(message = "Informe a senha.") @Size(min = 6, max = 72, message = "A senha deve ter de 6 a 72 caracteres.") String senha) {
    }

    public record LoginRequest(
            @NotBlank(message = "Informe o e-mail.") String email,
            @NotBlank(message = "Informe a senha.") String senha) {
    }

    public record AuthResponse(String token, String nome, String email) {
    }

    // ---- Conteúdo ----

    public record ModuloResumoDto(
            Long id,
            int ordem,
            String titulo,
            String descricao,
            long totalQuestoes,
            long questoesAcertadas,
            int percentual,
            boolean desbloqueado) {
    }

    /** Questão enviada ao cliente: nunca inclui gabarito nem explicação. */
    public record QuestaoDto(
            Long id,
            int ordem,
            TipoQuestao tipo,
            String enunciado,
            List<String> opcoes,
            int pontos,
            boolean acertada) {
    }

    // ---- Resposta ----

    public record RespostaRequest(
            @NotBlank(message = "Informe a resposta.") @Size(max = 50, message = "Resposta muito longa.") String resposta) {
    }

    public record RespostaResultadoDto(
            boolean correta,
            String feedback,
            String explicacao,
            int pontosGanhos,
            long pontosTotais,
            int nivel,
            boolean subiuDeNivel,
            int percentualModulo,
            boolean moduloConcluido,
            List<ConquistaDto> novasConquistas) {
    }

    // ---- Perfil ----

    public record ConquistaDto(Long id, String titulo, String descricao, boolean conquistada) {
    }

    public record PerfilDto(
            String nome,
            String email,
            long pontos,
            int nivel,
            int pontosParaProximoNivel,
            long questoesAcertadas,
            long totalQuestoes) {
    }
}
