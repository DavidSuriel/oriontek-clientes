package com.josesanchez.clientes.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record DireccionRequest(

		@NotBlank(message = "La calle es obligatoria")
		@Size(max = 200, message = "La calle no puede pasar de 200 caracteres")
		String calle,

		@NotBlank(message = "La ciudad es obligatoria")
		@Size(max = 100, message = "La ciudad no puede pasar de 100 caracteres")
		String ciudad,

		@NotBlank(message = "La provincia es obligatoria")
		@Size(max = 100, message = "La provincia no puede pasar de 100 caracteres")
		String provincia,

		Boolean principal) {

	// Se limpia aquí para que la validación revise el mismo valor que se guarda.
	public DireccionRequest {
		calle = calle == null ? null : calle.strip();
		ciudad = ciudad == null ? null : ciudad.strip();
		provincia = provincia == null ? null : provincia.strip();
	}

}
