package br.com.rocha.funcaoafim.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/** Mensagem específica para um erro comum em uma questão (ex.: trocar a e b). */
@Entity
@Table(name = "feedback_erro")
public class FeedbackErro {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "questao_id")
    private Long questaoId;

    /** Resposta errada que dispara a mensagem, no mesmo formato da resposta da questão. */
    private String resposta;

    private String mensagem;

    protected FeedbackErro() {
    }

    public Long getId() { return id; }
    public Long getQuestaoId() { return questaoId; }
    public String getResposta() { return resposta; }
    public String getMensagem() { return mensagem; }
}
