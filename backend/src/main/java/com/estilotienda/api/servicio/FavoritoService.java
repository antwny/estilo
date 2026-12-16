package com.estilotienda.api.servicio;

import com.estilotienda.api.dto.catalogo.FavoritosDto;
import com.estilotienda.api.dto.catalogo.ProductoResumenDto;
import com.estilotienda.api.dominio.Favorito;
import com.estilotienda.api.dominio.Usuario;
import com.estilotienda.api.error.RecursoNoEncontradoException;
import com.estilotienda.api.repositorio.FavoritoRepository;
import com.estilotienda.api.repositorio.ProductoRepository;
import com.estilotienda.api.repositorio.UsuarioRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
public class FavoritoService {

    private final FavoritoRepository favoritoRepository;
    private final ProductoRepository productoRepository;
    private final UsuarioRepository usuarioRepository;

    @Transactional(readOnly = true)
    public FavoritosDto obtener(Long usuarioId) {
        List<Favorito> favoritos = favoritoRepository.findByUsuarioIdOrderByFechaCreacionDesc(usuarioId);

        List<ProductoResumenDto> productos = favoritos.stream()
                .map(Favorito::getProducto)
                .filter(producto -> producto.isActivo())
                .map(ProductoResumenDto::desde)
                .toList();

        List<Long> ids = productos.stream().map(ProductoResumenDto::id).toList();
        return new FavoritosDto(ids, productos);
    }

    @Transactional
    public FavoritosDto alternar(Long usuarioId, Long productoId) {
        Optional<Favorito> existente = favoritoRepository.findByUsuarioIdAndProductoId(usuarioId, productoId);

        if (existente.isPresent()) {
            favoritoRepository.delete(existente.get());
        } else {
            var producto = productoRepository.findByIdAndActivoTrue(productoId)
                    .orElseThrow(() -> new RecursoNoEncontradoException("Producto no encontrado"));
            Usuario usuario = usuarioRepository.findById(usuarioId)
                    .orElseThrow(() -> new RecursoNoEncontradoException("Usuario no encontrado"));

            Favorito favorito = new Favorito();
            favorito.setUsuario(usuario);
            favorito.setProducto(producto);
            favoritoRepository.save(favorito);
        }

        return obtener(usuarioId);
    }

    @Transactional
    public FavoritosDto eliminar(Long usuarioId, Long productoId) {
        favoritoRepository.findByUsuarioIdAndProductoId(usuarioId, productoId)
                .ifPresent(favoritoRepository::delete);
        return obtener(usuarioId);
    }
}
