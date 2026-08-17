import UIKit

final class WeatherDetailViewController: UIViewController {

    private let viewModel: WeatherDetailViewModel
    private let cityName: String

    private let activityIndicator = UIActivityIndicatorView(style: .large)

    private let weatherCard: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 0.23, green: 0.55, blue: 0.85, alpha: 1)
        view.layer.cornerRadius = 22
        return view
    }()

    private let cityLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 22, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()

    private let temperatureLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 52, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()

    private let conditionLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 17, weight: .medium)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()

    private let feelsLikeValueLabel = UILabel()
    private let humidityValueLabel = UILabel()
    private let windValueLabel = UILabel()

    // MARK: - Init

    init(cityName: String, latitude: Double, longitude: Double) {
        self.cityName = cityName
        self.viewModel = WeatherDetailViewModel(latitude: latitude, longitude: longitude)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Life Cycle

    override func viewDidLoad() {
        super.viewDidLoad()

        title = cityName
        view.backgroundColor = .systemBackground
        cityLabel.text = cityName

        setupUI()
        bindViewModel()
        loadWeather()
    }

    // MARK: - Setup

    private func setupUI() {
        weatherCard.translatesAutoresizingMaskIntoConstraints = false
        cityLabel.translatesAutoresizingMaskIntoConstraints = false
        temperatureLabel.translatesAutoresizingMaskIntoConstraints = false
        conditionLabel.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(weatherCard)
        view.addSubview(activityIndicator)

        let infoStack = UIStackView(arrangedSubviews: [
            makeInfoColumn(title: "Sensación", valueLabel: feelsLikeValueLabel),
            makeInfoColumn(title: "Humedad", valueLabel: humidityValueLabel),
            makeInfoColumn(title: "Viento", valueLabel: windValueLabel)
        ])
        infoStack.axis = .horizontal
        infoStack.distribution = .fillEqually
        infoStack.translatesAutoresizingMaskIntoConstraints = false

        weatherCard.addSubview(cityLabel)
        weatherCard.addSubview(temperatureLabel)
        weatherCard.addSubview(conditionLabel)
        weatherCard.addSubview(infoStack)

        NSLayoutConstraint.activate([
            weatherCard.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            weatherCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            weatherCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            cityLabel.topAnchor.constraint(equalTo: weatherCard.topAnchor, constant: 24),
            cityLabel.leadingAnchor.constraint(equalTo: weatherCard.leadingAnchor, constant: 20),
            cityLabel.trailingAnchor.constraint(equalTo: weatherCard.trailingAnchor, constant: -20),

            temperatureLabel.topAnchor.constraint(equalTo: cityLabel.bottomAnchor, constant: 12),
            temperatureLabel.leadingAnchor.constraint(equalTo: weatherCard.leadingAnchor, constant: 20),
            temperatureLabel.trailingAnchor.constraint(equalTo: weatherCard.trailingAnchor, constant: -20),

            conditionLabel.topAnchor.constraint(equalTo: temperatureLabel.bottomAnchor, constant: 4),
            conditionLabel.leadingAnchor.constraint(equalTo: weatherCard.leadingAnchor, constant: 20),
            conditionLabel.trailingAnchor.constraint(equalTo: weatherCard.trailingAnchor, constant: -20),

            infoStack.topAnchor.constraint(equalTo: conditionLabel.bottomAnchor, constant: 24),
            infoStack.leadingAnchor.constraint(equalTo: weatherCard.leadingAnchor, constant: 20),
            infoStack.trailingAnchor.constraint(equalTo: weatherCard.trailingAnchor, constant: -20),
            infoStack.bottomAnchor.constraint(equalTo: weatherCard.bottomAnchor, constant: -24),

            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func makeInfoColumn(title: String, valueLabel: UILabel) -> UIView {
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 12)
        titleLabel.textColor = UIColor.white.withAlphaComponent(0.8)
        titleLabel.textAlignment = .center

        valueLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        valueLabel.textColor = .white
        valueLabel.textAlignment = .center

        let stack = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        stack.axis = .vertical
        stack.spacing = 5
        return stack
    }

    private func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            guard let self else { return }

            switch state {
            case .idle:
                break

            case .loading:
                self.activityIndicator.startAnimating()
                self.weatherCard.isHidden = true

            case .success:
                self.activityIndicator.stopAnimating()
                self.weatherCard.isHidden = false
                self.updateUI()
                self.notifyIfSevere()

            case let .error(message):
                self.activityIndicator.stopAnimating()
                self.showAlert(message: message)
            }
        }
    }

    private func loadWeather() {
        Task {
            await viewModel.fetchWeather()
        }
    }

    private func updateUI() {
        guard let weather = viewModel.weather else { return }

        temperatureLabel.text = weather.temperature
        conditionLabel.text = weather.condition
        feelsLikeValueLabel.text = weather.feelsLike
        humidityValueLabel.text = weather.humidity
        windValueLabel.text = weather.wind
    }

    private func notifyIfSevere() {
        guard let weather = viewModel.weather, weather.isSevere else { return }

        NotificationHelper.notifySevereWeather(
            cityName: cityName,
            condition: weather.condition
        )
    }

    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Ups", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alert, animated: true)
    }
}
