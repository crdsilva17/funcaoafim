package br.com.rocha.funcaoafim.web;

import br.com.rocha.funcaoafim.service.ModuloService;
import br.com.rocha.funcaoafim.service.RespostaService;
import br.com.rocha.funcaoafim.web.dto.Dtos.ModuloResumoDto;
import br.com.rocha.funcaoafim.web.dto.Dtos.QuestaoDto;
import br.com.rocha.funcaoafim.web.dto.Dtos.RespostaRequest;
import br.com.rocha.funcaoafim.web.dto.Dtos.RespostaResultadoDto;
import jakarta.validation.Valid;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api")
public class ConteudoController {

    private final ModuloService moduloService;
    private final RespostaService respostaService;

    public ConteudoController(ModuloService moduloService, RespostaService respostaService) {
        this.moduloService = moduloService;
        this.respostaService = respostaService;
    }

    @GetMapping("/modulos")
    public List<ModuloResumoDto> modulos(@AuthenticationPrincipal Long usuarioId) {
        return moduloService.listar(usuarioId);
    }

    @GetMapping("/modulos/{moduloId}/questoes")
    public List<QuestaoDto> questoes(@AuthenticationPrincipal Long usuarioId, @PathVariable Long moduloId) {
        return moduloService.questoes(usuarioId, moduloId);
    }

    @PostMapping("/questoes/{questaoId}/responder")
    public RespostaResultadoDto responder(@AuthenticationPrincipal Long usuarioId,
                                          @PathVariable Long questaoId,
                                          @Valid @RequestBody RespostaRequest request) {
        return respostaService.responder(usuarioId, questaoId, request.resposta());
    }
}
