import Foundation

enum InsightSeverity: String, Identifiable {
    case info
    case warn

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .info:
            return "Порада"
        case .warn:
            return "Увага"
        }
    }
}

enum InsightAction: String {
    case openMoney
    case openTime

    var displayName: String {
        switch self {
        case .openMoney:
            return "Відкрити Гроші"
        case .openTime:
            return "Відкрити Час"
        }
    }
}

struct Insight: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let message: String
    let severity: InsightSeverity
    let createdAt: Date
    let action: InsightAction?
}
