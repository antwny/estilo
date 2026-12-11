package com.estilotienda.api.repositorio;

import com.estilotienda.api.dominio.Rol;
import com.estilotienda.api.dominio.Usuario;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface UsuarioRepository extends JpaRepository<Usuario, Long> {

    Optional<Usuario> findByEmailIgnoreCase(String email);

    boolean existsByEmailIgnoreCase(String email);

    long countByRol(Rol rol);
}
