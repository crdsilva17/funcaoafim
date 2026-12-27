package br.com.rocha.funcaoafim.service;

import br.com.rocha.funcaoafim.domain.Modulo;
import br.com.rocha.funcaoafim.domain.Questao;
import br.com.rocha.funcaoafim.repository.ModuloRepository;
import br.com.rocha.funcaoafim.repository.QuestaoRepository;
import br.com.rocha.funcaoafim.repository.TentativaRepository;
import br.com.rocha.funcaoafim.web.dto.Dtos.ModuloResumoDto;
import br.com.rocha.funcaoafim.web.dto.Dtos.QuestaoDto;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

@Service
public class ModuloService {

    /** Percentual de questões acertadas no módulo anterior necessário para liberar o próximo. */
    public static final int PERCENTUAL_PARA_DESBLOQUEAR = 70;

    private final ModuloRepository moduloRepository;
    private final QuestaoRepository questaoRepository;
    private final TentativaRepository tentativaRepository;

    public ModuloService(ModuloRepository moduloRepository,
                         QuestaoRepository questaoRepository,
                         TentativaRepository tentativaRepository) {
        this.moduloRepository = moduloRepository;
        this.questaoRepository = questaoRepository;
        this.tentativaRepository = tentativaRepository;
    }

    /** Lista os módulos em ordem, com progresso do usuário e se estão liberados. */
    @Transactional(readOnly = true)
    public List<ModuloResumoDto> listar(Long usuarioId) {
        List<ModuloResumoDto> resultado = new ArrayList<>();
        int percentualAnterior = 100; // o primeiro módulo é sempre liberado
        for (Modulo m : moduloRepository.findAllByOrderByOrdemAsc()) {
            long total = questaoRepository.countByModuloId(m.getId());
            long acertadas = tentativaRepository.contarAcertadasNoModulo(usuarioId, m.getId());
            int percentual = total == 0 ? 0 : (int) (acertadas * 100 / total);
            boolean desbloqueado = percentualAnterior >= PERCENTUAL_PARA_DESBLOQUEAR;
            resultado.add(new ModuloResumoDto(m.getId(), m.getOrdem(), m.getTitulo(), m.getDescricao(),
                    total, acertadas, percentual, desbloqueado));
            percentualAnterior = percentual;
        }
        return resultado;
    }

    @Transactional(readOnly = true)
    public ModuloResumoDto buscarResumo(Long usuarioId, Long moduloId) {
        return listar(usuarioId).stream()
                .filter(m -> m.id().equals(moduloId))
                .findFirst()
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Módulo não encontrado."));
    }

    @Transactional(readOnly = true)
    public List<QuestaoDto> questoes(Long usuarioId, Long moduloId) {
        ModuloResumoDto resumo = buscarResumo(usuarioId, moduloId);
        if (!resumo.desbloqueado()) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN,
                    "Acerte pelo menos " + PERCENTUAL_PARA_DESBLOQUEAR + "% do módulo anterior para liberar este.");
        }
        Set<Long> acertadas = new HashSet<>(tentativaRepository.findQuestaoIdsAcertadas(usuarioId));
        return questaoRepository.findByModuloIdOrderByOrdemAsc(moduloId).stream()
                .map(q -> paraDto(q, acertadas.contains(q.getId())))
                .toList();
    }

    private static QuestaoDto paraDto(Questao q, boolean acertada) {
        List<String> opcoes = (q.getOpcoes() == null || q.getOpcoes().isBlank())
                ? List.of()
                : Arrays.stream(q.getOpcoes().split("\\|")).map(String::trim).toList();
        return new QuestaoDto(q.getId(), q.getOrdem(), q.getTipo(), q.getEnunciado(), opcoes, q.getPontos(), acertada,
                q.getSecaoRevisao());
    }
}
