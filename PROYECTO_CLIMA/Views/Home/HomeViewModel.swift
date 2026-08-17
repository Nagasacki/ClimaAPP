
import Foundation

@MainActor
final class HomeViewModel {

   

    enum State {

        case idle
        case loading
        case success
        case error(String)
    }


    

    struct WeatherSummary {

        let city: String
        let country: String

        let temperature: String
        let condition: String
        let feelsLike: String

        let humidity: String
        let wind: String
    }


   

    private let networkService: NetworkService

    private(set) var weather: WeatherSummary?

    var onStateChange: ((State) -> Void)?


    // MARK: - Init

    init() {

        networkService = NetworkService(
            baseURL: AppConfig.openMeteoBaseURL
        )
    }


 

    func fetchWeather() async {

        updateState(.loading)

            let latitude = AppConfig.defaultCityLatitude
            let longitude = AppConfig.defaultCityLongitude

        let path =
            "/v1/forecast?latitude=\(latitude)&longitude=\(longitude)&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m&timezone=auto"

        let endpoint = Endpoint(
            path: path,
            method: .get
        )

        do {

            let response = try await networkService.request(
                endpoint: endpoint,
                responseType: WeatherResponseModel.self
            )

            let current = response.current

            weather = WeatherSummary(

                city: AppConfig.defaultCityName,

                country: AppConfig.defaultCityCountry,

                temperature:
                    "\(Int(current.temperature2m))°C",

                condition:
                    weatherDescription(
                        code: current.weatherCode
                    ),

                feelsLike:
                    "\(Int(current.apparentTemperature))°C",

                humidity:
                    "\(current.relativeHumidity2m)%",

                wind:
                    "\(Int(current.windSpeed10m)) km/h"
            )

            updateState(.success)

        } catch {
            print("===== ERROR OPEN METEO =====")
            print(error)
            print("============================")

            updateState(
                .error("No se pudo obtener el clima.")
            )
        }
    }


   

    private func weatherDescription(
        code: Int
    ) -> String {

        WeatherCodeFormatter.description(for: code)
    }


  

    private func updateState(
        _ state: State
    ) {

        onStateChange?(state)
    }
}
