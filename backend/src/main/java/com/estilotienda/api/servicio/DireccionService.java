package com.estilotienda.api.servicio;

import com.estilotienda.api.dto.direccion.DireccionDto;
import com.estilotienda.api.dto.direccion.DireccionRequest;
import com.estilotienda.api.dominio.Direccion;
import com.estilotienda.api.dominio.Usuario;
import com.estilotienda.api.error.RecursoNoEncontradoException;
import com.estilotienda.api.repositorio.DireccionRepository;
import com.estilotienda.api.repositorio.UsuarioRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class DireccionService {

    private final DireccionRepository direccionRepository;
    private final UsuarioRepository usuarioRepository;

    @Transactional(readOnly = true)
    public List<DireccionDto> listar(Long usuarioId) {
        return direccionRepository.findByUsuarioIdOrderByPredeterminadaDescIdDesc(usuarioId).stream()
                .map(DireccionDto::desde)
                .toList();
    }

    @Transactional
    public DireccionDto crear(Long usuarioId, DireccionRequest solicitud) {
        Usuario usuario = usuarioRepository.findById(usuarioId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Usuario no encontrado"));

        boolean primeraDireccion = direccionRepository.countByUsuarioId(usuarioId) == 0;
        boolean seraPredeterminada = solicitud.predeterminada() || primeraDireccion;

        if (seraPredeterminada) {
            quitarPredeterminadas(usuarioId);
        }

        Direccion direccion = new Direccion();
        direccion.setUsuario(usuario);
        aplicarDatos(direccion, solicitud, seraPredeterminada);

        direccionRepository.save(direccion);
        return DireccionDto.desde(direccion);
    }

    @Transactional
    public DireccionDto actualizar(Long usuarioId, Long id, DireccionRequest solicitud) {
        Direccion direccion = direccionRepository.findByIdAndUsuarioId(id, usuarioId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Dirección no encontrada"));

        if (solicitud.predeterminada() && !direccion.isPredeterminada()) {
            quitarPredeterminadas(usuarioId);
        }

        boolean seraPredeterminada = solicitud.predeterminada() || direccion.isPredeterminada();
        aplicarDatos(direccion, solicitud, seraPredeterminada);

        return DireccionDto.desde(direccion);
    }

    @Transactional
    public void eliminar(Long usuarioId, Long id) {
        Direccion direccion = direccionRepository.findByIdAndUsuarioId(id, usuarioId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Dirección no encontrada"));

        boolean eraPredeterminada = direccion.isPredeterminada();
        direccionRepository.delete(direccion);
        direccionRepository.flush();

        if (eraPredeterminada) {
            List<Direccion> restantes = direccionRepository.findByUsuarioIdOrderByPredeterminadaDescIdDesc(usuarioId);
            if (!restantes.isEmpty()) {
                restantes.getFirst().setPredeterminada(true);
            }
        }
    }

    private void aplicarDatos(Direccion direccion, DireccionRequest solicitud, boolean predeterminada) {
        direccion.setAlias(solicitud.alias().trim());
        direccion.setDestinatario(solicitud.destinatario().trim());
        direccion.setTelefono(solicitud.telefono().trim());
        direccion.setCalle(solicitud.calle().trim());
        direccion.setNumero(solicitud.numero().trim());
        direccion.setPisoDepartamento(solicitud.pisoDepartamento() == null || solicitud.pisoDepartamento().isBlank()
                ? null
                : solicitud.pisoDepartamento().trim());
        direccion.setCiudad(solicitud.ciudad().trim());
        direccion.setProvincia(solicitud.provincia().trim());
        direccion.setCodigoPostal(solicitud.codigoPostal().trim());
        direccion.setPais(solicitud.pais().trim());
        direccion.setPredeterminada(predeterminada);
    }

    private void quitarPredeterminadas(Long usuarioId) {
        for (Direccion existente : direccionRepository.findByUsuarioIdOrderByPredeterminadaDescIdDesc(usuarioId)) {
            if (existente.isPredeterminada()) {
                existente.setPredeterminada(false);
            }
        }
    }
}
