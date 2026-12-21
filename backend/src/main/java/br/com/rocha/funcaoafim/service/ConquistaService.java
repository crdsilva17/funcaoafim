package br.com.rocha.funcaoafim.service;

import br.com.rocha.funcaoafim.domain.Conquista;
import br.com.rocha.funcaoafim.domain.Tentativa;
import br.com.rocha.funcaoafim.domain.Usuario;
import br.com.rocha.funcaoafim.domain.UsuarioConquista;
import br.com.rocha.funcaoafim.repository.ConquistaRepository;
import br.com.rocha.funcaoafim.repository.QuestaoRepository;
import br.com.rocha.funcaoafim.repository.TentativaRepository;
import br.com.rocha.funcaoafim.repository.UsuarioConquistaRepository;
import br.com.rocha.funcaoafim.web.dto.Dtos.ConquistaDto;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

@Service
public class ConquistaService {

    private final ConquistaRepository conquistaRepository;
    private final UsuarioConquistaRepository usuarioConquistaRepository;
    private final TentativaRepository tentativaRepository;
    private final QuestaoRepository questaoRepository;

    public ConquistaService(ConquistaRepository conquistaRepository,
                            UsuarioConquistaRepository usuarioConquistaRepository,
                            TentativaRepository tentativaRepository,
                            QuestaoRepository questaoRepository) {
        this.conquistaRepository = conquistaRepository;
        this.usuarioConquistaRepository = usuarioConquistaRepository;
        this.tentativaRepository = tentativaRepository;
        this.questaoRepository = questaoRepository;
    }

    /**
     * Verifica quais conquistas o usuário passou a atender e as registra.
     * Deve ser chamada na mesma transação que salvou a tentativa e atualizou os pontos.
     */
    @Transactional
    public List<ConquistaDto> avaliarNovas(Usuario usuario) {
        Set<Long> jaTem = idsDasConquistasDoUsuario(usuario.getId());
        List<ConquistaDto> novas = new ArrayList<>();
        for (Conquista c : conquistaRepository.findAll()) {
            if (!jaTem.contains(c.getId()) && atende(usuario, c)) {
                usuarioConquistaRepository.save(new UsuarioConquista(usuario.getId(), c.getId()));
                novas.add(new ConquistaDto(c.getId(), c.getTitulo(), c.getDescricao(), true));
            }
        }
        return novas;
    }

    /** Todas as conquistas, marcando quais o usuário já obteve. */
    @Transactional(readOnly = true)
    public List<ConquistaDto> listar(Long usuarioId) {
        Set<Long> jaTem = idsDasConquistasDoUsuario(usuarioId);
        return conquistaRepository.findAll().stream()
                .sorted((a, b) -> Long.compare(a.getId(), b.getId()))
                .map(c -> new ConquistaDto(c.getId(), c.getTitulo(), c.getDescricao(), jaTem.contains(c.getId())))
                .toList();
    }

    private Set<Long> idsDasConquistasDoUsuario(Long usuarioId) {
        return usuarioConquistaRepository.findByUsuarioId(usuarioId).stream()
                .map(UsuarioConquista::getConquistaId)
                .collect(Collectors.toCollection(HashSet::new));
    }

    private boolean atende(Usuario usuario, Conquista c) {
        return switch (c.getTipo()) {
            case PRIMEIRO_ACERTO -> tentativaRepository.existsByUsuarioIdAndAcertouTrue(usuario.getId());
            case SEQUENCIA_ACERTOS -> sequenciaAtual(usuario.getId()) >= c.getParametro();
            case MODULO_COMPLETO -> {
                long total = questaoRepository.countByModuloId(c.getModuloId());
                yield total > 0 && tentativaRepository.contarAcertadasNoModulo(usuario.getId(), c.getModuloId()) == total;
            }
            case PONTOS -> usuario.getPontos() >= c.getParametro();
        };
    }

    /** Quantos acertos consecutivos o usuário tem nas últimas tentativas (até 10). */
    private int sequenciaAtual(Long usuarioId) {
        int sequencia = 0;
        for (Tentativa t : tentativaRepository.findTop10ByUsuarioIdOrderByIdDesc(usuarioId)) {
            if (!t.isAcertou()) {
                break;
            }
            sequencia++;
        }
        return sequencia;
    }
}
