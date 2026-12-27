package br.com.rocha.funcaoafim.repository;

import br.com.rocha.funcaoafim.domain.BlocoRevisao;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Collection;
import java.util.List;

public interface BlocoRevisaoRepository extends JpaRepository<BlocoRevisao, Long> {

    List<BlocoRevisao> findBySecaoIdInOrderBySecaoIdAscOrdemAsc(Collection<Long> secaoIds);
}
