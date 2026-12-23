package com.josesanchez.clientes.dto;

import java.time.Instant;

public record ClienteResponse(
		Long id,
		String nombre,
		String correo,
		String telefono,
		boolean activo,
		Instant creadoEn) {

}
