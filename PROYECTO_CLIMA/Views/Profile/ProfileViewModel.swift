import Foundation
import CoreData

final class ProfileViewModel {

    let userEmail: String

    init(userEmail: String) {
        self.userEmail = userEmail
    }

    var favoriteCitiesCount: Int {
        let request = FavoriteCity.fetchRequest()

        do {
            return try CoreDataStack.shared.viewContext.count(for: request)
        } catch {
            print("Error contando ciudades favoritas:", error)
            return 0
        }
    }
}
