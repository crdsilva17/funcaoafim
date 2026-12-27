package br.com.rocha.funcaoafim.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

/** Conteúdo cadastrado via migration (somente leitura pela aplicação). */
@Entity
@Table(name = "questao")
public class Questao {

    @Id
    private Long id;

    @Column(name = "modulo_id")
    private Long moduloId;

    private int ordem;

    @Enumerated(EnumType.STRING)
    @JdbcTypeCode(SqlTypes.VARCHAR)
    private TipoQuestao tipo;

    private String enunciado;

    /** Alternativas separadas por "|" (apenas para MULTIPLA_ESCOLHA). */
    private String opcoes;

    private String gabarito;
    private String explicacao;
    private int pontos;

    /** Código da seção de revisão relacionada (no mesmo módulo). */
    @Column(name = "secao_revisao")
    private String secaoRevisao;

    protected Questao() {
    }

    public Long getId() { return id; }
    public Long getModuloId() { return moduloId; }
    public int getOrdem() { return ordem; }
    public TipoQuestao getTipo() { return tipo; }
    public String getEnunciado() { return enunciado; }
    public String getOpcoes() { return opcoes; }
    public String getGabarito() { return gabarito; }
    public String getExplicacao() { return explicacao; }
    public int getPontos() { return pontos; }
    public String getSecaoRevisao() { return secaoRevisao; }
}
