package com.josesanchez.clientes.exception;

public class DireccionNoEncontradaException extends RuntimeException {

	public DireccionNoEncontradaException(Long id, Long clienteId) {
		super("El cliente " + clienteId + " no tiene una dirección con id " + id);
	}

}
