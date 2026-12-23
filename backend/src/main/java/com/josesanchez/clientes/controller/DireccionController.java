package com.josesanchez.clientes.controller;

import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.josesanchez.clientes.dto.DireccionRequest;
import com.josesanchez.clientes.dto.DireccionResponse;
import com.josesanchez.clientes.service.DireccionService;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/clientes/{clienteId}/direcciones")
public class DireccionController {

	private final DireccionService direccionService;

	public DireccionController(DireccionService direccionService) {
		this.direccionService = direccionService;
	}

	@GetMapping
	public List<DireccionResponse> listar(@PathVariable Long clienteId) {
		return direccionService.listar(clienteId);
	}

	@PostMapping
	@ResponseStatus(HttpStatus.CREATED)
	public DireccionResponse crear(@PathVariable Long clienteId, @Valid @RequestBody DireccionRequest datos) {
		return direccionService.crear(clienteId, datos);
	}

	@PutMapping("/{id}")
	public DireccionResponse actualizar(@PathVariable Long clienteId, @PathVariable Long id,
			@Valid @RequestBody DireccionRequest datos) {
		return direccionService.actualizar(clienteId, id, datos);
	}

	@DeleteMapping("/{id}")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	public void borrar(@PathVariable Long clienteId, @PathVariable Long id) {
		direccionService.borrar(clienteId, id);
	}

}
