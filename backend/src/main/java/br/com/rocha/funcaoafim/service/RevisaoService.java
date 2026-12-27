package br.com.rocha.funcaoafim.service;

import br.com.rocha.funcaoafim.domain.BlocoRevisao;
import br.com.rocha.funcaoafim.domain.Modulo;
import br.com.rocha.funcaoafim.domain.SecaoRevisao;
import br.com.rocha.funcaoafim.repository.BlocoRevisaoRepository;
import br.com.rocha.funcaoafim.repository.ModuloRepository;
import br.com.rocha.funcaoafim.repository.SecaoRevisaoRepository;
import br.com.rocha.funcaoafim.web.dto.Dtos.BlocoRevisaoDto;
import br.com.rocha.funcaoafim.web.dto.Dtos.RevisaoDto;
import br.com.rocha.funcaoafim.web.dto.Dtos.RevisaoIndiceDto;
import br.com.rocha.funcaoafim.web.dto.Dtos.RevisaoResumoDto;
import br.com.rocha.funcaoafim.web.dto.Dtos.SecaoRevisaoDto;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

/**
 * Conteúdo de revisão (conceitos, sem os valores das questões). Fica sempre disponível,
 * mesmo para módulos ainda bloqueados: é material de estudo, não de pontuação.
 */
@Service
public class RevisaoService {

    /** Id usado na API para a visão geral (não é um módulo da trilha). */
    public static final long ID_VISAO_GERAL = 0L;
    private static final String TITULO_VISAO_GERAL = "Visão geral da função afim";
    private static final String RESUMO_VISAO_GERAL =
            "O essencial em uma tela: o que é, como é o gráfico e para que serve.";

    private final ModuloRepository moduloRepository;
    private final SecaoRevisaoRepository secaoRepository;
    private final BlocoRevisaoRepository blocoRepository;

    public RevisaoService(ModuloRepository moduloRepository,
                          SecaoRevisaoRepository secaoRepository,
                          BlocoRevisaoRepository blocoRepository) {
        this.moduloRepository = moduloRepository;
        this.secaoRepository = secaoRepository;
        this.blocoRepository = blocoRepository;
    }

    @Transactional(readOnly = true)
    public RevisaoIndiceDto indice() {
        List<RevisaoResumoDto> modulos = moduloRepository.findAllByOrderByOrdemAsc().stream()
                .map(m -> new RevisaoResumoDto(m.getId(), m.getTitulo(), m.getDescricao()))
                .toList();
        return new RevisaoIndiceDto(
                new RevisaoResumoDto(ID_VISAO_GERAL, TITULO_VISAO_GERAL, RESUMO_VISAO_GERAL),
                modulos);
    }

    /** {@code moduloId} 0 devolve a visão geral. */
    @Transactional(readOnly = true)
    public RevisaoDto conteudo(Long moduloId) {
        String titulo;
        String resumo;
        List<SecaoRevisao> secoes;
        if (moduloId == ID_VISAO_GERAL) {
            titulo = TITULO_VISAO_GERAL;
            resumo = RESUMO_VISAO_GERAL;
            secoes = secaoRepository.findByModuloIdIsNullOrderByOrdemAsc();
        } else {
            Modulo m = moduloRepository.findById(moduloId)
                    .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Módulo não encontrado."));
            titulo = m.getTitulo();
            resumo = m.getDescricao();
            secoes = secaoRepository.findByModuloIdOrderByOrdemAsc(moduloId);
        }

        List<Long> ids = secoes.stream().map(SecaoRevisao::getId).toList();
        List<BlocoRevisao> blocos = ids.isEmpty()
                ? List.of()
                : blocoRepository.findBySecaoIdInOrderBySecaoIdAscOrdemAsc(ids);

        List<SecaoRevisaoDto> secoesDto = secoes.stream()
                .map(s -> new SecaoRevisaoDto(
                        s.getCodigo(),
                        s.getTitulo(),
                        blocos.stream()
                                .filter(b -> b.getSecaoId().equals(s.getId()))
                                .map(b -> new BlocoRevisaoDto(
                                        b.getTipo(), b.getTitulo(), b.getTexto(), b.getCoefA(), b.getCoefB()))
                                .toList()))
                .toList();
        return new RevisaoDto(moduloId, titulo, resumo, secoesDto);
    }
}
