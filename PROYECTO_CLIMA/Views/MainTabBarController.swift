import UIKit

class MainTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabBar()
        setupViewControllers()
    }

    private func setupTabBar() {
        // Estilo moderno para el TabBar
        tabBar.backgroundColor = .systemBackground
        tabBar.tintColor = .systemBlue // Color del ícono seleccionado
        tabBar.unselectedItemTintColor = .systemGray
    }

    private func setupViewControllers() {
       
        // 1. PESTAÑA HOME (Clima Actual)
        let homeViewModel = HomeViewModel()
        let homeVC = HomeViewController(viewModel: homeViewModel)
        let homeNav = UINavigationController(rootViewController: homeVC)
        homeNav.tabBarItem = UITabBarItem(
            title: "Home",
            image: UIImage(systemName: "cloud.sun"),
            selectedImage: UIImage(systemName: "cloud.sun.fill")
        )

        // 2. PESTAÑA CIUDADES (Tus favoritos)
        let citiesVC = CitiesViewController()
        let citiesNav = UINavigationController(rootViewController: citiesVC)
        citiesNav.tabBarItem = UITabBarItem(
            title: "Ciudades",
            image: UIImage(systemName: "building.2"),
            selectedImage: UIImage(systemName: "building.2.fill")
        )

        // 3. PESTAÑA PRONÓSTICO
        // Usamos los valores por defecto de tu AppConfig, igual que hacías antes en el botón
        let forecastVC = ForecastViewController(
            cityName: AppConfig.defaultCityName,
            latitude: AppConfig.defaultCityLatitude,
            longitude: AppConfig.defaultCityLongitude
        )
        let forecastNav = UINavigationController(rootViewController: forecastVC)
        forecastNav.tabBarItem = UITabBarItem(
            title: "Pronóstico",
            image: UIImage(systemName: "calendar"),
            selectedImage: UIImage(systemName: "calendar.circle.fill")
        )

        // 4. PESTAÑA PERFIL
        // Como ya no pasamos el email desde el login, lo leemos directamente del Keychain (mucho más seguro)
        let savedEmail = KeychainHelper.read(forKey: KeychainKeys.email) ?? "Usuario"
        let profileVC = ProfileViewController(userEmail: savedEmail)
        let profileNav = UINavigationController(rootViewController: profileVC)
        profileNav.tabBarItem = UITabBarItem(
            title: "Perfil",
            image: UIImage(systemName: "person.circle"),
            selectedImage: UIImage(systemName: "person.circle.fill")
        )

        // ASIGNAMOS LAS 4 PESTAÑAS AL TAB BAR
        viewControllers = [homeNav, citiesNav, forecastNav, profileNav]
    }
}
