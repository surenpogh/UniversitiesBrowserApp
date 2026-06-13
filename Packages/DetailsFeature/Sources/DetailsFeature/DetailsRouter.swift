import UIKit

@MainActor
protocol DetailsRouting: AnyObject {
    func close()
}

final class DetailsRouter: DetailsRouting {

    private weak var navigationController: UINavigationController?

    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }

    func close() {
        navigationController?.popViewController(animated: true)
    }
}
