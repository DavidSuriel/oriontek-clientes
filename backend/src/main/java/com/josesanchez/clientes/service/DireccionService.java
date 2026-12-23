package com.josesanchez.clientes.service;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.josesanchez.clientes.dto.DireccionRequest;
import com.josesanchez.clientes.dto.DireccionResponse;
import com.josesanchez.clientes.entity.Cliente;
import com.josesanchez.clientes.entity.Direccion;
import com.josesanchez.clientes.exception.ClienteNoEncontradoException;
import com.josesanchez.clientes.exception.DireccionNoEncontradaException;
import com.josesanchez.clientes.repository.ClienteRepository;
import com.josesanchez.clientes.repository.DireccionRepository;

@Service
public class DireccionService {

	private final DireccionRepository direccionRepository;
	private final ClienteRepository clienteRepository;

	public DireccionService(DireccionRepository direccionRepository, ClienteRepository clienteRepository) {
		this.direccionRepository = direccionRepository;
		this.clienteRepository = clienteRepository;
	}

	@Transactional(readOnly = true)
	public List<DireccionResponse> listar(Long clienteId) {
		buscarCliente(clienteId);
		return direccionRepository.findByClienteIdOrderById(clienteId).stream()
				.map(DireccionResponse::desde)
				.toList();
	}

	@Transactional
	public DireccionResponse crear(Long clienteId, DireccionRequest datos) {
		Cliente cliente = buscarCliente(clienteId);
		Direccion direccion = new Direccion(datos.calle(), datos.ciudad(), datos.provincia());
		direccion.setCliente(cliente);
		if (pidePrincipal(datos) || !tienePrincipal(clienteId)) {
			marcarComoPrincipal(direccion);
		}
		return DireccionResponse.desde(direccionRepository.save(direccion));
	}

	@Transactional
	public DireccionResponse actualizar(Long clienteId, Long id, DireccionRequest datos) {
		buscarCliente(clienteId);
		Direccion direccion = buscarDireccion(clienteId, id);
		direccion.setCalle(datos.calle());
		direccion.setCiudad(datos.ciudad());
		direccion.setProvincia(datos.provincia());
		// Un principal=false se ignora: dejaría al cliente sin dirección principal.
		if (pidePrincipal(datos)) {
			marcarComoPrincipal(direccion);
		}
		return DireccionResponse.desde(direccion);
	}

	@Transactional
	public void borrar(Long clienteId, Long id) {
		buscarCliente(clienteId);
		Direccion direccion = buscarDireccion(clienteId, id);
		direccionRepository.delete(direccion);
		if (direccion.isPrincipal()) {
			direccionRepository.findFirstByClienteIdAndIdNotOrderById(clienteId, id)
					.ifPresent(this::marcarComoPrincipal);
		}
	}

	private void marcarComoPrincipal(Direccion direccion) {
		Long clienteId = direccion.getCliente().getId();
		direccionRepository.findByClienteIdAndPrincipalTrue(clienteId)
				.forEach(anterior -> anterior.setPrincipal(false));
		direccion.setPrincipal(true);
	}

	private boolean pidePrincipal(DireccionRequest datos) {
		return Boolean.TRUE.equals(datos.principal());
	}

	private boolean tienePrincipal(Long clienteId) {
		return !direccionRepository.findByClienteIdAndPrincipalTrue(clienteId).isEmpty();
	}

	private Cliente buscarCliente(Long clienteId) {
		return clienteRepository.findById(clienteId)
				.orElseThrow(() -> new ClienteNoEncontradoException(clienteId));
	}

	private Direccion buscarDireccion(Long clienteId, Long id) {
		return direccionRepository.findByIdAndClienteId(id, clienteId)
				.orElseThrow(() -> new DireccionNoEncontradaException(id, clienteId));
	}

}
