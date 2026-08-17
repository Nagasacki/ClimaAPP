import Foundation

struct ForecastResponseModel: Decodable {
    let daily: DailyForecast
}

struct DailyForecast: Decodable {

    let time: [String]
    let temperatureMax: [Double]
    let temperatureMin: [Double]
    let weatherCode: [Int]

    enum CodingKeys: String, CodingKey {
        case time
        case temperatureMax = "temperature_2m_max"
        case temperatureMin = "temperature_2m_min"
        case weatherCode = "weather_code"
    }
}
