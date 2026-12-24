import UIKit

// Título, campo de texto y mensaje de error, uno debajo del otro.
final class CampoTextoView: UIStackView {
    let campo = UITextField()
    private let etiquetaTitulo = UILabel()
    private let etiquetaError = UILabel()

    var texto: String {
        campo.text ?? ""
    }

    init(titulo: String, texto: String) {
        super.init(frame: .zero)
        axis = .vertical
        spacing = 4
        configurarTitulo(titulo)
        configurarCampo(titulo: titulo, texto: texto)
        configurarError()
    }

    required init(coder: NSCoder) {
        fatalError("Esta vista solo se crea por código")
    }

    func mostrarError(_ mensaje: String?) {
        etiquetaError.text = mensaje
        etiquetaError.isHidden = mensaje == nil
    }

    private func configurarTitulo(_ titulo: String) {
        etiquetaTitulo.text = titulo
        etiquetaTitulo.font = .preferredFont(forTextStyle: .caption1)
        etiquetaTitulo.adjustsFontForContentSizeCategory = true
        etiquetaTitulo.textColor = .secondaryLabel
        etiquetaTitulo.isAccessibilityElement = false
        addArrangedSubview(etiquetaTitulo)
    }

    private func configurarCampo(titulo: String, texto: String) {
        campo.text = texto
        campo.placeholder = "Obligatorio"
        campo.accessibilityLabel = titulo
        campo.font = .preferredFont(forTextStyle: .body)
        campo.adjustsFontForContentSizeCategory = true
        campo.borderStyle = .roundedRect
        campo.autocapitalizationType = .words
        campo.autocorrectionType = .no
        campo.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true
        addArrangedSubview(campo)
    }

    private func configurarError() {
        etiquetaError.font = .preferredFont(forTextStyle: .caption1)
        etiquetaError.adjustsFontForContentSizeCategory = true
        etiquetaError.textColor = .systemRed
        etiquetaError.numberOfLines = 0
        etiquetaError.isHidden = true
        addArrangedSubview(etiquetaError)
    }
}
