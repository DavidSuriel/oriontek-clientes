package com.josesanchez.clientes.controller;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.transaction.annotation.Transactional;

import com.jayway.jsonpath.JsonPath;
import com.josesanchez.clientes.entity.Cliente;
import com.josesanchez.clientes.repository.ClienteRepository;

// @Transactional hace rollback al final de cada test.
@SpringBootTest
@AutoConfigureMockMvc
@Transactional
class DireccionControllerTest {

	private static final String URL = "/api/clientes/{clienteId}/direcciones";

	@Autowired
	private MockMvc mockMvc;

	@Autowired
	private ClienteRepository clienteRepository;

	private Long clienteId;

	@BeforeEach
	void crearCliente() {
		clienteId = clienteRepository.save(new Cliente("Ana Prueba", "ana@direcciones.test")).getId();
	}

	@Test
	void laPrimeraDireccionQuedaComoPrincipal() throws Exception {
		crear("Calle 1", false)
				.andExpect(status().isCreated())
				.andExpect(jsonPath("$.id").isNumber())
				.andExpect(jsonPath("$.calle").value("Calle 1"))
				.andExpect(jsonPath("$.principal").value(true));
	}

	@Test
	void alMarcarOtraPrincipalLaAnteriorDejaDeSerlo() throws Exception {
		crear("Calle 1", false);
		Long segundaId = idDe(crear("Calle 2", false));

		mockMvc.perform(put(URL + "/{id}", clienteId, segundaId)
				.contentType(MediaType.APPLICATION_JSON)
				.content(json("Calle 2", true)))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.principal").value(true));

		mockMvc.perform(get(URL, clienteId))
				.andExpect(jsonPath("$.length()").value(2))
				.andExpect(jsonPath("$[0].principal").value(false))
				.andExpect(jsonPath("$[1].principal").value(true));
	}

	@Test
	void alBorrarLaPrincipalOtraPasaASerlo() throws Exception {
		Long primeraId = idDe(crear("Calle 1", false));
		crear("Calle 2", false);
		crear("Calle 3", false);

		mockMvc.perform(delete(URL + "/{id}", clienteId, primeraId))
				.andExpect(status().isNoContent());

		mockMvc.perform(get(URL, clienteId))
				.andExpect(jsonPath("$.length()").value(2))
				.andExpect(jsonPath("$[0].calle").value("Calle 2"))
				.andExpect(jsonPath("$[0].principal").value(true))
				.andExpect(jsonPath("$[1].principal").value(false));
	}

	@Test
	void devuelve404SiLaDireccionEsDeOtroCliente() throws Exception {
		Long direccionId = idDe(crear("Calle 1", false));
		Long otroClienteId = clienteRepository.save(new Cliente("Luis Prueba", "luis@direcciones.test")).getId();

		mockMvc.perform(delete(URL + "/{id}", otroClienteId, direccionId))
				.andExpect(status().isNotFound())
				.andExpect(jsonPath("$.detail").value(
						"El cliente " + otroClienteId + " no tiene una dirección con id " + direccionId));
	}

	private ResultActions crear(String calle, boolean principal) throws Exception {
		return mockMvc.perform(post(URL, clienteId)
				.contentType(MediaType.APPLICATION_JSON)
				.content(json(calle, principal)));
	}

	private String json(String calle, boolean principal) {
		return """
				{"calle": "%s", "ciudad": "Santiago", "provincia": "Santiago", "principal": %s}
				""".formatted(calle, principal);
	}

	private Long idDe(ResultActions respuesta) throws Exception {
		String json = respuesta.andReturn().getResponse().getContentAsString();
		return JsonPath.parse(json).read("$.id", Long.class);
	}

}
