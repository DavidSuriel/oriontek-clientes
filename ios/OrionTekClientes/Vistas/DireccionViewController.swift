import UIKit

final class DireccionViewController: UIViewController {
    private let viewModel: FormularioDireccionViewModel
    private let alCancelar: () -> Void
    private let alGuardar: () -> Void

    private let scroll = UIScrollView()
    private let pila = UIStackView()
    private let indicador = UIActivityIndicatorView(style: .large)
    private let interruptor = UISwitch()
    private let campoCalle: CampoTextoView
    private let campoCiudad: CampoTextoView
    private let campoProvincia: CampoTextoView

    private var campos: [CampoTextoView] {
        [campoCalle, campoCiudad, campoProvincia]
    }

    init(
        viewModel: FormularioDireccionViewModel,
        alCancelar: @escaping () -> Void,
        alGuardar: @escaping () -> Void
    ) {
        self.viewModel = viewModel
        self.alCancelar = alCancelar
        self.alGuardar = alGuardar
        campoCalle = CampoTextoView(titulo: "Calle", texto: viewModel.calle)
        campoCiudad = CampoTextoView(titulo: "Ciudad", texto: viewModel.ciudad)
        campoProvincia = CampoTextoView(titulo: "Provincia", texto: viewModel.provincia)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("Esta pantalla solo se crea por código")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        configurarBarra()
        configurarCampos()
        configurarPrincipal()
        colocarVistas()
        NotificationCenter.default.addObserver(
            self, selector: #selector(mostrarCampoActivo),
            name: UIResponder.keyboardDidShowNotification, object: nil)
    }

    // MARK: - Vistas

    private func configurarBarra() {
        title = viewModel.titulo
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "Cancelar", style: .plain, target: self, action: #selector(cancelar))
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Guardar", style: .done, target: self, action: #selector(guardar))
    }

    private func configurarCampos() {
        pila.axis = .vertical
        pila.spacing = 16
        for vista in campos {
            vista.campo.delegate = self
            vista.campo.returnKeyType = vista === campoProvincia ? .done : .next
            pila.addArrangedSubview(vista)
        }
    }

    private func configurarPrincipal() {
        let etiqueta = UILabel()
        etiqueta.text = "Dirección principal"
        etiqueta.font = .preferredFont(forTextStyle: .body)
        etiqueta.adjustsFontForContentSizeCategory = true
        etiqueta.numberOfLines = 0
        etiqueta.isAccessibilityElement = false

        interruptor.isOn = viewModel.principal
        interruptor.isEnabled = !viewModel.principalBloqueada
        interruptor.onTintColor = UIColor(named: "AccentColor")
        interruptor.accessibilityLabel = "Dirección principal"
        interruptor.setContentHuggingPriority(.required, for: .horizontal)
        interruptor.setContentCompressionResistancePriority(.required, for: .horizontal)

        let fila = UIStackView(arrangedSubviews: [etiqueta, interruptor])
        fila.alignment = .center
        fila.spacing = 12
        pila.addArrangedSubview(fila)

        if viewModel.principalBloqueada {
            agregarNota(viewModel.notaPrincipal)
        }
    }

    private func agregarNota(_ texto: String) {
        let nota = UILabel()
        nota.text = texto
        nota.font = .preferredFont(forTextStyle: .footnote)
        nota.adjustsFontForContentSizeCategory = true
        nota.textColor = .secondaryLabel
        nota.numberOfLines = 0
        pila.addArrangedSubview(nota)
    }

    private func colocarVistas() {
        scroll.keyboardDismissMode = .interactive
        view.addSubview(scroll)
        scroll.addSubview(pila)
        view.addSubview(indicador)
        for vista in [scroll, pila, indicador] {
            vista.translatesAutoresizingMaskIntoConstraints = false
        }

        let contenido = scroll.contentLayoutGuide
        let marco = scroll.frameLayoutGuide
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            // Esta guía sube con el teclado, así que los campos nunca quedan debajo.
            scroll.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor),

            pila.topAnchor.constraint(equalTo: contenido.topAnchor, constant: 20),
            pila.bottomAnchor.constraint(equalTo: contenido.bottomAnchor, constant: -20),
            pila.leadingAnchor.constraint(equalTo: marco.leadingAnchor, constant: 20),
            pila.trailingAnchor.constraint(equalTo: marco.trailingAnchor, constant: -20),

            indicador.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            indicador.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    // MARK: - Acciones

    @objc private func cancelar() {
        alCancelar()
    }

    @objc private func guardar() {
        view.endEditing(true)
        copiarCampos()
        mostrarEnvio(true)
        Task {
            let guardado = await viewModel.guardar()
            mostrarEnvio(false)
            mostrarErrores()
            if guardado {
                alGuardar()
            }
        }
    }

    private func copiarCampos() {
        viewModel.calle = campoCalle.texto
        viewModel.ciudad = campoCiudad.texto
        viewModel.provincia = campoProvincia.texto
        viewModel.principal = interruptor.isOn
    }

    private func mostrarEnvio(_ enviando: Bool) {
        navigationItem.leftBarButtonItem?.isEnabled = !enviando
        navigationItem.rightBarButtonItem?.isEnabled = !enviando
        pila.isUserInteractionEnabled = !enviando
        if enviando {
            indicador.startAnimating()
        } else {
            indicador.stopAnimating()
        }
    }

    private func mostrarErrores() {
        campoCalle.mostrarError(viewModel.errorCalle)
        campoCiudad.mostrarError(viewModel.errorCiudad)
        campoProvincia.mostrarError(viewModel.errorProvincia)

        if let mensaje = viewModel.mensajeError {
            let alerta = UIAlertController(title: "No se pudo guardar", message: mensaje, preferredStyle: .alert)
            alerta.addAction(UIAlertAction(title: "Aceptar", style: .default))
            present(alerta, animated: true)
        }
    }

    @objc private func mostrarCampoActivo() {
        guard let activo = campos.first(where: { $0.campo.isFirstResponder }) else { return }
        scroll.scrollRectToVisible(activo.convert(activo.bounds, to: scroll), animated: true)
    }
}

extension DireccionViewController: UITextFieldDelegate {
    // Al pasar de un campo a otro el teclado ya está abierto y no vuelve a avisar.
    func textFieldDidBeginEditing(_ textField: UITextField) {
        mostrarCampoActivo()
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField === campoCalle.campo {
            campoCiudad.campo.becomeFirstResponder()
        } else if textField === campoCiudad.campo {
            campoProvincia.campo.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
        }
        return true
    }
}
