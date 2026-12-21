package br.com.rocha.funcaoafim.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

/** Conquista cadastrada via migration. A regra depende do tipo (ver TipoConquista). */
@Entity
@Table(name = "conquista")
public class Conquista {

    @Id
    private Long id;

    private String titulo;
    private String descricao;

    @Enumerated(EnumType.STRING)
    @JdbcTypeCode(SqlTypes.VARCHAR)
    private TipoConquista tipo;

    private Integer parametro;

    @Column(name = "modulo_id")
    private Long moduloId;

    protected Conquista() {
    }

    public Long getId() { return id; }
    public String getTitulo() { return titulo; }
    public String getDescricao() { return descricao; }
    public TipoConquista getTipo() { return tipo; }
    public Integer getParametro() { return parametro; }
    public Long getModuloId() { return moduloId; }
}
