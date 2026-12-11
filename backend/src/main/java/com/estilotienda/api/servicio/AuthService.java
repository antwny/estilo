package com.estilotienda.api.servicio;

import com.estilotienda.api.dto.auth.ActualizarPerfilRequest;
import com.estilotienda.api.dto.auth.AuthResponse;
import com.estilotienda.api.dto.auth.CambiarContrasenaRequest;
import com.estilotienda.api.dto.auth.LoginRequest;
import com.estilotienda.api.dto.auth.RegistroRequest;
import com.estilotienda.api.dto.auth.UsuarioDto;
import com.estilotienda.api.dominio.Rol;
import com.estilotienda.api.dominio.Usuario;
import com.estilotienda.api.error.RecursoNoEncontradoException;
import com.estilotienda.api.error.ReglaNegocioException;
import com.estilotienda.api.repositorio.UsuarioRepository;
import com.estilotienda.api.security.JwtService;
import com.estilotienda.api.security.UsuarioPrincipal;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UsuarioRepository usuarioRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;
    private final JwtService jwtService;

    @Transactional
    public AuthResponse registrar(RegistroRequest solicitud) {
        String email = normalizarEmail(solicitud.email());

        if (usuarioRepository.existsByEmailIgnoreCase(email)) {
            throw new ReglaNegocioException("Ya existe una cuenta con ese correo electrónico");
        }

        Usuario usuario = new Usuario();
        usuario.setNombre(solicitud.nombre().trim());
        usuario.setApellido(solicitud.apellido().trim());
        usuario.setEmail(email);
        usuario.setContrasenaHash(passwordEncoder.encode(solicitud.contrasena()));
        usuario.setRol(Rol.USUARIO);
        usuario.setActivo(true);

        usuarioRepository.save(usuario);
        return generarRespuesta(usuario);
    }

    public AuthResponse login(LoginRequest solicitud) {
        Authentication autenticacion = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(
                        normalizarEmail(solicitud.email()),
                        solicitud.contrasena()
                )
        );

        UsuarioPrincipal principal = (UsuarioPrincipal) autenticacion.getPrincipal();
        Usuario usuario = usuarioRepository.findById(principal.getId())
                .orElseThrow(() -> new RecursoNoEncontradoException("Usuario no encontrado"));

        return generarRespuesta(usuario);
    }

    @Transactional(readOnly = true)
    public UsuarioDto perfil(Long usuarioId) {
        return UsuarioDto.desde(obtenerUsuario(usuarioId));
    }

    @Transactional
    public UsuarioDto actualizarPerfil(Long usuarioId, ActualizarPerfilRequest solicitud) {
        Usuario usuario = obtenerUsuario(usuarioId);
        usuario.setNombre(solicitud.nombre().trim());
        usuario.setApellido(solicitud.apellido().trim());
        usuario.setTelefono(solicitud.telefono() == null || solicitud.telefono().isBlank()
                ? null
                : solicitud.telefono().trim());
        return UsuarioDto.desde(usuario);
    }

    @Transactional
    public void cambiarContrasena(Long usuarioId, CambiarContrasenaRequest solicitud) {
        Usuario usuario = obtenerUsuario(usuarioId);

        if (!passwordEncoder.matches(solicitud.contrasenaActual(), usuario.getContrasenaHash())) {
            throw new ReglaNegocioException("La contraseña actual no es correcta");
        }
        if (passwordEncoder.matches(solicitud.contrasenaNueva(), usuario.getContrasenaHash())) {
            throw new ReglaNegocioException("La nueva contraseña debe ser diferente a la actual");
        }

        usuario.setContrasenaHash(passwordEncoder.encode(solicitud.contrasenaNueva()));
    }

    private Usuario obtenerUsuario(Long usuarioId) {
        return usuarioRepository.findById(usuarioId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Usuario no encontrado"));
    }

    private AuthResponse generarRespuesta(Usuario usuario) {
        String token = jwtService.generarToken(usuario);
        return new AuthResponse(
                token,
                "Bearer",
                jwtService.expiracionEnSegundos(),
                UsuarioDto.desde(usuario)
        );
    }

    private String normalizarEmail(String email) {
        return email == null ? "" : email.trim().toLowerCase();
    }
}
