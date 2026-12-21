package br.com.rocha.funcaoafim.repository;

import br.com.rocha.funcaoafim.domain.Tentativa;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface TentativaRepository extends JpaRepository<Tentativa, Long> {

    boolean existsByUsuarioIdAndQuestaoId(Long usuarioId, Long questaoId);

    boolean existsByUsuarioIdAndQuestaoIdAndAcertouTrue(Long usuarioId, Long questaoId);

    boolean existsByUsuarioIdAndAcertouTrue(Long usuarioId);

    /** Últimas 10 tentativas do usuário (mais recente primeiro), usadas para calcular sequências de acertos. */
    List<Tentativa> findTop10ByUsuarioIdOrderByIdDesc(Long usuarioId);

    @Query("select distinct t.questaoId from Tentativa t "
            + "where t.usuarioId = :usuarioId and t.acertou = true")
    List<Long> findQuestaoIdsAcertadas(@Param("usuarioId") Long usuarioId);

    @Query("select count(distinct t.questaoId) from Tentativa t "
            + "where t.usuarioId = :usuarioId and t.acertou = true")
    long contarAcertadas(@Param("usuarioId") Long usuarioId);

    @Query("select count(distinct t.questaoId) from Tentativa t "
            + "where t.usuarioId = :usuarioId and t.acertou = true "
            + "and t.questaoId in (select q.id from Questao q where q.moduloId = :moduloId)")
    long contarAcertadasNoModulo(@Param("usuarioId") Long usuarioId, @Param("moduloId") Long moduloId);
}
