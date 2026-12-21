package br.com.rocha.funcaoafim.service;

import br.com.rocha.funcaoafim.domain.Usuario;
import br.com.rocha.funcaoafim.repository.UsuarioRepository;
import br.com.rocha.funcaoafim.security.JwtService;
import br.com.rocha.funcaoafim.web.dto.Dtos.AuthResponse;
import br.com.rocha.funcaoafim.web.dto.Dtos.LoginRequest;
import br.com.rocha.funcaoafim.web.dto.Dtos.RegistroRequest;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class AuthService {

    private final UsuarioRepository usuarioRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    public AuthService(UsuarioRepository usuarioRepository, PasswordEncoder passwordEncoder, JwtService jwtService) {
        this.usuarioRepository = usuarioRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
    }

    @Transactional
    public AuthResponse registrar(RegistroRequest request) {
        String email = normalizar(request.email());
        if (usuarioRepository.existsByEmail(email)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "E-mail já cadastrado.");
        }
        Usuario usuario = usuarioRepository.save(
                new Usuario(request.nome().trim(), email, passwordEncoder.encode(request.senha())));
        return resposta(usuario);
    }

    @Transactional(readOnly = true)
    public AuthResponse login(LoginRequest request) {
        Usuario usuario = usuarioRepository.findByEmail(normalizar(request.email()))
                .filter(u -> passwordEncoder.matches(request.senha(), u.getSenhaHash()))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "E-mail ou senha inválidos."));
        return resposta(usuario);
    }

    private AuthResponse resposta(Usuario usuario) {
        return new AuthResponse(jwtService.gerarToken(usuario), usuario.getNome(), usuario.getEmail());
    }

    private static String normalizar(String email) {
        return email.trim().toLowerCase();
    }
}
