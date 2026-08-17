import UIKit

final class CitiesViewController: UIViewController {

    private let viewModel = CitiesViewModel()

    private let tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "CityCell")
        return tableView
    }()

    private let emptyLabel: UILabel = {
        let label = UILabel()
        label.text = "Aún no agregaste ciudades favoritas.\nToca + para agregar una."
        label.numberOfLines = 0
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        label.font = .systemFont(ofSize: 15)
        return label
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Ciudades favoritas"
        view.backgroundColor = .systemBackground

        setupUI()
        setupActions()
        bindViewModel()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.loadCities()
    }

    // MARK: - Setup

    private func setupUI() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.translatesAutoresizingMaskIntoConstraints = false

        emptyLabel.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(tableView)
        view.addSubview(emptyLabel)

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

    private func setupActions() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addCityTapped)
        )
    }

    private func bindViewModel() {
        viewModel.onCitiesChange = { [weak self] in
            guard let self else { return }

            self.tableView.reloadData()
            self.emptyLabel.isHidden = !self.viewModel.cities.isEmpty
        }
    }

    // MARK: - Actions

    @objc
    private func addCityTapped() {
        let alert = UIAlertController(
            title: "Nueva ciudad",
            message: "Ingresa los datos de la ciudad. Puedes buscar la latitud y longitud en internet.",
            preferredStyle: .alert
        )

        alert.addTextField { $0.placeholder = "Nombre (ej. Arequipa)" }
        alert.addTextField { $0.placeholder = "País (ej. Perú)" }
        alert.addTextField {
            $0.placeholder = "Latitud (ej. -16.409)"
            $0.keyboardType = .numbersAndPunctuation
        }
        alert.addTextField {
            $0.placeholder = "Longitud (ej. -71.537)"
            $0.keyboardType = .numbersAndPunctuation
        }

        alert.addAction(UIAlertAction(title: "Cancelar", style: .cancel))

        alert.addAction(
            UIAlertAction(title: "Guardar", style: .default) { [weak self, weak alert] _ in
                guard let self, let fields = alert?.textFields else { return }

                let name = fields[0].text?.trimmingCharacters(in: .whitespaces) ?? ""
                let country = fields[1].text?.trimmingCharacters(in: .whitespaces) ?? ""
                let latitude = Double(fields[2].text ?? "") ?? 0
                let longitude = Double(fields[3].text ?? "") ?? 0

                guard !name.isEmpty else { return }

                self.viewModel.addCity(
                    name: name,
                    country: country,
                    latitude: latitude,
                    longitude: longitude
                )
            }
        )

        present(alert, animated: true)
    }
}

// MARK: - UITableViewDataSource, UITableViewDelegate

extension CitiesViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.cities.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CityCell", for: indexPath)
        let city = viewModel.cities[indexPath.row]

        var content = cell.defaultContentConfiguration()
        content.text = city.name ?? "Sin nombre"
        content.secondaryText = city.country ?? ""
        content.image = UIImage(systemName: "mappin.and.ellipse")

        cell.contentConfiguration = content
        cell.accessoryType = .disclosureIndicator

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        let city = viewModel.cities[indexPath.row]

        let detailViewController = WeatherDetailViewController(
            cityName: city.name ?? "Ciudad",
            latitude: city.latitude,
            longitude: city.longitude
        )

        navigationController?.pushViewController(detailViewController, animated: true)
    }

    func tableView(
        _ tableView: UITableView,
        commit editingStyle: UITableViewCell.EditingStyle,
        forRowAt indexPath: IndexPath
    ) {
        guard editingStyle == .delete else { return }
        viewModel.deleteCity(at: indexPath.row)
    }
}
