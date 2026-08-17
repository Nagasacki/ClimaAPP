import Foundation

@MainActor
final class LoginViewModel {

    enum State {
        case idle
        case loading
        case success(String)
        case error(String)
    }

    private(set) var state: State = .idle
    var onStateChange: ((State) -> Void)?

    private let networkService: NetworkService

    init(
        networkService: NetworkService = NetworkService(
            baseURL: AppConfig.reqResBaseURL,
            apiKey: AppConfig.reqResAPIKey
        )
    ) {
        self.networkService = networkService
    }

    func login(email: String, password: String) async {
        guard !AppConfig.reqResAPIKey.hasPrefix("TU_API_KEY") else {
            updateState(.error("Configura tu API Key de ReqRes en AppConfig.swift antes de probar el login."))
            return
        }

        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleanEmail.isEmpty else {
            updateState(.error("Ingresa tu correo electrónico."))
            return
        }

        guard cleanEmail.contains("@") else {
            updateState(.error("Ingresa un correo electrónico válido."))
            return
        }

        guard !password.isEmpty else {
            updateState(.error("Ingresa tu contraseña."))
            return
        }

        updateState(.loading)

        do {
            let body = try JSONEncoder().encode(
                LoginRequestModel(email: cleanEmail, password: password)
            )

            let endpoint = Endpoint(
                path: "/api/login",
                method: .post,
                body: body
            )

            let response = try await networkService.request(
                endpoint: endpoint,
                responseType: LoginResponseModel.self
            )

            KeychainHelper.save(response.token, forKey: KeychainKeys.token)
            KeychainHelper.save(cleanEmail, forKey: KeychainKeys.email)

            updateState(.success(response.token))
        } catch {
            let message = (error as? LocalizedError)?.errorDescription
                ?? "No se pudo iniciar sesión."
            updateState(.error(message))
        }
    }

    private func updateState(_ newState: State) {
        state = newState
        onStateChange?(newState)
    }
}
