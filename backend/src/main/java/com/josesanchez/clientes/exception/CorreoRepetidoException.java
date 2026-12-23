package com.josesanchez.clientes.exception;

public class CorreoRepetidoException extends RuntimeException {

	public CorreoRepetidoException(String correo) {
		super("Ya existe un cliente con el correo " + correo);
	}

}
