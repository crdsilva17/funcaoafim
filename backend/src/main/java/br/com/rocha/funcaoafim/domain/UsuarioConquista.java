package br.com.rocha.funcaoafim.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.LocalDateTime;

@Entity
@Table(name = "usuario_conquista")
public class UsuarioConquista {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "usuario_id", nullable = false)
    private Long usuarioId;

    @Column(name = "conquista_id", nullable = false)
    private Long conquistaId;

    @Column(name = "conquistada_em", nullable = false)
    private LocalDateTime conquistadaEm = LocalDateTime.now();

    protected UsuarioConquista() {
    }

    public UsuarioConquista(Long usuarioId, Long conquistaId) {
        this.usuarioId = usuarioId;
        this.conquistaId = conquistaId;
    }

    public Long getId() { return id; }
    public Long getUsuarioId() { return usuarioId; }
    public Long getConquistaId() { return conquistaId; }
    public LocalDateTime getConquistadaEm() { return conquistadaEm; }
}
