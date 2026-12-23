package com.josesanchez.clientes.repository;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.boot.jdbc.test.autoconfigure.AutoConfigureTestDatabase;
import org.springframework.boot.jpa.test.autoconfigure.TestEntityManager;

import com.josesanchez.clientes.entity.Cliente;
import com.josesanchez.clientes.entity.Direccion;

// Usa PostgreSQL real: por defecto @DataJpaTest busca una base en memoria.
@DataJpaTest
@AutoConfigureTestDatabase(replace = AutoConfigureTestDatabase.Replace.NONE)
class ClienteRepositoryTest {

	@Autowired
	private ClienteRepository clienteRepository;

	@Autowired
	private DireccionRepository direccionRepository;

	@Autowired
	private TestEntityManager entityManager;

	@Test
	void alBorrarClienteSeBorranSusDirecciones() {
		Direccion casa = new Direccion("Calle 1", "Santo Domingo", "Distrito Nacional");
		Direccion oficina = new Direccion("Calle 2", "Santiago", "Santiago");
		Cliente cliente = new Cliente("Cliente de prueba", "borrado-cascada@prueba.test");
		cliente.agregarDireccion(casa);
		cliente.agregarDireccion(oficina);
		clienteRepository.save(cliente);
		sincronizarConLaBase();

		assertThat(direccionRepository.existsById(casa.getId())).isTrue();
		assertThat(direccionRepository.existsById(oficina.getId())).isTrue();

		clienteRepository.deleteById(cliente.getId());
		sincronizarConLaBase();

		assertThat(clienteRepository.existsById(cliente.getId())).isFalse();
		assertThat(direccionRepository.existsById(casa.getId())).isFalse();
		assertThat(direccionRepository.existsById(oficina.getId())).isFalse();
	}

	// Sin esto, Hibernate podría responder desde memoria sin ejecutar el SQL.
	private void sincronizarConLaBase() {
		entityManager.flush();
		entityManager.clear();
	}

}
