package com.josesanchez.clientes.dto;

import java.time.Instant;
import java.util.List;

public record ClienteDetalleResponse(
		Long id,
		String nombre,
		String correo,
		String telefono,
		boolean activo,
		Instant creadoEn,
		List<DireccionResponse> direcciones) {

}
