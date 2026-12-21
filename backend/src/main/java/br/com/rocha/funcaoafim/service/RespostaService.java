package br.com.rocha.funcaoafim.service;

import br.com.rocha.funcaoafim.domain.FeedbackErro;
import br.com.rocha.funcaoafim.domain.Questao;
import br.com.rocha.funcaoafim.domain.Tentativa;
import br.com.rocha.funcaoafim.domain.Usuario;
import br.com.rocha.funcaoafim.repository.FeedbackErroRepository;
import br.com.rocha.funcaoafim.repository.QuestaoRepository;
import br.com.rocha.funcaoafim.repository.TentativaRepository;
import br.com.rocha.funcaoafim.repository.UsuarioRepository;
import br.com.rocha.funcaoafim.web.dto.Dtos.ConquistaDto;
import br.com.rocha.funcaoafim.web.dto.Dtos.ModuloResumoDto;
import br.com.rocha.funcaoafim.web.dto.Dtos.RespostaResultadoDto;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;

@Service
public class RespostaService {

    private static final String FEEDBACK_GENERICO =
            "Ainda não foi desta vez. Releia o enunciado e tente novamente.";

    private final QuestaoRepository questaoRepository;
    private final TentativaRepository tentativaRepository;
    private final UsuarioRepository usuarioRepository;
    private final FeedbackErroRepository feedbackErroRepository;
    private final ModuloService moduloService;
    private final ConquistaService conquistaService;

    public RespostaService(QuestaoRepository questaoRepository,
                           TentativaRepository tentativaRepository,
                           UsuarioRepository usuarioRepository,
                           FeedbackErroRepository feedbackErroRepository,
                           ModuloService moduloService,
                           ConquistaService conquistaService) {
        this.questaoRepository = questaoRepository;
        this.tentativaRepository = tentativaRepository;
        this.usuarioRepository = usuarioRepository;
        this.feedbackErroRepository = feedbackErroRepository;
        this.moduloService = moduloService;
        this.conquistaService = conquistaService;
    }

    @Transactional
    public RespostaResultadoDto responder(Long usuarioId, Long questaoId, String resposta) {
        Usuario usuario = usuarioRepository.findById(usuarioId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Usuário não encontrado."));
        Questao questao = questaoRepository.findById(questaoId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Questão não encontrada."));

        ModuloResumoDto modulo = moduloService.buscarResumo(usuarioId, questao.getModuloId());
        if (!modulo.desbloqueado()) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Este módulo ainda está bloqueado.");
        }
        if (!Correcao.formatoValido(questao.getTipo(), resposta)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, mensagemFormato(questao));
        }

        String respostaLimpa = resposta.trim();
        boolean acertou = Correcao.equivalentes(questao.getTipo(), questao.getGabarito(), respostaLimpa);
        boolean primeiraTentativa = !tentativaRepository.existsByUsuarioIdAndQuestaoId(usuarioId, questaoId);
        boolean jaAcertouAntes = tentativaRepository.existsByUsuarioIdAndQuestaoIdAndAcertouTrue(usuarioId, questaoId);

        int pontosGanhos = Pontuacao.calcular(questao.getPontos(), acertou, primeiraTentativa, jaAcertouAntes);
        int nivelAnterior = Pontuacao.nivel(usuario.getPontos());

        tentativaRepository.save(new Tentativa(usuarioId, questaoId, respostaLimpa, acertou, pontosGanhos));
        usuario.adicionarPontos(pontosGanhos);
        usuarioRepository.save(usuario);

        List<ConquistaDto> novasConquistas = conquistaService.avaliarNovas(usuario);
        ModuloResumoDto moduloAtual = moduloService.buscarResumo(usuarioId, questao.getModuloId());
        int nivelAtual = Pontuacao.nivel(usuario.getPontos());

        return new RespostaResultadoDto(
                acertou,
                acertou ? "Correto!" : mensagemParaErro(questao, respostaLimpa),
                acertou ? questao.getExplicacao() : null,
                pontosGanhos,
                usuario.getPontos(),
                nivelAtual,
                nivelAtual > nivelAnterior,
                moduloAtual.percentual(),
                moduloAtual.percentual() == 100,
                novasConquistas);
    }

    private String mensagemParaErro(Questao questao, String resposta) {
        return feedbackErroRepository.findByQuestaoId(questao.getId()).stream()
                .filter(f -> Correcao.equivalentes(questao.getTipo(), f.getResposta(), resposta))
                .map(FeedbackErro::getMensagem)
                .findFirst()
                .orElse(FEEDBACK_GENERICO);
    }

    private static String mensagemFormato(Questao questao) {
        return switch (questao.getTipo()) {
            case MULTIPLA_ESCOLHA -> "Escolha uma das alternativas.";
            case NUMERICA -> "Informe apenas um número (ex.: 3, -2,5 ou 1/2).";
            case RETA -> "Informe os coeficientes no formato a;b (ex.: 2;1).";
        };
    }
}
