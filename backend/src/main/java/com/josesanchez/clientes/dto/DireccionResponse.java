package com.josesanchez.clientes.dto;

public record DireccionResponse(
		Long id,
		String calle,
		String ciudad,
		String provincia,
		boolean principal) {

}
