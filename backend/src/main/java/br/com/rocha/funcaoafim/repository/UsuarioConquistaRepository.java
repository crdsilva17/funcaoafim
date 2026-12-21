package br.com.rocha.funcaoafim.repository;

import br.com.rocha.funcaoafim.domain.UsuarioConquista;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface UsuarioConquistaRepository extends JpaRepository<UsuarioConquista, Long> {

    List<UsuarioConquista> findByUsuarioId(Long usuarioId);
}
