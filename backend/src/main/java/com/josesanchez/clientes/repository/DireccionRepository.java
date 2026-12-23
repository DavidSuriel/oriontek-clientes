package com.josesanchez.clientes.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import com.josesanchez.clientes.entity.Direccion;

public interface DireccionRepository extends JpaRepository<Direccion, Long> {

	List<Direccion> findByClienteIdOrderById(Long clienteId);

	Optional<Direccion> findByIdAndClienteId(Long id, Long clienteId);

	List<Direccion> findByClienteIdAndPrincipalTrue(Long clienteId);

	Optional<Direccion> findFirstByClienteIdAndIdNotOrderById(Long clienteId, Long id);

}
