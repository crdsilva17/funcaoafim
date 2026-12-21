package br.com.rocha.funcaoafim.web;

import br.com.rocha.funcaoafim.domain.Usuario;
import br.com.rocha.funcaoafim.repository.QuestaoRepository;
import br.com.rocha.funcaoafim.repository.TentativaRepository;
import br.com.rocha.funcaoafim.repository.UsuarioRepository;
import br.com.rocha.funcaoafim.service.ConquistaService;
import br.com.rocha.funcaoafim.service.Pontuacao;
import br.com.rocha.funcaoafim.web.dto.Dtos.ConquistaDto;
import br.com.rocha.funcaoafim.web.dto.Dtos.PerfilDto;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@RestController
@RequestMapping("/api/me")
public class PerfilController {

    private final UsuarioRepository usuarioRepository;
    private final TentativaRepository tentativaRepository;
    private final QuestaoRepository questaoRepository;
    private final ConquistaService conquistaService;

    public PerfilController(UsuarioRepository usuarioRepository,
                            TentativaRepository tentativaRepository,
                            QuestaoRepository questaoRepository,
                            ConquistaService conquistaService) {
        this.usuarioRepository = usuarioRepository;
        this.tentativaRepository = tentativaRepository;
        this.questaoRepository = questaoRepository;
        this.conquistaService = conquistaService;
    }

    @GetMapping
    public PerfilDto perfil(@AuthenticationPrincipal Long usuarioId) {
        Usuario u = usuarioRepository.findById(usuarioId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Usuário não encontrado."));
        return new PerfilDto(
                u.getNome(),
                u.getEmail(),
                u.getPontos(),
                Pontuacao.nivel(u.getPontos()),
                Pontuacao.pontosParaProximoNivel(u.getPontos()),
                tentativaRepository.contarAcertadas(usuarioId),
                questaoRepository.count());
    }

    @GetMapping("/conquistas")
    public List<ConquistaDto> conquistas(@AuthenticationPrincipal Long usuarioId) {
        return conquistaService.listar(usuarioId);
    }
}
