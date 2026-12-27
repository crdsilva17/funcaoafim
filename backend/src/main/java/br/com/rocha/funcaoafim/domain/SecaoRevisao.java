package br.com.rocha.funcaoafim.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/** Seção do conteúdo de revisão. {@code moduloId} nulo = visão geral. Somente leitura. */
@Entity
@Table(name = "secao_revisao")
public class SecaoRevisao {

    @Id
    private Long id;

    @Column(name = "modulo_id")
    private Long moduloId;

    private String codigo;
    private int ordem;
    private String titulo;

    protected SecaoRevisao() {
    }

    public Long getId() { return id; }
    public Long getModuloId() { return moduloId; }
    public String getCodigo() { return codigo; }
    public int getOrdem() { return ordem; }
    public String getTitulo() { return titulo; }
}
