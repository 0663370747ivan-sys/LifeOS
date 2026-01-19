import SwiftUI

struct InsightRowView: View {
    let insight: Insight

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: insight.severity == .warn ? "exclamationmark.triangle" : "info.circle")
                .foregroundStyle(insight.severity == .warn ? .orange : .blue)
            VStack(alignment: .leading, spacing: 4) {
                Text(insight.title)
                    .font(.subheadline.bold())
                Text(insight.message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if let action = insight.action {
                Text(action.displayName)
                    .font(.caption)
                    .foregroundStyle(.accent)
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
