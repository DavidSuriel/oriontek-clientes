package com.josesanchez.clientes.controller;

import java.net.URI;
import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.josesanchez.clientes.dto.ClienteDetalleResponse;
import com.josesanchez.clientes.dto.ClienteRequest;
import com.josesanchez.clientes.dto.ClienteResponse;
import com.josesanchez.clientes.service.ClienteService;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/clientes")
public class ClienteController {

	private final ClienteService clienteService;

	public ClienteController(ClienteService clienteService) {
		this.clienteService = clienteService;
	}

	@GetMapping
	public List<ClienteResponse> listar(@RequestParam(required = false) String buscar) {
		return clienteService.listar(buscar);
	}

	@GetMapping("/{id}")
	public ClienteDetalleResponse obtener(@PathVariable Long id) {
		return clienteService.obtener(id);
	}

	@PostMapping
	public ResponseEntity<ClienteResponse> crear(@Valid @RequestBody ClienteRequest datos) {
		ClienteResponse creado = clienteService.crear(datos);
		return ResponseEntity.created(URI.create("/api/clientes/" + creado.id())).body(creado);
	}

	@PutMapping("/{id}")
	public ClienteResponse actualizar(@PathVariable Long id, @Valid @RequestBody ClienteRequest datos) {
		return clienteService.actualizar(id, datos);
	}

	@DeleteMapping("/{id}")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	public void borrar(@PathVariable Long id) {
		clienteService.borrar(id);
	}

}
