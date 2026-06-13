import UIKit
import SwiftUI
import Combine

final class DetailsViewController: UIViewController {

    private let presenter: DetailsPresenter
    private var cancellables = Set<AnyCancellable>()

    private lazy var refreshButton = UIBarButtonItem(
        title: "Refresh",
        style: .plain,
        target: self,
        action: #selector(refreshTapped)
    )

    init(presenter: DetailsPresenter) {
        self.presenter = presenter
        super.init(nibName: nil, bundle: nil)
        title = "Details"
        navigationItem.largeTitleDisplayMode = .never
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        navigationItem.rightBarButtonItem = refreshButton
        embedContent()
        bindRefreshingState()
    }

    private func embedContent() {
        let hosting = UIHostingController(rootView: DetailsView(presenter: presenter))
        addChild(hosting)
        hosting.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hosting.view)
        NSLayoutConstraint.activate([
            hosting.view.topAnchor.constraint(equalTo: view.topAnchor),
            hosting.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hosting.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            hosting.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        hosting.didMove(toParent: self)
    }

    private func bindRefreshingState() {
        presenter.$isRefreshing
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isRefreshing in
                guard let self else { return }
                if isRefreshing {
                    let spinner = UIActivityIndicatorView(style: .medium)
                    spinner.startAnimating()
                    self.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: spinner)
                } else {
                    self.navigationItem.rightBarButtonItem = self.refreshButton
                }
            }
            .store(in: &cancellables)
    }

    @objc private func refreshTapped() {
        presenter.refreshTapped()
    }
}
