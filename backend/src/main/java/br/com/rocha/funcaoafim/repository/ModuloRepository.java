package br.com.rocha.funcaoafim.repository;

import br.com.rocha.funcaoafim.domain.Modulo;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ModuloRepository extends JpaRepository<Modulo, Long> {

    List<Modulo> findAllByOrderByOrdemAsc();
}
