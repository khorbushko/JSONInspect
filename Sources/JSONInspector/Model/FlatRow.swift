import Foundation

struct FlatRow: Identifiable, Equatable {
    enum Kind: Equatable {
        case node
        case closingBracket(JSONType)
    }

    let id: String
    let node: JSONNode
    let lineNumber: Int
    let kind: Kind

    var isClosingBracket: Bool {
        if case .closingBracket = kind { return true }
        return false
    }

    static func == (lhs: FlatRow, rhs: FlatRow) -> Bool {
        lhs.id == rhs.id && lhs.lineNumber == rhs.lineNumber
    }
}
