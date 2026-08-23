import Foundation
import CoreData

// ==========================================
//      MODELOS PARA LA API DE BÚSQUEDA
// ==========================================
// Estas estructuras (structs) sirven como "moldes" para traducir
// el texto en formato JSON que nos devuelve internet a objetos de Swift.
// Codable/Decodable es el protocolo de Apple que hace esta traducción mágicamente.

struct GeocodingResponse: Decodable {
    let results: [GeocodingResult]?
}

struct GeocodingResult: Decodable {
    let id: Int
    let name: String
    let country: String?
    let latitude: Double
    let longitude: Double
}

// ==========================================
//      VIEW MODEL PRINCIPAL
// ==========================================
// @MainActor asegura que cualquier cambio visual que se dispare
// desde aquí ocurra en el "Hilo Principal" (Main Thread), que es
// una regla estricta de Apple para actualizar la interfaz gráfica.

@MainActor
final class CitiesViewModel {

    // NSManagedObjectContext es la "libreta de apuntes" de CoreData.
    // Todo lo que queramos guardar, borrar o leer de la base de datos local del iPhone pasa por aquí.
    private let context: NSManagedObjectContext

    // Lista de ciudades guardadas en la base de datos (Favoritos)
    private(set) var cities: [FavoriteCity] = []
   
    // Lista de resultados temporales cuando el usuario está escribiendo en el buscador
    private(set) var searchResults: [GeocodingResult] = []

    // Estos "closures" (funciones guardadas en variables) son como un timbre.
    // El ViewModel los "toca" para avisarle al ViewController que los datos cambiaron y debe recargar la pantalla.
    var onCitiesChange: (() -> Void)?
    var onSearchResultsChange: (() -> Void)?

    init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
    }

    // MARK: - Core Data (Favoritos)

    func loadCities() {
        // FetchRequest es una consulta a la base de datos.
        let request = FavoriteCity.fetchRequest()
        // SortDescriptor ordena los resultados. Aquí los ordenamos por fecha de creación (el más viejo primero).
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]

        do {
            cities = try context.fetch(request)
        } catch {
            print("Error al obtener ciudades:", error)
            cities = []
        }
        // Tocamos el timbre para que la tabla se actualice
        onCitiesChange?()
    }

    func addCity(name: String, country: String, latitude: Double, longitude: Double) {
        // Creamos un nuevo objeto en nuestra "libreta" de CoreData
        let city = FavoriteCity(context: context)
        city.id = UUID() // UUID genera un código único mundialmente
        city.name = name
        city.country = country
        city.latitude = latitude
        city.longitude = longitude
        city.createdAt = Date() // Fecha actual

        // Guardamos los cambios permanentemente
        CoreDataStack.shared.saveContext()
        loadCities() // Recargamos la lista
    }

    func deleteCity(at index: Int) {
        // Verificamos que el índice no esté fuera de rango para evitar que la app explote (Crash)
        guard cities.indices.contains(index) else { return }

        // Borramos de la libreta y guardamos
        context.delete(cities[index])
        CoreDataStack.shared.saveContext()
        loadCities()
    }

    // MARK: - API de Búsqueda (Internet)

    func searchCities(query: String) {
        // Si el usuario borra el texto, vaciamos los resultados
        guard !query.isEmpty else {
            self.searchResults = []
            self.onSearchResultsChange?()
            return
        }

        // addingPercentEncoding convierte los espacios en "%20" para que sea una URL válida en internet
        guard let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://geocoding-api.open-meteo.com/v1/search?name=\(encodedQuery)&count=10&language=es&format=json") else {
            return
        }

        // Task crea una tarea asíncrona (en segundo plano) para no congelar la pantalla mientras internet responde
        Task {
            do {
                // URLSession es el navegador interno de Apple. Aquí pedimos los datos a la URL.
                let (data, _) = try await URLSession.shared.data(from: url)
                // JSONDecoder transforma el texto de internet (JSON) en nuestros objetos GeocodingResponse
                let response = try JSONDecoder().decode(GeocodingResponse.self, from: data)
               
                self.searchResults = response.results ?? []
                self.onSearchResultsChange?() // Avisamos que hay nuevos resultados
            } catch {
                print("Error buscando ciudades: \(error)")
                self.searchResults = []
                self.onSearchResultsChange?()
            }
        }
    }
}
