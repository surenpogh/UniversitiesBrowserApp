import SwiftUI

public struct LoadingListView: View {

    private let rows: Int

    public init(rows: Int = 8) {
        self.rows = rows
    }

    public var body: some View {
        VStack(spacing: 20) {
            ForEach(0..<rows, id: \.self) { _ in
                VStack(alignment: .leading, spacing: 8) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(uiColor: .systemGray5))
                        .frame(height: 16)
                        .frame(maxWidth: .infinity)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(uiColor: .systemGray5))
                        .frame(width: 140, height: 12)
                }
            }
            Spacer(minLength: 0)
        }
        .padding()
        .shimmering()
        .accessibilityLabel("Loading")
    }
}

// MARK: - Shimmer

public extension View {
    func shimmering() -> some View {
        modifier(ShimmerModifier())
    }
}

struct ShimmerModifier: ViewModifier {

    @State private var dimmed = false

    func body(content: Content) -> some View {
        content
            .opacity(dimmed ? 0.45 : 1.0)
            .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: dimmed)
            .onAppear { dimmed = true }
    }
}
