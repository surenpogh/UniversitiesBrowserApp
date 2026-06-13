import SwiftUI
import DomainKit
import CommonUI

struct ListingView: View {

    @ObservedObject var presenter: ListingPresenter

    var body: some View {
        switch presenter.state {
        case .loading:
            LoadingListView()

        case .empty:
            EmptyStateView(
                title: "No universities",
                message: "There's nothing to show for this country yet."
            )

        case .failed(let message):
            ErrorView(message: message) {
                presenter.retryTapped()
            }

        case .loaded(let universities, let origin):
            list(universities, origin: origin)
        }
    }

    private func list(_ universities: [University], origin: DataOrigin) -> some View {
        List {
            if origin == .cache {
                offlineBanner
                    .listRowSeparator(.hidden)
            }
            ForEach(universities) { university in
                Button {
                    presenter.didSelect(university)
                } label: {
                    UniversityRow(university: university)
                }
                .buttonStyle(.plain)
            }
        }
        .listStyle(.plain)
        .refreshable {
            await presenter.pullToRefresh()
        }
    }

    private var offlineBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "icloud.slash")
            Text("Showing saved data — the server couldn't be reached.")
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(.footnote)
        .foregroundColor(.orange)
        .padding(.vertical, 4)
    }
}

struct UniversityRow: View {

    let university: University

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text(university.name)
                    .font(.headline)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundColor(Color(uiColor: .tertiaryLabel))
                .padding(.top, 4)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }

    private var subtitle: String {
        if let state = university.stateProvince, !state.isEmpty {
            return "\(state), \(university.country)"
        }
        return university.country
    }
}
