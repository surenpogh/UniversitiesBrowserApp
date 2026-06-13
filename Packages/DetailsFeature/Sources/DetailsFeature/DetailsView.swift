import SwiftUI
import DomainKit

struct DetailsView: View {

    @ObservedObject var presenter: DetailsPresenter

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let message = presenter.infoMessage {
                    infoBanner(message)
                }

                Text(presenter.university.name)
                    .font(.title2.weight(.bold))
                    .fixedSize(horizontal: false, vertical: true)

                infoSection
                linksSection
            }
            .padding()
        }
    }

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            InfoRow(label: "Country", value: presenter.university.country)
            if let state = presenter.university.stateProvince, !state.isEmpty {
                InfoRow(label: "State / Province", value: state)
            }
            InfoRow(label: "Country Code", value: presenter.university.alphaTwoCode)
            if !presenter.university.domains.isEmpty {
                InfoRow(label: "Domains", value: presenter.university.domains.joined(separator: "\n"))
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemBackground))
        .cornerRadius(12)
    }

    @ViewBuilder
    private var linksSection: some View {
        let links = presenter.university.webPages.compactMap { URL(string: $0) }
        if !links.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("Web Pages")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.secondary)
                ForEach(links, id: \.absoluteString) { url in
                    Link(url.absoluteString, destination: url)
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(uiColor: .secondarySystemBackground))
            .cornerRadius(12)
        }
    }

    private func infoBanner(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle")
            Text(message)
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(.footnote)
        .foregroundColor(.orange)
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.1))
        .cornerRadius(8)
    }
}

private struct InfoRow: View {

    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
