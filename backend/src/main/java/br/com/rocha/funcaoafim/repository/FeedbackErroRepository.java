package br.com.rocha.funcaoafim.repository;

import br.com.rocha.funcaoafim.domain.FeedbackErro;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface FeedbackErroRepository extends JpaRepository<FeedbackErro, Long> {

    List<FeedbackErro> findByQuestaoId(Long questaoId);
}
