import UIKit

struct LoginUI {

    let scrollView = UIScrollView()
    let contentView = UIView()

    let logoImageView: UIImageView = {
        let imageView = UIImageView(
            image: UIImage(systemName: "cloud.sun.fill")
        )

        imageView.tintColor = .white
        imageView.contentMode = .scaleAspectFit

        return imageView
    }()

    let appTitleLabel: UILabel = {
        let label = UILabel()

        label.text = "ClimaPerú"
        label.textColor = .white
        label.font = .systemFont(
            ofSize: 32,
            weight: .bold
        )

        label.textAlignment = .center

        return label
    }()

    let appSubtitleLabel: UILabel = {
        let label = UILabel()

        label.text = "Tu clima, en cualquier lugar"
        label.textColor = UIColor.white.withAlphaComponent(0.85)
        label.font = .systemFont(
            ofSize: 15,
            weight: .regular
        )

        label.textAlignment = .center

        return label
    }()

    let cardView: UIView = {
        let view = UIView()

        view.backgroundColor = .systemBackground
        view.layer.cornerRadius = 28

        view.layer.maskedCorners = [
            .layerMinXMinYCorner,
            .layerMaxXMinYCorner
        ]

        return view
    }()

    let loginTitleLabel = makeFieldTitle(
        "Iniciar sesión",
        size: 27
    )

    let loginSubtitleLabel: UILabel = {
        let label = UILabel()

        label.text = "Ingresa tus credenciales para continuar"
        label.font = .systemFont(ofSize: 15)
        label.textColor = .secondaryLabel

        return label
    }()

    let emailTitleLabel =
        makeFieldTitle("Correo")

    let passwordTitleLabel =
        makeFieldTitle("Contraseña")

    let emailTextField: UITextField = {
        let field = UITextField()

        field.placeholder = "Ingrese su correo"
        field.keyboardType = .emailAddress
        field.autocapitalizationType = .none
        field.autocorrectionType = .no
        field.textContentType = .username

        return styleTextField(
            field,
            systemImage: "envelope"
        )
    }()

    let passwordTextField: UITextField = {
        let field = UITextField()

        field.placeholder = "Ingrese su contraseña"
        field.isSecureTextEntry = true
        field.textContentType = .password

        return styleTextField(
            field,
            systemImage: "lock"
        )
    }()

    let loginButton: PrimaryButton = {
        let button = PrimaryButton(type: .system)

        button.setTitle(
            "Iniciar sesión",
            for: .normal
        )

        return button
    }()

    let activityIndicator =
        UIActivityIndicatorView(style: .medium)
    
}
private func makeFieldTitle(
    _ text: String,
    size: CGFloat = 14
) -> UILabel {

    let label = UILabel()

    label.text = text
    label.font = .systemFont(
        ofSize: size,
        weight: .semibold
    )

    return label
}

private func styleTextField(
    _ field: UITextField,
    systemImage: String
) -> UITextField {

    field.backgroundColor =
        .secondarySystemBackground

    field.layer.cornerRadius = 12
    field.layer.borderWidth = 1

    field.layer.borderColor =
        UIColor.separator
            .withAlphaComponent(0.3)
            .cgColor

    let icon = UIImageView(
        image: UIImage(systemName: systemImage)
    )

    icon.tintColor = .secondaryLabel
    icon.contentMode = .center

    let container = UIView(
        frame: CGRect(
            x: 0,
            y: 0,
            width: 44,
            height: 52
        )
    )

    icon.frame = container.bounds
    container.addSubview(icon)

    field.leftView = container
    field.leftViewMode = .always

    return field
}
