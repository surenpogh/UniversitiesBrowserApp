import UIKit
import DomainKit

public enum DetailsModule {

    @MainActor
    public static func build(
        university: University,
        refresher: UniversityRefreshing,
        navigationController: UINavigationController
    ) -> UIViewController {
        let router = DetailsRouter(navigationController: navigationController)
        let interactor = DetailsInteractor(universityID: university.id, refresher: refresher)
        let presenter = DetailsPresenter(university: university, interactor: interactor, router: router)
        return DetailsViewController(presenter: presenter)
    }
}
