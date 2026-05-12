import Foundation
import Observation

/// Manages the expand/collapse state for nodes in a ``JSONNode`` tree.
///
/// `JSONExpansionStore` is `@Observable` and bound to `@MainActor`,
/// so SwiftUI views automatically react to expansion changes.
/// The original node model is never mutated — expansion state is tracked
/// externally via node IDs.
///
/// ```swift
/// let store = JSONExpansionStore()
/// store.configure(root: rootNode, strategy: .root)
/// store.toggle(someNode)
/// ```
@Observable
@MainActor
public final class JSONExpansionStore {
    private var expandedIDs: Set<String> = []
    private var rootNode: JSONNode?

    nonisolated public init() {}

    /// Configures the store with a new root and applies the given expansion strategy.
    ///
    /// Calling this method resets all previous expansion state.
    /// - Parameters:
    ///   - root: The root node of the JSON tree.
    ///   - strategy: The initial expansion behavior to apply.
    public func configure(root: JSONNode, strategy: ExpansionStrategy = .root) {
        rootNode = root
        expandedIDs.removeAll()
        switch strategy {
            case .none:
                break
            case .root:
                expandedIDs.insert(root.id)
            case .all:
                expandAll(node: root)
            case .upToDepth(let maxDepth):
                expandUpToDepth(node: root, maxDepth: maxDepth)
        }
    }

    /// Returns whether the given node is currently expanded.
    public func isExpanded(_ node: JSONNode) -> Bool {
        expandedIDs.contains(node.id)
    }

    /// Toggles the expansion state of an expandable node. No-op for primitives.
    public func toggle(_ node: JSONNode) {
        guard node.isExpandable else { return }
        if expandedIDs.contains(node.id) {
            expandedIDs.remove(node.id)
        } else {
            expandedIDs.insert(node.id)
        }
    }

    /// Expands a single node. No-op for primitives.
    public func expand(_ node: JSONNode) {
        guard node.isExpandable else { return }
        expandedIDs.insert(node.id)
    }

    /// Collapses a single node.
    public func collapse(_ node: JSONNode) {
        expandedIDs.remove(node.id)
    }

    /// Recursively expands every expandable node in the tree.
    public func expandAll() {
        guard let root = rootNode else { return }
        expandAll(node: root)
    }

    /// Collapses every node in the tree.
    public func collapseAll() {
        expandedIDs.removeAll()
    }

    /// Expands all ancestor nodes on the path from root to `node`,
    /// making `node` visible without scrolling.
    public func expandPathToNode(_ node: JSONNode) {
        guard let root = rootNode else { return }
        let ancestors = findAncestors(of: node, in: root)
        for ancestor in ancestors {
            expandedIDs.insert(ancestor.id)
        }
    }

    /// Expands ancestor paths for multiple nodes at once.
    public func expandPaths(to nodes: [JSONNode]) {
        guard let root = rootNode else { return }
        for node in nodes {
            let ancestors = findAncestors(of: node, in: root)
            for ancestor in ancestors {
                expandedIDs.insert(ancestor.id)
            }
        }
    }

    // MARK: - Flat Row Generation

    /// Flattens the tree into an ordered list of ``FlatRow`` values
    /// respecting the current expansion state. Closing bracket rows
    /// are inserted after the last child of each expanded container.
    func flattenedRows(root: JSONNode) -> [FlatRow] {
        var rows: [FlatRow] = []
        var lineNumber = 1
        flattenRecursive(node: root, rows: &rows, lineNumber: &lineNumber)
        return rows
    }

    private func flattenRecursive(
        node: JSONNode,
        rows: inout [FlatRow],
        lineNumber: inout Int
    ) {
        rows.append(FlatRow(id: node.id, node: node, lineNumber: lineNumber, kind: .node))
        lineNumber += 1
        if node.isExpandable && expandedIDs.contains(node.id) {
            for child in node.children {
                flattenRecursive(node: child, rows: &rows, lineNumber: &lineNumber)
            }
            let closingID = node.id + ".__close"
            rows.append(FlatRow(id: closingID, node: node, lineNumber: lineNumber, kind: .closingBracket(node.jsonType)))
            lineNumber += 1
        }
    }

    // MARK: - Private Helpers

    private func expandAll(node: JSONNode) {
        if node.isExpandable {
            expandedIDs.insert(node.id)
            for child in node.children {
                expandAll(node: child)
            }
        }
    }

    private func expandUpToDepth(node: JSONNode, maxDepth: Int) {
        guard node.depth <= maxDepth, node.isExpandable else { return }
        expandedIDs.insert(node.id)
        for child in node.children {
            expandUpToDepth(node: child, maxDepth: maxDepth)
        }
    }

    private func findAncestors(of target: JSONNode, in current: JSONNode) -> [JSONNode] {
        if current.id == target.id { return [current] }
        for child in current.children {
            let path = findAncestors(of: target, in: child)
            if !path.isEmpty {
                return [current] + path
            }
        }
        return []
    }
}

/// Defines how nodes should be expanded when a tree is first configured.
public enum ExpansionStrategy: Sendable, Equatable {
    /// All nodes remain collapsed.
    case none
    /// Only the root node is expanded.
    case root
    /// Every expandable node is expanded recursively.
    case all
    /// Nodes are expanded down to the given depth (inclusive).
    case upToDepth(Int)
}
