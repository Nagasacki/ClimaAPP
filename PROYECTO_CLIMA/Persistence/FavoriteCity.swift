import Foundation
import CoreData

@objc(FavoriteCity)
final class FavoriteCity: NSManagedObject {
}

extension FavoriteCity {

    @nonobjc class func fetchRequest() -> NSFetchRequest<FavoriteCity> {
        NSFetchRequest<FavoriteCity>(entityName: "FavoriteCity")
    }

    @NSManaged var id: UUID?
    @NSManaged var name: String?
    @NSManaged var country: String?
    @NSManaged var latitude: Double
    @NSManaged var longitude: Double
    @NSManaged var createdAt: Date?
}

extension FavoriteCity: Identifiable {
}
