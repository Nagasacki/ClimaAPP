import Foundation

@MainActor
final class ForecastViewModel {

    enum State {
        case idle
        case loading
        case success
        case error(String)
    }

    struct DayForecast {
        let dayLabel: String
        let maxTemperature: String
        let minTemperature: String
        let condition: String
    }

    private let networkService: NetworkService
    private let latitude: Double
    private let longitude: Double

    private(set) var days: [DayForecast] = []

    var onStateChange: ((State) -> Void)?

    init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
        networkService = NetworkService(baseURL: AppConfig.openMeteoBaseURL)
    }

    func fetchForecast() async {
        onStateChange?(.loading)

        let path =
            "/v1/forecast?latitude=\(latitude)&longitude=\(longitude)&daily=temperature_2m_max,temperature_2m_min,weather_code&timezone=auto"

        let endpoint = Endpoint(path: path, method: .get)

        do {
            let response = try await networkService.request(
                endpoint: endpoint,
                responseType: ForecastResponseModel.self
            )

            let daily = response.daily

            days = daily.time.indices.map { index in
                DayForecast(
                    dayLabel: Self.dayLabel(from: daily.time[index]),
                    maxTemperature: "\(Int(daily.temperatureMax[index]))°C",
                    minTemperature: "\(Int(daily.temperatureMin[index]))°C",
                    condition: WeatherCodeFormatter.description(for: daily.weatherCode[index])
                )
            }

            onStateChange?(.success)

        } catch {
            print("===== ERROR OPEN METEO (FORECAST) =====")
            print(error)
            print("========================================")

            onStateChange?(.error("No se pudo obtener el pronóstico."))
        }
    }

    private static func dayLabel(from dateString: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"

        guard let date = inputFormatter.date(from: dateString) else {
            return dateString
        }

        let outputFormatter = DateFormatter()
        outputFormatter.locale = Locale(identifier: "es_PE")
        outputFormatter.dateFormat = "EEEE d MMM"

        return outputFormatter.string(from: date).capitalized
    }
}
