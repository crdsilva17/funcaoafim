package br.com.rocha.funcaoafim.web;

import br.com.rocha.funcaoafim.service.RevisaoService;
import br.com.rocha.funcaoafim.web.dto.Dtos.RevisaoDto;
import br.com.rocha.funcaoafim.web.dto.Dtos.RevisaoIndiceDto;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/revisao")
public class RevisaoController {

    private final RevisaoService revisaoService;

    public RevisaoController(RevisaoService revisaoService) {
        this.revisaoService = revisaoService;
    }

    /** Visão geral + um resumo por módulo. */
    @GetMapping
    public RevisaoIndiceDto indice() {
        return revisaoService.indice();
    }

    /** Conteúdo de um módulo; o id 0 é a visão geral. */
    @GetMapping("/{moduloId}")
    public RevisaoDto conteudo(@PathVariable Long moduloId) {
        return revisaoService.conteudo(moduloId);
    }
}
