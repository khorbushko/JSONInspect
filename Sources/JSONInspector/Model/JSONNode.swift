import Foundation

/// An immutable node in the parsed JSON tree.
///
/// Each JSON element — whether a primitive, object, or array — is represented
/// as a `JSONNode`. Nodes form a tree with ``children`` linking parent to child.
/// Identity is derived from the canonical ``jsonPath``, ensuring stability
/// across repeated parses of the same input.
///
/// thanks for idea to https://github.com/varkrishna/JSONViewer
///
public final class JSONNode: Identifiable, Sendable {
    /// Stable identifier derived from ``jsonPath``.
    public let id: String

    /// The key under which this node appears in its parent object,
    /// or `[index]` for array elements. `nil` for the root node.
    public let key: String?

    /// Canonical JSON path from the root (e.g. `$.user.name`, `$.items[0]`).
    public let jsonPath: String

    /// The JSON type of this node's value.
    public let jsonType: JSONType

    /// Zero-based depth in the tree. The root node has depth `0`.
    public let depth: Int

    /// The ``jsonPath`` of the parent node, or `nil` for the root.
    public let parentPath: String?

    /// The raw JSON representation of this node's value.
    public let rawValue: String

    /// A short human-readable representation used for inline display
    /// (e.g. `{3 keys}`, `[2 items]`, or the literal value for primitives).
    public let displayValue: String

    /// Ordered child nodes. Empty for primitive types.
    public let children: [JSONNode]

    /// Number of direct children. Equivalent to `children.count`.
    public let childCount: Int

    /// Whether this node can be expanded (delegates to ``JSONType/isExpandable``).
    public var isExpandable: Bool { jsonType.isExpandable }

    init(
        key: String?,
        jsonPath: String,
        jsonType: JSONType,
        depth: Int,
        parentPath: String?,
        rawValue: String,
        displayValue: String,
        children: [JSONNode]
    ) {
        self.id = jsonPath
        self.key = key
        self.jsonPath = jsonPath
        self.jsonType = jsonType
        self.depth = depth
        self.parentPath = parentPath
        self.rawValue = rawValue
        self.displayValue = displayValue
        self.children = children
        self.childCount = children.count
    }
}

extension JSONNode: Hashable {
    public static func == (lhs: JSONNode, rhs: JSONNode) -> Bool {
        lhs.id == rhs.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
