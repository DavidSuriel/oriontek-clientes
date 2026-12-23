package com.josesanchez.clientes.entity;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

import org.hibernate.annotations.CreationTimestamp;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;

@Entity
@Table(name = "clientes")
public class Cliente {

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Long id;

	@Column(nullable = false, length = 120)
	private String nombre;

	@Column(nullable = false, unique = true, length = 150)
	private String correo;

	@Column(length = 20)
	private String telefono;

	// Hibernate siempre envía este valor, así que el DEFAULT de la base no se aplicaría.
	@Column(nullable = false)
	private boolean activo = true;

	@CreationTimestamp
	@Column(name = "creado_en", nullable = false, updatable = false)
	private Instant creadoEn;

	@OneToMany(mappedBy = "cliente", cascade = CascadeType.ALL, orphanRemoval = true)
	private List<Direccion> direcciones = new ArrayList<>();

	protected Cliente() {
	}

	public Cliente(String nombre, String correo) {
		this.nombre = nombre;
		this.correo = correo;
	}

	// Direccion es la dueña de la relación: sin setCliente, cliente_id quedaría nulo.
	public void agregarDireccion(Direccion direccion) {
		direcciones.add(direccion);
		direccion.setCliente(this);
	}

	public void quitarDireccion(Direccion direccion) {
		direcciones.remove(direccion);
		direccion.setCliente(null);
	}

	public Long getId() {
		return id;
	}

	public String getNombre() {
		return nombre;
	}

	public void setNombre(String nombre) {
		this.nombre = nombre;
	}

	public String getCorreo() {
		return correo;
	}

	public void setCorreo(String correo) {
		this.correo = correo;
	}

	public String getTelefono() {
		return telefono;
	}

	public void setTelefono(String telefono) {
		this.telefono = telefono;
	}

	public boolean isActivo() {
		return activo;
	}

	public void setActivo(boolean activo) {
		this.activo = activo;
	}

	public Instant getCreadoEn() {
		return creadoEn;
	}

	public List<Direccion> getDirecciones() {
		return direcciones;
	}

}
