import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let window = UIWindow(windowScene: windowScene)

        if let savedEmail = KeychainHelper.read(forKey: KeychainKeys.email),
           KeychainHelper.read(forKey: KeychainKeys.token) != nil {

            let homeViewController = HomeViewController(userEmail: savedEmail)
            window.rootViewController = UINavigationController(rootViewController: homeViewController)
        } else {
            window.rootViewController = LoginViewController()
        }

        window.makeKeyAndVisible()

        self.window = window
    }
}
