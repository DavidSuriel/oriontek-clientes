package com.josesanchez.clientes.dto;

import java.util.Locale;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record ClienteRequest(

		@NotBlank(message = "El nombre es obligatorio")
		@Size(max = 120, message = "El nombre no puede pasar de 120 caracteres")
		String nombre,

		@NotBlank(message = "El correo es obligatorio")
		@Email(message = "El correo no es válido")
		@Size(max = 150, message = "El correo no puede pasar de 150 caracteres")
		String correo,

		@Size(max = 20, message = "El teléfono no puede pasar de 20 caracteres")
		String telefono,

		Boolean activo) {

	// Se limpia aquí para que la validación revise el mismo valor que se guarda.
	// El correo va en minúsculas porque el UNIQUE de la base distingue mayúsculas.
	public ClienteRequest {
		nombre = nombre == null ? null : nombre.strip();
		correo = correo == null ? null : correo.strip().toLowerCase(Locale.ROOT);
	}

}
