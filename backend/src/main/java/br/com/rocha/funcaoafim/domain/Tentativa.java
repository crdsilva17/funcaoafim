package br.com.rocha.funcaoafim.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.LocalDateTime;

@Entity
@Table(name = "tentativa")
public class Tentativa {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "usuario_id", nullable = false)
    private Long usuarioId;

    @Column(name = "questao_id", nullable = false)
    private Long questaoId;

    @Column(nullable = false)
    private String resposta;

    @Column(nullable = false)
    private boolean acertou;

    @Column(name = "pontos_ganhos", nullable = false)
    private int pontosGanhos;

    @Column(name = "criado_em", nullable = false)
    private LocalDateTime criadoEm = LocalDateTime.now();

    protected Tentativa() {
    }

    public Tentativa(Long usuarioId, Long questaoId, String resposta, boolean acertou, int pontosGanhos) {
        this.usuarioId = usuarioId;
        this.questaoId = questaoId;
        this.resposta = resposta;
        this.acertou = acertou;
        this.pontosGanhos = pontosGanhos;
    }

    public Long getId() { return id; }
    public Long getUsuarioId() { return usuarioId; }
    public Long getQuestaoId() { return questaoId; }
    public String getResposta() { return resposta; }
    public boolean isAcertou() { return acertou; }
    public int getPontosGanhos() { return pontosGanhos; }
    public LocalDateTime getCriadoEm() { return criadoEm; }
}
