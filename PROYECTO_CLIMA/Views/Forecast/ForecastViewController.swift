import UIKit

final class ForecastViewController: UIViewController {

    private let viewModel: ForecastViewModel

    private let tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "DayCell")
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
        self.viewModel = ForecastViewModel(latitude: latitude, longitude: longitude)
        super.init(nibName: nil, bundle: nil)
        title = "Pronóstico – \(cityName)"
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
        loadForecast()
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
                self.tableView.reloadData()

            case let .error(message):
                self.activityIndicator.stopAnimating()
                self.emptyLabel.isHidden = false
                self.showAlert(message: message)
            }
        }
    }

    private func loadForecast() {
        Task {
            await viewModel.fetchForecast()
        }
    }

    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Ups", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDataSource, UITableViewDelegate

extension ForecastViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.days.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "DayCell", for: indexPath)
        let day = viewModel.days[indexPath.row]

        var content = cell.defaultContentConfiguration()
        content.text = day.dayLabel
        content.secondaryText = "\(day.condition) · Máx \(day.maxTemperature) / Mín \(day.minTemperature)"
        content.image = UIImage(systemName: "calendar")

        cell.contentConfiguration = content

        return cell
    }
}
