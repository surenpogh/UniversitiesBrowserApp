import UIKit
import DomainKit
import ListingFeature
import DetailsFeature

@MainActor
final class AppListingRouter: ListingRouting {

    private weak var navigationController: UINavigationController?

    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }

    func showDetails(for university: University, refresher: UniversityRefreshing) {
        guard let navigationController else { return }
        let details = DetailsModule.build(
            university: university,
            refresher: refresher,
            navigationController: navigationController
        )
        navigationController.pushViewController(details, animated: true)
    }
}
