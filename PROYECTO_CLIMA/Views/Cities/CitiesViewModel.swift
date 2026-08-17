import Foundation
import CoreData

@MainActor
final class CitiesViewModel {

    private let context: NSManagedObjectContext

    private(set) var cities: [FavoriteCity] = []

    var onCitiesChange: (() -> Void)?

    init(context: NSManagedObjectContext = CoreDataStack.shared.viewContext) {
        self.context = context
    }

    func loadCities() {
        let request = FavoriteCity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]

        do {
            cities = try context.fetch(request)
        } catch {
            print("Error al obtener ciudades:", error)
            cities = []
        }

        onCitiesChange?()
    }

    func addCity(name: String, country: String, latitude: Double, longitude: Double) {
        let city = FavoriteCity(context: context)
        city.id = UUID()
        city.name = name
        city.country = country
        city.latitude = latitude
        city.longitude = longitude
        city.createdAt = Date()

        CoreDataStack.shared.saveContext()
        loadCities()
    }

    func deleteCity(at index: Int) {
        guard cities.indices.contains(index) else { return }

        context.delete(cities[index])
        CoreDataStack.shared.saveContext()
        loadCities()
    }
}
