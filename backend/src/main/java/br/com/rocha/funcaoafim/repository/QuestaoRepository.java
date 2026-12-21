package br.com.rocha.funcaoafim.repository;

import br.com.rocha.funcaoafim.domain.Questao;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface QuestaoRepository extends JpaRepository<Questao, Long> {

    List<Questao> findByModuloIdOrderByOrdemAsc(Long moduloId);

    long countByModuloId(Long moduloId);
}
