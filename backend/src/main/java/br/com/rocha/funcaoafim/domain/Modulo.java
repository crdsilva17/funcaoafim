package br.com.rocha.funcaoafim.domain;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/** Conteúdo cadastrado via migration (somente leitura pela aplicação). */
@Entity
@Table(name = "modulo")
public class Modulo {

    @Id
    private Long id;
    private int ordem;
    private String titulo;
    private String descricao;

    protected Modulo() {
    }

    public Long getId() { return id; }
    public int getOrdem() { return ordem; }
    public String getTitulo() { return titulo; }
    public String getDescricao() { return descricao; }
}
