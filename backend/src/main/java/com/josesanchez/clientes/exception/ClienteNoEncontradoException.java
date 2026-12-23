package com.josesanchez.clientes.exception;

public class ClienteNoEncontradoException extends RuntimeException {

	public ClienteNoEncontradoException(Long id) {
		super("No existe un cliente con id " + id);
	}

}
