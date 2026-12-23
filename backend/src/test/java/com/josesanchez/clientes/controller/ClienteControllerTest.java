package com.josesanchez.clientes.controller;

import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasItems;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.transaction.annotation.Transactional;

// @Transactional hace rollback al final de cada test.
@SpringBootTest
@AutoConfigureMockMvc
@Transactional
class ClienteControllerTest {

	private static final String URL = "/api/clientes";

	@Autowired
	private MockMvc mockMvc;

	@Test
	void creaUnCliente() throws Exception {
		crear("Ana Prueba", "ana@crud.test")
				.andExpect(status().isCreated())
				.andExpect(header().exists("Location"))
				.andExpect(jsonPath("$.id").isNumber())
				.andExpect(jsonPath("$.correo").value("ana@crud.test"))
				.andExpect(jsonPath("$.activo").value(true));
	}

	@Test
	void listaLosClientes() throws Exception {
		crear("Ana Prueba", "ana@crud.test");
		crear("Luis Prueba", "luis@crud.test");

		mockMvc.perform(get(URL))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$[*].correo", hasItems("ana@crud.test", "luis@crud.test")));
	}

	@Test
	void buscaPorNombreOCorreo() throws Exception {
		crear("Ana Zzqprueba", "ana@crud.test");
		crear("Luis Prueba", "luis@zzqprueba.test");
		crear("Eva Prueba", "eva@crud.test");

		mockMvc.perform(get(URL).param("buscar", "ZZQprueba"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.length()").value(2))
				.andExpect(jsonPath("$[*].correo", hasItem("ana@crud.test")))
				.andExpect(jsonPath("$[*].correo", hasItem("luis@zzqprueba.test")));
	}

	@Test
	void devuelve400SiElCorreoEsInvalido() throws Exception {
		crear("Ana Prueba", "correo-invalido")
				.andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.errores.correo").value("El correo no es válido"));
	}

	@Test
	void devuelve404SiElClienteNoExiste() throws Exception {
		mockMvc.perform(get(URL + "/{id}", Long.MAX_VALUE))
				.andExpect(status().isNotFound())
				.andExpect(jsonPath("$.detail").value("No existe un cliente con id " + Long.MAX_VALUE));
	}

	@Test
	void devuelve409SiElCorreoEstaRepetido() throws Exception {
		crear("Ana Prueba", "ana@crud.test");

		crear("Otra Ana", "ANA@crud.test")
				.andExpect(status().isConflict())
				.andExpect(jsonPath("$.detail").value("Ya existe un cliente con el correo ana@crud.test"));
	}

	private ResultActions crear(String nombre, String correo) throws Exception {
		String json = """
				{"nombre": "%s", "correo": "%s"}
				""".formatted(nombre, correo);
		return mockMvc.perform(post(URL).contentType(MediaType.APPLICATION_JSON).content(json));
	}

}
