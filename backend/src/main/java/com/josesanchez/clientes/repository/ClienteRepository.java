package com.josesanchez.clientes.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;

import com.josesanchez.clientes.entity.Cliente;

public interface ClienteRepository extends JpaRepository<Cliente, Long> {

	List<Cliente> findByNombreContainingIgnoreCaseOrCorreoContainingIgnoreCase(
			String nombre, String correo, Sort orden);

	@EntityGraph(attributePaths = "direcciones")
	Optional<Cliente> findConDireccionesById(Long id);

	boolean existsByCorreoIgnoreCase(String correo);

	boolean existsByCorreoIgnoreCaseAndIdNot(String correo, Long id);

}
