package com.josesanchez.clientes.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import com.josesanchez.clientes.entity.Direccion;

public interface DireccionRepository extends JpaRepository<Direccion, Long> {

}
