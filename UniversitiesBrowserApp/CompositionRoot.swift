import UIKit
import DomainKit
import NetworkKit
import PersistenceKit
import ListingFeature

enum CompositionRoot {

    private enum Config {
        static let baseURL = URL(string: "http://universities.hipolabs.com")!
        static let country = "United Arab Emirates"
    }

    @MainActor
    static func makeRootNavigationController() -> UINavigationController {
        let httpClient = URLSessionHTTPClient()
        let coreDataStack = CoreDataStack()
        let store = UniversityStore(stack: coreDataStack)
        let repository = DefaultUniversityRepository(
            httpClient: httpClient,
            store: store,
            baseURL: Config.baseURL
        )

        let navigationController = UINavigationController()
        navigationController.navigationBar.prefersLargeTitles = true

        let router = AppListingRouter(navigationController: navigationController)
        let listing = ListingModule.build(
            country: Config.country,
            repository: repository,
            router: router
        )
        navigationController.viewControllers = [listing]
        return navigationController
    }
}
