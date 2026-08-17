import UIKit

final class LoginViewController: UIViewController {

  
    private let viewModel = LoginViewModel()

    let ui = LoginUI()

    
    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        setupActions()
        bindViewModel()
    }
    private func setupActions() {
        ui.loginButton.addTarget(self, action: #selector(loginTapped), for: .touchUpInside)
    }

    private func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            guard let self else { return }

            switch state {
            case .idle:
                self.setLoading(false)

            case .loading:
                self.setLoading(true)

            case let .success(token):
                self.setLoading(false)

                print("LOGIN CORRECTO. TOKEN:", token)

                let homeViewController = HomeViewController(
                    userEmail: self.ui.emailTextField.text ?? ""
                )
                let navigationController = UINavigationController(rootViewController: homeViewController)

                navigationController.modalPresentationStyle = .fullScreen

                self.present(
                    navigationController,
                    animated: true
                )

            case let .error(message):
                self.setLoading(false)
                self.showAlert(title: "No se pudo iniciar sesión", message: message)
            }
        }
    }

    @objc
    private func loginTapped() {
        view.endEditing(true)

        Task {
            await viewModel.login(
                email: ui.emailTextField.text ?? "",
                password: ui.passwordTextField.text ?? ""
            )
        }
    }


    private func setLoading(_ loading: Bool) {
        ui.loginButton.isEnabled = !loading

        if loading {
            ui.activityIndicator.startAnimating()
            ui.loginButton.setTitle("Ingresando...", for: .normal)
        } else {
            ui.activityIndicator.stopAnimating()
            ui.loginButton.setTitle("Iniciar sesión", for: .normal)
        }
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Aceptar", style: .default))

        present(alert, animated: true)
    }

    private static func makeFieldTitle(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .systemFont(ofSize: 14, weight: .semibold)
        return label
    }

    private static func styleTextField(
        _ field: UITextField,
        systemImage: String
    ) -> UITextField {
        field.backgroundColor = .secondarySystemBackground
        field.layer.cornerRadius = 12
        field.layer.borderWidth = 1
        field.layer.borderColor = UIColor.separator.withAlphaComponent(0.3).cgColor

        let icon = UIImageView(image: UIImage(systemName: systemImage))
        icon.tintColor = .secondaryLabel
        icon.contentMode = .center

        let container = UIView(frame: CGRect(x: 0, y: 0, width: 44, height: 52))
        icon.frame = container.bounds
        container.addSubview(icon)

        field.leftView = container
        field.leftViewMode = .always
        field.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 1))
        field.rightViewMode = .always
        return field
    }
}

