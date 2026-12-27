package br.com.rocha.funcaoafim.repository;

import br.com.rocha.funcaoafim.domain.SecaoRevisao;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface SecaoRevisaoRepository extends JpaRepository<SecaoRevisao, Long> {

    List<SecaoRevisao> findByModuloIdOrderByOrdemAsc(Long moduloId);

    List<SecaoRevisao> findByModuloIdIsNullOrderByOrdemAsc();
}
