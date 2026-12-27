package br.com.rocha.funcaoafim.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

/** Bloco (texto, fórmula, exemplo, dica ou gráfico) de uma seção de revisão. Somente leitura. */
@Entity
@Table(name = "bloco_revisao")
public class BlocoRevisao {

    @Id
    private Long id;

    @Column(name = "secao_id")
    private Long secaoId;

    private int ordem;

    @Enumerated(EnumType.STRING)
    @JdbcTypeCode(SqlTypes.VARCHAR)
    private TipoBloco tipo;

    /** Enunciado do exemplo (só para EXEMPLO). */
    private String titulo;

    private String texto;

    /** Coeficientes do gráfico ilustrativo (só para GRAFICO). */
    @Column(name = "coef_a")
    private Double coefA;

    @Column(name = "coef_b")
    private Double coefB;

    protected BlocoRevisao() {
    }

    public Long getId() { return id; }
    public Long getSecaoId() { return secaoId; }
    public int getOrdem() { return ordem; }
    public TipoBloco getTipo() { return tipo; }
    public String getTitulo() { return titulo; }
    public String getTexto() { return texto; }
    public Double getCoefA() { return coefA; }
    public Double getCoefB() { return coefB; }
}
