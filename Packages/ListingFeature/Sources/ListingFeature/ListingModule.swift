import UIKit
import DomainKit

public enum ListingModule {

    @MainActor
    public static func build(
        country: String,
        repository: UniversityRepository,
        router: ListingRouting
    ) -> UIViewController {
        let interactor = ListingInteractor(country: country, repository: repository)
        let presenter = ListingPresenter(interactor: interactor, router: router)
        interactor.output = presenter
        return ListingViewController(presenter: presenter, title: country)
    }
}
