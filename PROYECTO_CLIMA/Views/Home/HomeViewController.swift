import UIKit

    final class HomeViewController: UIViewController {

        private let viewModel = HomeViewModel()
        private let userEmail: String

        // MARK: - Init

        init(userEmail: String) {
            self.userEmail = userEmail
            super.init(nibName: nil, bundle: nil)
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        private let scrollView = UIScrollView()
        private let contentView = UIView()

        private let greetingLabel: UILabel = {
            let label = UILabel()
            label.font = .systemFont(ofSize: 28, weight: .bold)
            label.textColor = .label
            return label
        }()

        private let subtitleLabel: UILabel = {
            let label = UILabel()
            label.font = .systemFont(ofSize: 15)
            label.textColor = .secondaryLabel
            label.numberOfLines = 0
            return label
        }()

        private let weatherCard: UIView = {
            let view = UIView()
            view.backgroundColor = UIColor(
                red: 0.23,
                green: 0.55,
                blue: 0.85,
                alpha: 1
            )
            view.layer.cornerRadius = 22
            return view
        }()

        private let cityLabel: UILabel = {
            let label = UILabel()
            label.font = .systemFont(ofSize: 19, weight: .semibold)
            label.textColor = .white
            return label
        }()

        private let temperatureLabel: UILabel = {
            let label = UILabel()
            label.font = .systemFont(ofSize: 48, weight: .bold)
            label.textColor = .white
            return label
        }()

        private let conditionLabel: UILabel = {
            let label = UILabel()
            label.font = .systemFont(ofSize: 17, weight: .medium)
            label.textColor = .white
            return label
        }()

        private let feelsLikeLabel: UILabel = {
            let label = UILabel()
            label.font = .systemFont(ofSize: 14)
            label.textColor = UIColor.white.withAlphaComponent(0.85)
            return label
        }()

        private let weatherIcon: UIImageView = {
            let imageView = UIImageView(
                image: UIImage(systemName: "sun.max.fill")
            )
            imageView.tintColor = .systemYellow
            imageView.contentMode = .scaleAspectFit
            return imageView
        }()

        private let humidityValueLabel = UILabel()
        private let windValueLabel = UILabel()
        private let visibilityValueLabel = UILabel()

        private let actionsTitleLabel: UILabel = {
            let label = UILabel()
            label.text = "¿Qué deseas hacer?"
            label.font = .systemFont(ofSize: 20, weight: .bold)
            return label
        }()

        private let weatherButton = HomeViewController.makeMenuButton(
            title: "Ver clima",
            subtitle: "Clima actual",
            icon: "cloud.sun"
        )

        private let searchButton = HomeViewController.makeMenuButton(
            title: "Buscar ciudad",
            subtitle: "Encuentra tu ciudad",
            icon: "magnifyingglass"
        )

        private let favoritesButton = HomeViewController.makeMenuButton(
            title: "Favoritos",
            subtitle: "Tus ciudades",
            icon: "heart"
        )

        private let forecastButton = HomeViewController.makeMenuButton(
            title: "Pronóstico",
            subtitle: "Próximos días",
            icon: "calendar"
        )

        private let profileButton = HomeViewController.makeMenuButton(
            title: "Perfil",
            subtitle: "Información de tu cuenta",
            icon: "person.circle"
        )


        // MARK: - Life Cycle

        override func viewDidLoad() {
            super.viewDidLoad()

            super.viewDidLoad()

              setupUI()
              setupActions()
              bindViewModel()
              loadWeather()

              NotificationHelper.requestAuthorizationIfNeeded()
        }


        // MARK: - Setup

        private func setupUI() {

            view.backgroundColor = .systemBackground

            scrollView.translatesAutoresizingMaskIntoConstraints = false
            contentView.translatesAutoresizingMaskIntoConstraints = false

            view.addSubview(scrollView)
            scrollView.addSubview(contentView)

            [
                greetingLabel,
                subtitleLabel,
                weatherCard,
                actionsTitleLabel
            ].forEach {
                $0.translatesAutoresizingMaskIntoConstraints = false
                contentView.addSubview($0)
            }

            setupWeatherCard()
            setupMenu()

            NSLayoutConstraint.activate([

                scrollView.topAnchor.constraint(
                    equalTo: view.safeAreaLayoutGuide.topAnchor
                ),

                scrollView.leadingAnchor.constraint(
                    equalTo: view.leadingAnchor
                ),

                scrollView.trailingAnchor.constraint(
                    equalTo: view.trailingAnchor
                ),

                scrollView.bottomAnchor.constraint(
                    equalTo: view.bottomAnchor
                ),

                contentView.topAnchor.constraint(
                    equalTo: scrollView.contentLayoutGuide.topAnchor
                ),

                contentView.leadingAnchor.constraint(
                    equalTo: scrollView.contentLayoutGuide.leadingAnchor
                ),

                contentView.trailingAnchor.constraint(
                    equalTo: scrollView.contentLayoutGuide.trailingAnchor
                ),

                contentView.bottomAnchor.constraint(
                    equalTo: scrollView.contentLayoutGuide.bottomAnchor
                ),

                contentView.widthAnchor.constraint(
                    equalTo: scrollView.frameLayoutGuide.widthAnchor
                ),

                greetingLabel.topAnchor.constraint(
                    equalTo: contentView.topAnchor,
                    constant: 24
                ),

                greetingLabel.leadingAnchor.constraint(
                    equalTo: contentView.leadingAnchor,
                    constant: 24
                ),

                greetingLabel.trailingAnchor.constraint(
                    equalTo: contentView.trailingAnchor,
                    constant: -24
                ),

                subtitleLabel.topAnchor.constraint(
                    equalTo: greetingLabel.bottomAnchor,
                    constant: 8
                ),

                subtitleLabel.leadingAnchor.constraint(
                    equalTo: greetingLabel.leadingAnchor
                ),

                subtitleLabel.trailingAnchor.constraint(
                    equalTo: greetingLabel.trailingAnchor
                ),

                weatherCard.topAnchor.constraint(
                    equalTo: subtitleLabel.bottomAnchor,
                    constant: 24
                ),

                weatherCard.leadingAnchor.constraint(
                    equalTo: contentView.leadingAnchor,
                    constant: 24
                ),

                weatherCard.trailingAnchor.constraint(
                    equalTo: contentView.trailingAnchor,
                    constant: -24
                ),

                weatherCard.heightAnchor.constraint(
                    equalToConstant: 300
                ),

                actionsTitleLabel.topAnchor.constraint(
                    equalTo: weatherCard.bottomAnchor,
                    constant: 28
                ),

                actionsTitleLabel.leadingAnchor.constraint(
                    equalTo: weatherCard.leadingAnchor
                ),

                actionsTitleLabel.trailingAnchor.constraint(
                    equalTo: weatherCard.trailingAnchor
                )
            ])
        }


        private func setupWeatherCard() {

            [
                cityLabel,
                temperatureLabel,
                conditionLabel,
                feelsLikeLabel,
                weatherIcon
            ].forEach {
                $0.translatesAutoresizingMaskIntoConstraints = false
                weatherCard.addSubview($0)
            }

            let humidityItem = makeWeatherInfo(
                title: "Humedad",
                valueLabel: humidityValueLabel
            )

            let windItem = makeWeatherInfo(
                title: "Viento",
                valueLabel: windValueLabel
            )

            let visibilityItem = makeWeatherInfo(
                title: "Visibilidad",
                valueLabel: visibilityValueLabel
            )

            let infoStack = UIStackView(
                arrangedSubviews: [
                    humidityItem,
                    windItem,
                    visibilityItem
                ]
            )

            infoStack.axis = .horizontal
            infoStack.distribution = .fillEqually
            infoStack.translatesAutoresizingMaskIntoConstraints = false

            weatherCard.addSubview(infoStack)

            NSLayoutConstraint.activate([

                cityLabel.topAnchor.constraint(
                    equalTo: weatherCard.topAnchor,
                    constant: 24
                ),

                cityLabel.leadingAnchor.constraint(
                    equalTo: weatherCard.leadingAnchor,
                    constant: 24
                ),

                temperatureLabel.topAnchor.constraint(
                    equalTo: cityLabel.bottomAnchor,
                    constant: 20
                ),

                temperatureLabel.leadingAnchor.constraint(
                    equalTo: cityLabel.leadingAnchor
                ),

                weatherIcon.centerYAnchor.constraint(
                    equalTo: temperatureLabel.centerYAnchor
                ),

                weatherIcon.trailingAnchor.constraint(
                    equalTo: weatherCard.trailingAnchor,
                    constant: -24
                ),

                weatherIcon.widthAnchor.constraint(
                    equalToConstant: 72
                ),

                weatherIcon.heightAnchor.constraint(
                    equalToConstant: 72
                ),

                conditionLabel.topAnchor.constraint(
                    equalTo: temperatureLabel.bottomAnchor,
                    constant: 8
                ),

                conditionLabel.leadingAnchor.constraint(
                    equalTo: cityLabel.leadingAnchor
                ),

                feelsLikeLabel.topAnchor.constraint(
                    equalTo: conditionLabel.bottomAnchor,
                    constant: 6
                ),

                feelsLikeLabel.leadingAnchor.constraint(
                    equalTo: cityLabel.leadingAnchor
                ),

                infoStack.leadingAnchor.constraint(
                    equalTo: weatherCard.leadingAnchor,
                    constant: 16
                ),

                infoStack.trailingAnchor.constraint(
                    equalTo: weatherCard.trailingAnchor,
                    constant: -16
                ),

                infoStack.bottomAnchor.constraint(
                    equalTo: weatherCard.bottomAnchor,
                    constant: -22
                ),

                infoStack.heightAnchor.constraint(
                    equalToConstant: 60
                )
            ])
        }


        private func setupMenu() {

            let firstRow = UIStackView(
                arrangedSubviews: [
                    weatherButton,
                    searchButton
                ]
            )

            firstRow.axis = .horizontal
            firstRow.spacing = 12
            firstRow.distribution = .fillEqually

            let secondRow = UIStackView(
                arrangedSubviews: [
                    favoritesButton,
                    forecastButton
                ]
            )

            secondRow.axis = .horizontal
            secondRow.spacing = 12
            secondRow.distribution = .fillEqually

            let menuStack = UIStackView(
                arrangedSubviews: [
                    firstRow,
                    secondRow,
                    profileButton
                ]
            )

            menuStack.axis = .vertical
            menuStack.spacing = 12
            menuStack.translatesAutoresizingMaskIntoConstraints = false

            contentView.addSubview(menuStack)

            NSLayoutConstraint.activate([

                menuStack.topAnchor.constraint(
                    equalTo: actionsTitleLabel.bottomAnchor,
                    constant: 16
                ),

                menuStack.leadingAnchor.constraint(
                    equalTo: contentView.leadingAnchor,
                    constant: 24
                ),

                menuStack.trailingAnchor.constraint(
                    equalTo: contentView.trailingAnchor,
                    constant: -24
                ),

                menuStack.bottomAnchor.constraint(
                    equalTo: contentView.bottomAnchor,
                    constant: -30
                ),

                firstRow.heightAnchor.constraint(
                    equalToConstant: 100
                ),

                secondRow.heightAnchor.constraint(
                    equalToConstant: 100
                ),

                profileButton.heightAnchor.constraint(
                    equalToConstant: 70
                )
            ])
        }

        private func loadWeather() {

            Task {

                await viewModel.fetchWeather()
            }
        }
        private func bindViewModel() {

            viewModel.onStateChange = { [weak self] state in

                guard let self else {
                    return
                }

                switch state {

                case .idle:

                    break


                case .loading:

                    print("Cargando clima...")


                case .success:

                    self.configureData()


                case let .error(message):

                    self.showAlert(
                        title: "Error",
                        message: message
                    )
                }
            }
        }        // MARK: - Data

        private func configureData() {

            guard let weather = viewModel.weather else {
                return
            }

            greetingLabel.text = "¡Hola!"

            subtitleLabel.text =
                "Estas son las condiciones del clima en \(weather.city)"

            cityLabel.text =
                "\(weather.city), \(weather.country)"

            temperatureLabel.text =
                weather.temperature

            conditionLabel.text =
                weather.condition

            feelsLikeLabel.text =
                "Sensación: \(weather.feelsLike)"

            humidityValueLabel.text =
                weather.humidity

            windValueLabel.text =
                weather.wind

            visibilityValueLabel.text = "--"
        }
        
        // MARK: - Alerts

        private func showAlert(
            title: String,
            message: String
        ) {

            let alert = UIAlertController(
                title: title,
                message: message,
                preferredStyle: .alert
            )

            alert.addAction(
                UIAlertAction(
                    title: "Aceptar",
                    style: .default
                )
            )

            present(
                alert,
                animated: true
            )
        }

        // MARK: - Actions

        private func setupActions() {

            weatherButton.addTarget(
                self,
                action: #selector(weatherTapped),
                for: .touchUpInside
            )

            searchButton.addTarget(
                self,
                action: #selector(searchTapped),
                for: .touchUpInside
            )

            forecastButton.addTarget(
                self,
                action: #selector(forecastTapped),
                for: .touchUpInside
            )

            profileButton.addTarget(
                self,
                action: #selector(profileTapped),
                for: .touchUpInside
            )

            favoritesButton.addTarget(
                self,
                action: #selector(favoritesTapped),
                for: .touchUpInside
            )
        }


        @objc
        private func weatherTapped() {
            print("Ver clima")
        }

        @objc
        private func searchTapped() {
            print("Buscar ciudad")
        }

        @objc
        private func forecastTapped() {
            navigationController?.pushViewController(
                ForecastViewController(
                    cityName: AppConfig.defaultCityName,
                    latitude: AppConfig.defaultCityLatitude,
                    longitude: AppConfig.defaultCityLongitude
                ),
                animated: true
            )
        }

        @objc
        private func profileTapped() {
            navigationController?.pushViewController(
                ProfileViewController(userEmail: userEmail),
                animated: true
            )
        }

        @objc
        private func favoritesTapped() {
            navigationController?.pushViewController(
                CitiesViewController(),
                animated: true
            )
        }


        // MARK: - Helpers

        private func makeWeatherInfo(
            title: String,
            valueLabel: UILabel
        ) -> UIView {

            let container = UIView()

            let titleLabel = UILabel()
            titleLabel.text = title
            titleLabel.textColor =
                UIColor.white.withAlphaComponent(0.8)

            titleLabel.font =
                .systemFont(ofSize: 12)

            titleLabel.textAlignment = .center

            valueLabel.textColor = .white

            valueLabel.font =
                .systemFont(
                    ofSize: 15,
                    weight: .semibold
                )

            valueLabel.textAlignment = .center

            let stack = UIStackView(
                arrangedSubviews: [
                    titleLabel,
                    valueLabel
                ]
            )

            stack.axis = .vertical
            stack.spacing = 5

            stack.translatesAutoresizingMaskIntoConstraints =
                false

            container.addSubview(stack)

            NSLayoutConstraint.activate([

                stack.centerXAnchor.constraint(
                    equalTo: container.centerXAnchor
                ),

                stack.centerYAnchor.constraint(
                    equalTo: container.centerYAnchor
                )
            ])

            return container
        }


        private static func makeMenuButton(
            title: String,
            subtitle: String,
            icon: String
        ) -> UIButton {

            var configuration =
                UIButton.Configuration.gray()

            configuration.title = title
            configuration.subtitle = subtitle
            configuration.image =
                UIImage(systemName: icon)

            configuration.imagePlacement = .top
            configuration.imagePadding = 8

            configuration.cornerStyle = .medium

            configuration.baseForegroundColor =
                UIColor(
                    red: 0.25,
                    green: 0.35,
                    blue: 0.95,
                    alpha: 1
                )

            return UIButton(
                configuration: configuration
            )
        }
    }
