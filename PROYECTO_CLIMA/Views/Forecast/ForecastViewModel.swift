import Foundation
import CoreData // Lo necesitamos para borrar a los favoritos de la bd

/*
 ========================================================================
 PROCESO DEL VIEW MODEL
 ========================================================================
 1. Guardamos la ciudad original (Lima) como predeterminada
 2. Si el usuario selecciona un favorito, cambiamos las coordenadas temporalmente
 3. Si el usuario vuelve a la pantalla, usamos resetToDefault() para volver a Lima
 4. Se desliza para borrar la ciudad del CoreData
 ========================================================================
*/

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
   
    // MARK: - Variables de Memoria
    // Guardamos las coordenadas originales para saber siempre cómo volver a "Lima"
    private let defaultCityName: String
    private let defaultLatitude: Double
    private let defaultLongitude: Double
   
    // Variables actuales (las que cambian si tocamos un favorito)
    private(set) var cityName: String
    private var latitude: Double
    private var longitude: Double

    private(set) var days: [DayForecast] = []
    private(set) var favoriteCities: [FavoriteCity] = []

    var onStateChange: ((State) -> Void)?

    // MARK: - Init
    init(cityName: String, latitude: Double, longitude: Double) {
        // Guardamos los datos por defecto (Lima)
        self.defaultCityName = cityName
        self.defaultLatitude = latitude
        self.defaultLongitude = longitude
       
        // Iniciamos los datos actuales con los por defecto
        self.cityName = cityName
        self.latitude = latitude
        self.longitude = longitude
       
        self.networkService = NetworkService(baseURL: AppConfig.openMeteoBaseURL)
    }

    // MARK: - Lógica de Red y Base de Datos

    func fetchForecast() async {
        onStateChange?(.loading)

        let path = "/v1/forecast?latitude=\(latitude)&longitude=\(longitude)&daily=temperature_2m_max,temperature_2m_min,weather_code&timezone=auto"
        let endpoint = Endpoint(path: path, method: .get)

        do {
            let response = try await networkService.request(endpoint: endpoint, responseType: ForecastResponseModel.self)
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
            print("Error:", error)
            onStateChange?(.error("No se pudo obtener el pronóstico."))
        }
    }

    func loadFavorites() {
        let request = FavoriteCity.fetchRequest()
        do {
            favoriteCities = try CoreDataStack.shared.viewContext.fetch(request)
        } catch {
            favoriteCities = []
        }
    }

    func changeCity(name: String, lat: Double, lon: Double) {
        self.cityName = name
        self.latitude = lat
        self.longitude = lon
        Task { await fetchForecast() }
    }
   
    // MARK: - Nuevas Funciones para arreglar los detalles
   
    // 🛠️ Vuelve a cargar el pronóstico de la ciudad original (Lima)
    func resetToDefault() {
        // Solo recargamos si nos movimos a otra ciudad. Si ya estamos en Lima, no gastamos internet.
        if self.cityName != defaultCityName {
            changeCity(name: defaultCityName, lat: defaultLatitude, lon: defaultLongitude)
        }
    }
   
    // 🗑️ Borra una ciudad favorita de la base de datos
    func deleteFavorite(at index: Int) {
        let context = CoreDataStack.shared.viewContext
        let cityToDelete = favoriteCities[index]
       
        context.delete(cityToDelete) // Marcamos para borrar
       
        do {
            try context.save() // Guardamos los cambios
            favoriteCities.remove(at: index) // Lo quitamos de nuestra lista visual
        } catch {
            print("Error al borrar de CoreData: \(error)")
        }
    }

    private static func dayLabel(from dateString: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"
        guard let date = inputFormatter.date(from: dateString) else { return dateString }
        let outputFormatter = DateFormatter()
        outputFormatter.locale = Locale(identifier: "es_PE")
        outputFormatter.dateFormat = "EEEE d MMM"
        return outputFormatter.string(from: date).capitalized
    }
}
