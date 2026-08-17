
import Foundation

struct WeatherResponseModel: Decodable {

    let latitude: Double
    let longitude: Double
    let current: CurrentWeather
}

struct CurrentWeather: Decodable {

    let temperature2m: Double
    let relativeHumidity2m: Int
    let apparentTemperature: Double
    let weatherCode: Int
    let windSpeed10m: Double

    enum CodingKeys: String, CodingKey {

        case temperature2m = "temperature_2m"

        case relativeHumidity2m =
            "relative_humidity_2m"

        case apparentTemperature =
            "apparent_temperature"

        case weatherCode =
            "weather_code"

        case windSpeed10m =
            "wind_speed_10m"
    }
}
