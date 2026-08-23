import UIKit

final class ProfileViewController: UIViewController {

    private let viewModel: ProfileViewModel

    private let avatarImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(systemName: "person.crop.circle.fill"))
        imageView.tintColor = UIColor(red: 0.25, green: 0.35, blue: 0.95, alpha: 1)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let emailLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 19, weight: .semibold)
        label.textAlignment = .center
        return label
    }()

    private let citiesCountLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        return label
    }()

    private let logoutButton = PrimaryButton()

    // MARK: - Init

    init(userEmail: String) {
        self.viewModel = ProfileViewModel(userEmail: userEmail)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Life Cycle

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Perfil"
        view.backgroundColor = .systemBackground

        setupUI()
        setupActions()
        updateContent()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateContent()
    }

    // MARK: - Setup

    private func setupUI() {
        avatarImageView.translatesAutoresizingMaskIntoConstraints = false
        emailLabel.translatesAutoresizingMaskIntoConstraints = false
        citiesCountLabel.translatesAutoresizingMaskIntoConstraints = false
        logoutButton.translatesAutoresizingMaskIntoConstraints = false

        logoutButton.setTitle("Cerrar sesión", for: .normal)

        view.addSubview(avatarImageView)
        view.addSubview(emailLabel)
        view.addSubview(citiesCountLabel)
        view.addSubview(logoutButton)

        NSLayoutConstraint.activate([
            avatarImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 48),
            avatarImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            avatarImageView.widthAnchor.constraint(equalToConstant: 88),
            avatarImageView.heightAnchor.constraint(equalToConstant: 88),

            emailLabel.topAnchor.constraint(equalTo: avatarImageView.bottomAnchor, constant: 16),
            emailLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            emailLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            citiesCountLabel.topAnchor.constraint(equalTo: emailLabel.bottomAnchor, constant: 8),
            citiesCountLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            citiesCountLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            logoutButton.topAnchor.constraint(equalTo: citiesCountLabel.bottomAnchor, constant: 32),
            logoutButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            logoutButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])
    }

    private func setupActions() {
        logoutButton.addTarget(
            self,
            action: #selector(logoutTapped),
            for: .touchUpInside
        )
    }

    private func updateContent() {
        emailLabel.text = viewModel.userEmail.isEmpty ? "Usuario" : viewModel.userEmail

        let count = viewModel.favoriteCitiesCount
        citiesCountLabel.text = count == 1
            ? "1 ciudad favorita guardada"
            : "\(count) ciudades favoritas guardadas"
    }

    // MARK: - Actions

    @objc
    private func logoutTapped() {
        //Primero, vamos a borro las credenciales del usuario
        KeychainHelper.delete(forKey: KeychainKeys.token)
        KeychainHelper.delete(forKey: KeychainKeys.email)
        //Segundo, que se busque la pantalla principal de logueo
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            return
        }
        //Tercero, instancio la pantalla de logueo
        let loginVC = LoginViewController()
        //Cuarto, cambio la vista raiz con una transicion suave
        UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations:{
            window.rootViewController = loginVC
        }, completion: nil)
    }
}
