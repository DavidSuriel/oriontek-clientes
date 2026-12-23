package com.josesanchez.clientes.service;

import java.util.List;

import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.josesanchez.clientes.dto.ClienteDetalleResponse;
import com.josesanchez.clientes.dto.ClienteRequest;
import com.josesanchez.clientes.dto.ClienteResponse;
import com.josesanchez.clientes.dto.DireccionResponse;
import com.josesanchez.clientes.entity.Cliente;
import com.josesanchez.clientes.entity.Direccion;
import com.josesanchez.clientes.exception.ClienteNoEncontradoException;
import com.josesanchez.clientes.exception.CorreoRepetidoException;
import com.josesanchez.clientes.repository.ClienteRepository;

@Service
public class ClienteService {

	private static final Sort POR_NOMBRE = Sort.by("nombre");

	private final ClienteRepository clienteRepository;

	public ClienteService(ClienteRepository clienteRepository) {
		this.clienteRepository = clienteRepository;
	}

	@Transactional(readOnly = true)
	public List<ClienteResponse> listar(String buscar) {
		return buscarClientes(buscar).stream()
				.map(this::aResponse)
				.toList();
	}

	@Transactional(readOnly = true)
	public ClienteDetalleResponse obtener(Long id) {
		Cliente cliente = clienteRepository.findConDireccionesById(id)
				.orElseThrow(() -> new ClienteNoEncontradoException(id));
		return aDetalle(cliente);
	}

	@Transactional
	public ClienteResponse crear(ClienteRequest datos) {
		if (clienteRepository.existsByCorreoIgnoreCase(datos.correo())) {
			throw new CorreoRepetidoException(datos.correo());
		}
		Cliente cliente = new Cliente(datos.nombre(), datos.correo());
		copiarDatos(datos, cliente);
		return aResponse(clienteRepository.save(cliente));
	}

	@Transactional
	public ClienteResponse actualizar(Long id, ClienteRequest datos) {
		Cliente cliente = buscarPorId(id);
		if (clienteRepository.existsByCorreoIgnoreCaseAndIdNot(datos.correo(), id)) {
			throw new CorreoRepetidoException(datos.correo());
		}
		copiarDatos(datos, cliente);
		return aResponse(cliente);
	}

	@Transactional
	public void borrar(Long id) {
		clienteRepository.delete(buscarPorId(id));
	}

	private List<Cliente> buscarClientes(String buscar) {
		if (buscar == null || buscar.isBlank()) {
			return clienteRepository.findAll(POR_NOMBRE);
		}
		String texto = buscar.strip();
		return clienteRepository.findByNombreContainingIgnoreCaseOrCorreoContainingIgnoreCase(
				texto, texto, POR_NOMBRE);
	}

	private Cliente buscarPorId(Long id) {
		return clienteRepository.findById(id)
				.orElseThrow(() -> new ClienteNoEncontradoException(id));
	}

	private void copiarDatos(ClienteRequest datos, Cliente cliente) {
		cliente.setNombre(datos.nombre());
		cliente.setCorreo(datos.correo());
		cliente.setTelefono(datos.telefono());
		if (datos.activo() != null) {
			cliente.setActivo(datos.activo());
		}
	}

	private ClienteResponse aResponse(Cliente cliente) {
		return new ClienteResponse(
				cliente.getId(),
				cliente.getNombre(),
				cliente.getCorreo(),
				cliente.getTelefono(),
				cliente.isActivo(),
				cliente.getCreadoEn());
	}

	private ClienteDetalleResponse aDetalle(Cliente cliente) {
		return new ClienteDetalleResponse(
				cliente.getId(),
				cliente.getNombre(),
				cliente.getCorreo(),
				cliente.getTelefono(),
				cliente.isActivo(),
				cliente.getCreadoEn(),
				cliente.getDirecciones().stream().map(this::aDireccionResponse).toList());
	}

	private DireccionResponse aDireccionResponse(Direccion direccion) {
		return new DireccionResponse(
				direccion.getId(),
				direccion.getCalle(),
				direccion.getCiudad(),
				direccion.getProvincia(),
				direccion.isPrincipal());
	}

}
