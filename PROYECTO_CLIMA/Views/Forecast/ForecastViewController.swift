import UIKit

/*
 ========================================================================
 📝 PROCESO DEL VIEW CONTROLLER
 ========================================================================
 1. Al entrar a la pestaña (viewWillAppear), le decimos al ViewModel que
    reinicie el pronóstico a Lima. ¡Así siempre está primero!
 2. Implementamos `canEditRowAt` para decirle a iOS que solo la lista
    de favoritos se puede deslizar para borrar.
 3. Implementamos `commit editingStyle` para ejecutar el borrado visual.
 ========================================================================
*/

final class ForecastViewController: UIViewController {

    private let viewModel: ForecastViewModel

    private let tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
        return tableView
    }()

    private let activityIndicator = UIActivityIndicatorView(style: .large)

    private let emptyLabel: UILabel = {
        let label = UILabel()
        label.text = "No se pudo cargar el pronóstico."
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        label.font = .systemFont(ofSize: 15)
        label.isHidden = true
        return label
    }()

    // MARK: - Init
    init(cityName: String, latitude: Double, longitude: Double) {
        self.viewModel = ForecastViewModel(cityName: cityName, latitude: latitude, longitude: longitude)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Life Cycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        bindViewModel()
       
        // Primera carga de datos
        viewModel.loadFavorites()
        Task { await viewModel.fetchForecast() }
    }
   
    // 🛠️ NUEVO: Cada vez que esta pantalla vaya a aparecer (ej. al cambiar de pestaña)
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
       
        viewModel.loadFavorites() // Refrescamos por si agregaron favoritos nuevos
        viewModel.resetToDefault() // Forzamos a que siempre vuelva a Lima
        tableView.reloadData()
    }

    // MARK: - Setup
    private func setupUI() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        emptyLabel.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(tableView)
        view.addSubview(activityIndicator)
        view.addSubview(emptyLabel)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            emptyLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32)
        ])
    }

    private func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            guard let self else { return }

            switch state {
            case .idle:
                break
            case .loading:
                self.activityIndicator.startAnimating()
                self.tableView.isHidden = true
                self.emptyLabel.isHidden = true
            case .success:
                self.activityIndicator.stopAnimating()
                self.tableView.isHidden = false
                self.title = "Pronóstico – \(self.viewModel.cityName)"
                self.tableView.reloadData()
            case let .error(message):
                self.activityIndicator.stopAnimating()
                self.emptyLabel.isHidden = false
                self.showAlert(message: message)
            }
        }
    }

    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Ups", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITableView Configuración
extension ForecastViewController: UITableViewDataSource, UITableViewDelegate {

    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
   
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        if section == 0 {
            return "Próximos 7 días (\(viewModel.cityName))"
        } else {
            return viewModel.favoriteCities.isEmpty ? nil : "Tus Ciudades Favoritas"
        }
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return viewModel.days.count
        } else {
            return viewModel.favoriteCities.count
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        var content = cell.defaultContentConfiguration()

        if indexPath.section == 0 {
            let day = viewModel.days[indexPath.row]
            content.text = day.dayLabel
            content.secondaryText = "\(day.condition) · Máx \(day.maxTemperature) / Mín \(day.minTemperature)"
            content.image = UIImage(systemName: "calendar")
            cell.accessoryType = .none
        } else {
            let city = viewModel.favoriteCities[indexPath.row]
            content.text = city.name
            content.secondaryText = city.country
            content.image = UIImage(systemName: "star.fill")
            content.imageProperties.tintColor = .systemYellow
            cell.accessoryType = .disclosureIndicator
        }

        cell.contentConfiguration = content
        return cell
    }
   
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
       
        if indexPath.section == 1 {
            let selectedCity = viewModel.favoriteCities[indexPath.row]
            viewModel.changeCity(
                name: selectedCity.name ?? "Ciudad",
                lat: selectedCity.latitude,
                lon: selectedCity.longitude
            )
            tableView.scrollToRow(at: IndexPath(row: 0, section: 0), at: .top, animated: true)
        }
    }

    // MARK: - Deslizar para borrar (NUEVO)
   
    // 1. Pregunta si una fila se puede editar (deslizar)
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        // Solo permitimos deslizar en la sección 1 (Favoritos).
        // ¡No queremos que borren el clima de los 7 días de arriba por accidente!
        return indexPath.section == 1
    }

    // 2. Ejecuta la acción cuando el usuario toca "Eliminar"
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if indexPath.section == 1 && editingStyle == .delete {
           
            // Le decimos al ViewModel que lo quite de la base de datos
            viewModel.deleteFavorite(at: indexPath.row)
           
            // Si borramos el último favorito, recargamos toda la tabla para que el título "Tus Ciudades Favoritas" desaparezca.
            if viewModel.favoriteCities.isEmpty {
                tableView.reloadData()
            } else {
                // Si aún quedan favoritos, solo borramos la fila con una animación suave a la izquierda.
                tableView.deleteRows(at: [indexPath], with: .left)
            }
        }
    }
}
