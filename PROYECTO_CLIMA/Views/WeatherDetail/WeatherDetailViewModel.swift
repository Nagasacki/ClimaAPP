import Foundation

@MainActor
final class WeatherDetailViewModel {

    enum State {
        case idle
        case loading
        case success
        case error(String)
    }

    struct WeatherDetail {
        let temperature: String
        let condition: String
        let feelsLike: String
        let humidity: String
        let wind: String
        let isSevere: Bool
    }

    private let networkService: NetworkService
    private let latitude: Double
    private let longitude: Double

    private(set) var weather: WeatherDetail?

    var onStateChange: ((State) -> Void)?

    init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
        networkService = NetworkService(baseURL: AppConfig.openMeteoBaseURL)
    }

    func fetchWeather() async {
        onStateChange?(.loading)

        let path =
            "/v1/forecast?latitude=\(latitude)&longitude=\(longitude)&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m&timezone=auto"

        let endpoint = Endpoint(path: path, method: .get)

        do {
            let response = try await networkService.request(
                endpoint: endpoint,
                responseType: WeatherResponseModel.self
            )

            let current = response.current

            weather = WeatherDetail(
                temperature: "\(Int(current.temperature2m))°C",
                condition: WeatherCodeFormatter.description(for: current.weatherCode),
                feelsLike: "\(Int(current.apparentTemperature))°C",
                humidity: "\(current.relativeHumidity2m)%",
                wind: "\(Int(current.windSpeed10m)) km/h",
                isSevere: WeatherCodeFormatter.isSevere(code: current.weatherCode)
            )

            onStateChange?(.success)

        } catch {
            print("===== ERROR OPEN METEO (DETAIL) =====")
            print(error)
            print("======================================")

            onStateChange?(.error("No se pudo obtener el clima de esta ciudad."))
        }
    }
}
