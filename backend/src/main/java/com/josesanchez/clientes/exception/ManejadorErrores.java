package com.josesanchez.clientes.exception;

import java.util.LinkedHashMap;
import java.util.Map;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ProblemDetail;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;

@RestControllerAdvice
public class ManejadorErrores {

	@ExceptionHandler(MethodArgumentNotValidException.class)
	public ProblemDetail datosInvalidos(MethodArgumentNotValidException ex) {
		Map<String, String> errores = new LinkedHashMap<>();
		for (FieldError error : ex.getBindingResult().getFieldErrors()) {
			errores.putIfAbsent(error.getField(), error.getDefaultMessage());
		}
		ProblemDetail problema = crearProblema(HttpStatus.BAD_REQUEST, "Hay datos inválidos");
		problema.setProperty("errores", errores);
		return problema;
	}

	@ExceptionHandler(HttpMessageNotReadableException.class)
	public ProblemDetail jsonInvalido(HttpMessageNotReadableException ex) {
		return crearProblema(HttpStatus.BAD_REQUEST, "El cuerpo de la petición falta o no es un JSON válido");
	}

	@ExceptionHandler(MethodArgumentTypeMismatchException.class)
	public ProblemDetail parametroInvalido(MethodArgumentTypeMismatchException ex) {
		return crearProblema(HttpStatus.BAD_REQUEST, "El valor de '" + ex.getName() + "' no es válido");
	}

	@ExceptionHandler(ClienteNoEncontradoException.class)
	public ProblemDetail clienteNoEncontrado(ClienteNoEncontradoException ex) {
		return crearProblema(HttpStatus.NOT_FOUND, ex.getMessage());
	}

	@ExceptionHandler(DireccionNoEncontradaException.class)
	public ProblemDetail direccionNoEncontrada(DireccionNoEncontradaException ex) {
		return crearProblema(HttpStatus.NOT_FOUND, ex.getMessage());
	}

	@ExceptionHandler(CorreoRepetidoException.class)
	public ProblemDetail correoRepetido(CorreoRepetidoException ex) {
		return crearProblema(HttpStatus.CONFLICT, ex.getMessage());
	}

	// Dos peticiones simultáneas pueden pasar la revisión del service; el UNIQUE rechaza la segunda.
	@ExceptionHandler(DataIntegrityViolationException.class)
	public ProblemDetail conflictoEnLaBase(DataIntegrityViolationException ex) {
		return crearProblema(HttpStatus.CONFLICT, "Los datos entran en conflicto con otro registro, revisa el correo");
	}

	private ProblemDetail crearProblema(HttpStatus estado, String mensaje) {
		return ProblemDetail.forStatusAndDetail(estado, mensaje);
	}

}
