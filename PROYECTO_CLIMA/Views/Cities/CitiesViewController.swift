import UIKit

final class CitiesViewController: UIViewController {

    private let viewModel = CitiesViewModel()

    // MARK: - UI Components
    // UISearchController es el componente oficial de Apple para barras de búsqueda.
    // Maneja automáticamente la animación de aparecer en la parte superior y desenfocar el fondo.
    private let searchController = UISearchController(searchResultsController: nil)

    private let tableView: UITableView = {
        // .insetGrouped le da ese aspecto de "tarjetas" redondeadas típico de los Ajustes de iOS
        let tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "CityCell")
        return tableView
    }()

    private let emptyLabel: UILabel = {
        let label = UILabel()
        label.text = "Aún no agregaste ciudades favoritas.\nBusca una ciudad en la parte superior."
        label.numberOfLines = 0
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        label.font = .systemFont(ofSize: 15)
        return label
    }()

    // Creamos una variable computada (calculada al momento) para saber si el usuario está usando el buscador
    private var isSearching: Bool {
        return searchController.isActive && !(searchController.searchBar.text?.isEmpty ?? true)
    }

    // MARK: - Life Cycle

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Ciudades favoritas"
        view.backgroundColor = .systemBackground

        setupSearchController()
        setupUI()
        bindViewModel()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.loadCities() // Cargamos los favoritos al entrar a la pantalla
    }

    // MARK: - Setup

    private func setupSearchController() {
        // Le decimos al SearchController que nosotros (self) vamos a manejar los cambios de texto
        searchController.searchResultsUpdater = self
        // Evita que la pantalla se oscurezca completamente al buscar
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Buscar ciudad (ej. Lima)"
       
        // Asignamos la barra de búsqueda a la barra de navegación superior (Navigation Item)
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
       
        // Asegura que la barra de búsqueda no se quede "pegada" si cambiamos de pestaña
        definesPresentationContext = true
    }

    private func setupUI() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.translatesAutoresizingMaskIntoConstraints = false
        emptyLabel.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(tableView)
        view.addSubview(emptyLabel)

        // NSLayoutConstraint alinea los elementos en la pantalla.
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            emptyLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32)
        ])
    }

    private func bindViewModel() {
        // Escuchamos cuando cambian los favoritos
        viewModel.onCitiesChange = { [weak self] in
            guard let self else { return }
            self.tableView.reloadData()
            // Solo mostramos el texto de "vacío" si no hay favoritos Y no estamos buscando
            self.emptyLabel.isHidden = !self.viewModel.cities.isEmpty || self.isSearching
        }

        // Escuchamos cuando internet nos devuelve resultados de búsqueda
        viewModel.onSearchResultsChange = { [weak self] in
            guard let self else { return }
            self.tableView.reloadData()
        }
    }
}

// MARK: - UISearchResultsUpdating
// Esta extensión nos obliga a implementar el método para saber cuándo el usuario teclea algo
extension CitiesViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        let query = searchController.searchBar.text ?? ""
        // Llamamos al viewModel para que busque en internet lo que el usuario escribió
        viewModel.searchCities(query: query)
       
        // Ocultamos el mensaje de "vacío" si estamos buscando
        emptyLabel.isHidden = isSearching || !viewModel.cities.isEmpty
        tableView.reloadData()
    }
}

// MARK: - UITableViewDataSource, UITableViewDelegate
extension CitiesViewController: UITableViewDataSource, UITableViewDelegate {

    // 1. ¿Cuántas filas mostramos?
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // Si está buscando mostramos los resultados, si no, mostramos los favoritos de CoreData
        if isSearching {
            return viewModel.searchResults.count
        } else {
            return viewModel.cities.count
        }
    }

    // 2. ¿Cómo se ve cada fila (celda)?
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        // dequeueReusableCell recicla las celdas al hacer scroll para no gastar memoria
        let cell = tableView.dequeueReusableCell(withIdentifier: "CityCell", for: indexPath)
        var content = cell.defaultContentConfiguration() // Configuración moderna de Apple para celdas

        if isSearching {
            // MODO BÚSQUEDA: Mostramos resultados de internet
            let result = viewModel.searchResults[indexPath.row]
            content.text = result.name
            content.secondaryText = result.country ?? ""
            content.image = UIImage(systemName: "magnifyingglass.circle.fill")
            cell.accessoryType = .none // Quitamos la flechita
        } else {
            // MODO FAVORITOS: Mostramos lo guardado en el celular
            let city = viewModel.cities[indexPath.row]
            content.text = city.name ?? "Sin nombre"
            content.secondaryText = city.country ?? ""
            content.image = UIImage(systemName: "star.fill") // Ícono de estrella para favoritos
            content.imageProperties.tintColor = .systemYellow
            cell.accessoryType = .disclosureIndicator // Flechita a la derecha
        }

        cell.contentConfiguration = content
        return cell
    }

    // 3. ¿Qué pasa cuando tocamos una fila?
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true) // Quita el color gris al tocar

        if isSearching {
            // Si estaba buscando, agregamos la ciudad a favoritos
            let result = viewModel.searchResults[indexPath.row]
            viewModel.addCity(
                name: result.name,
                country: result.country ?? "",
                latitude: result.latitude,
                longitude: result.longitude
            )
           
            // Cerramos el buscador y vaciamos el texto
            searchController.isActive = false
            searchController.searchBar.text = ""
           
        } else {
            // Si NO estaba buscando, navegamos a ver el clima de esa ciudad
            let city = viewModel.cities[indexPath.row]
            let detailViewController = WeatherDetailViewController(
                cityName: city.name ?? "Ciudad",
                latitude: city.latitude,
                longitude: city.longitude
            )
            navigationController?.pushViewController(detailViewController, animated: true)
        }
    }

    // 4. Deslizar para borrar (Solo permitido en favoritos)
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if !isSearching && editingStyle == .delete {
            viewModel.deleteCity(at: indexPath.row)
        }
    }
   
    // 5. Ocultar la opción de borrar cuando estamos buscando resultados
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return !isSearching // Retorna Falso (no se puede editar) si está buscando
    }
}
