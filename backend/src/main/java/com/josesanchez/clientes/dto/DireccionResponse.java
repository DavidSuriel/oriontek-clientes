package com.josesanchez.clientes.dto;

import com.josesanchez.clientes.entity.Direccion;

public record DireccionResponse(
		Long id,
		String calle,
		String ciudad,
		String provincia,
		boolean principal) {

	public static DireccionResponse desde(Direccion direccion) {
		return new DireccionResponse(
				direccion.getId(),
				direccion.getCalle(),
				direccion.getCiudad(),
				direccion.getProvincia(),
				direccion.isPrincipal());
	}

}
