import Foundation

/// Represents the type of a JSON value in the parsed tree.
public enum JSONType: Sendable, Hashable {
    /// A JSON object (`{}`), containing key-value pairs.
    case object
    /// A JSON array (`[]`), containing ordered elements.
    case array
    /// A JSON string value.
    case string
    /// A JSON numeric value (integer or floating-point).
    case number
    /// A JSON boolean value (`true` or `false`).
    case bool
    /// A JSON `null` literal.
    case null

    /// Human-readable name of the type suitable for display in UI.
    public var displayName: String {
        switch self {
            case .object: "Object"
            case .array: "Array"
            case .string: "String"
            case .number: "Number"
            case .bool: "Bool"
            case .null: "Null"
        }
    }

    /// Whether this type supports expand/collapse (objects and arrays).
    public var isExpandable: Bool {
        self == .object || self == .array
    }
}
