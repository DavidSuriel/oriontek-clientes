package com.josesanchez.clientes.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import com.josesanchez.clientes.entity.Cliente;

public interface ClienteRepository extends JpaRepository<Cliente, Long> {

}
