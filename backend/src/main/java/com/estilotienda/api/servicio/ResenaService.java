package com.estilotienda.api.servicio;

import com.estilotienda.api.dto.catalogo.CrearResenaRequest;
import com.estilotienda.api.dto.catalogo.ResenaDto;
import com.estilotienda.api.dominio.Producto;
import com.estilotienda.api.dominio.Resena;
import com.estilotienda.api.dominio.Usuario;
import com.estilotienda.api.error.RecursoNoEncontradoException;
import com.estilotienda.api.error.ReglaNegocioException;
import com.estilotienda.api.repositorio.ProductoRepository;
import com.estilotienda.api.repositorio.ResenaRepository;
import com.estilotienda.api.repositorio.UsuarioRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.List;

@Service
@RequiredArgsConstructor
public class ResenaService {

    private final ResenaRepository resenaRepository;
    private final ProductoRepository productoRepository;
    private final UsuarioRepository usuarioRepository;

    @Transactional(readOnly = true)
    public List<ResenaDto> listar(Long productoId) {
        if (!productoRepository.existsById(productoId)) {
            throw new RecursoNoEncontradoException("Producto no encontrado");
        }

        return resenaRepository.findByProductoIdOrderByFechaCreacionDesc(productoId).stream()
                .map(ResenaDto::desde)
                .toList();
    }

    @Transactional
    public ResenaDto crear(Long usuarioId, Long productoId, CrearResenaRequest solicitud) {
        Producto producto = productoRepository.findByIdAndActivoTrue(productoId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Producto no encontrado"));

        if (resenaRepository.existsByProductoIdAndUsuarioId(productoId, usuarioId)) {
            throw new ReglaNegocioException("Ya publicaste una reseña para este producto");
        }

        Usuario usuario = usuarioRepository.findById(usuarioId)
                .orElseThrow(() -> new RecursoNoEncontradoException("Usuario no encontrado"));

        Resena resena = new Resena();
        resena.setProducto(producto);
        resena.setUsuario(usuario);
        resena.setCalificacion(solicitud.calificacion());
        resena.setComentario(solicitud.comentario() == null || solicitud.comentario().isBlank()
                ? null
                : solicitud.comentario().trim());

        resenaRepository.save(resena);
        recalcularCalificacion(producto);

        return ResenaDto.desde(resena);
    }

    private void recalcularCalificacion(Producto producto) {
        Double promedio = resenaRepository.promedioPorProducto(producto.getId());
        long total = resenaRepository.countByProductoId(producto.getId());

        producto.setCalificacionPromedio(promedio == null
                ? BigDecimal.ZERO
                : BigDecimal.valueOf(promedio).setScale(2, RoundingMode.HALF_UP));
        producto.setTotalResenas((int) total);
    }
}
