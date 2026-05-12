import Testing
import Foundation
@testable import JSONInspector

@Suite("JSONExpansionStore")
@MainActor
struct JSONExpansionStoreTests {

    // MARK: - Strategies

    @Test("None strategy collapses everything")
    func noneStrategy() async throws {
        let root = try await makeTree()
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .none)

        #expect(!store.isExpanded(root))
    }

    @Test("Root strategy expands only root")
    func rootStrategy() async throws {
        let root = try await makeTree()
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .root)

        #expect(store.isExpanded(root))
        for child in root.children {
            #expect(!store.isExpanded(child))
        }
    }

    @Test("All strategy expands every expandable node")
    func allStrategy() async throws {
        let root = try await makeTree()
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .all)

        #expect(store.isExpanded(root))
        let user = child(of: root, key: "user")!
        #expect(store.isExpanded(user))
        let tags = child(of: user, key: "tags")!
        #expect(store.isExpanded(tags))
    }

    @Test("UpToDepth(0) expands only root")
    func upToDepthZero() async throws {
        let root = try await makeTree()
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .upToDepth(0))

        #expect(store.isExpanded(root))
        let user = child(of: root, key: "user")!
        #expect(!store.isExpanded(user))
    }

    @Test("UpToDepth(1) expands root and depth-1 nodes")
    func upToDepthOne() async throws {
        let root = try await makeTree()
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .upToDepth(1))

        #expect(store.isExpanded(root))
        let user = child(of: root, key: "user")!
        #expect(store.isExpanded(user))
        let tags = child(of: user, key: "tags")!
        #expect(!store.isExpanded(tags))
    }

    @Test("UpToDepth(2) expands three levels")
    func upToDepthTwo() async throws {
        let root = try await makeTree()
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .upToDepth(2))

        let user = child(of: root, key: "user")!
        let tags = child(of: user, key: "tags")!
        #expect(store.isExpanded(tags))
    }

    // MARK: - Toggle

    @Test("Toggle expands then collapses")
    func toggle() async throws {
        let root = try await makeTree()
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .root)

        let user = child(of: root, key: "user")!
        #expect(!store.isExpanded(user))

        store.toggle(user)
        #expect(store.isExpanded(user))

        store.toggle(user)
        #expect(!store.isExpanded(user))
    }

    @Test("Toggle on primitive does nothing")
    func togglePrimitive() async throws {
        let root = try await makeTree()
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .all)

        let user = child(of: root, key: "user")!
        let name = child(of: user, key: "name")!
        store.toggle(name)
        #expect(!store.isExpanded(name))
    }

    // MARK: - Expand / Collapse Individual

    @Test("Expand sets node to expanded")
    func expandIndividual() async throws {
        let root = try await makeTree()
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .none)

        store.expand(root)
        #expect(store.isExpanded(root))
    }

    @Test("Expand on primitive does nothing")
    func expandPrimitive() async throws {
        let root = try await parse(#"{"x": 1}"#)
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .root)

        let x = root.children.first!
        store.expand(x)
        #expect(!store.isExpanded(x))
    }

    @Test("Collapse sets node to collapsed")
    func collapseIndividual() async throws {
        let root = try await makeTree()
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .root)

        #expect(store.isExpanded(root))
        store.collapse(root)
        #expect(!store.isExpanded(root))
    }

    // MARK: - Expand All / Collapse All

    @Test("ExpandAll expands every expandable")
    func expandAll() async throws {
        let root = try await makeTree()
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .none)

        store.expandAll()

        #expect(store.isExpanded(root))
        let user = child(of: root, key: "user")!
        #expect(store.isExpanded(user))
        let tags = child(of: user, key: "tags")!
        #expect(store.isExpanded(tags))
    }

    @Test("CollapseAll collapses everything")
    func collapseAll() async throws {
        let root = try await makeTree()
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .all)

        store.collapseAll()

        #expect(!store.isExpanded(root))
        let user = child(of: root, key: "user")!
        #expect(!store.isExpanded(user))
    }

    // MARK: - Expand Path To Node

    @Test("ExpandPathToNode expands ancestors only")
    func expandPathToNode() async throws {
        let root = try await makeTree()
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .none)

        let user = child(of: root, key: "user")!
        let tags = child(of: user, key: "tags")!
        let firstTag = tags.children[0]

        store.expandPathToNode(firstTag)

        #expect(store.isExpanded(root))
        #expect(store.isExpanded(user))
        #expect(store.isExpanded(tags))
    }

    @Test("ExpandPaths expands ancestors for multiple nodes")
    func expandPaths() async throws {
        let root = try await parse(#"{"a": {"x": 1}, "b": {"y": 2}}"#)
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .none)

        let a = child(of: root, key: "a")!
        let x = child(of: a, key: "x")!
        let b = child(of: root, key: "b")!
        let y = child(of: b, key: "y")!

        store.expandPaths(to: [x, y])

        #expect(store.isExpanded(root))
        #expect(store.isExpanded(a))
        #expect(store.isExpanded(b))
    }

    // MARK: - Flattened Rows

    @Test("Collapsed root yields single row")
    func flattenCollapsed() async throws {
        let root = try await makeTree()
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .none)

        let rows = store.flattenedRows(root: root)
        #expect(rows.count == 1)
        #expect(rows[0].lineNumber == 1)
        #expect(!rows[0].isClosingBracket)
    }

    @Test("Expanded root adds children + closing bracket")
    func flattenExpandedRoot() async throws {
        let root = try await makeTree()
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .root)

        let rows = store.flattenedRows(root: root)
        // root + user + closing = 3
        #expect(rows.count == 3)
        #expect(rows.last!.isClosingBracket)
    }

    @Test("Fully expanded tree flattens all nodes + closing brackets")
    func flattenFullyExpanded() async throws {
        let root = try await parse(#"{"a": {"b": 1}}"#)
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .all)

        let rows = store.flattenedRows(root: root)
        // $ -> {a} -> {b: 1} -> close(a) -> close($)
        // root(node) + a(node) + b(node) + close(a) + close(root) = 5
        #expect(rows.count == 5)
    }

    @Test("Line numbers are sequential")
    func lineNumbersSequential() async throws {
        let root = try await parse(#"{"a": 1, "b": 2, "c": 3}"#)
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .root)

        let rows = store.flattenedRows(root: root)
        for (index, row) in rows.enumerated() {
            #expect(row.lineNumber == index + 1)
        }
    }

    @Test("Closing bracket row references parent node")
    func closingBracketNode() async throws {
        let root = try await parse(#"{"a": 1}"#)
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .root)

        let rows = store.flattenedRows(root: root)
        let closing = rows.last!
        #expect(closing.isClosingBracket)
        #expect(closing.node.id == root.id)
    }

    @Test("Closing bracket ID ends with .__close")
    func closingBracketID() async throws {
        let root = try await parse(#"{"a": 1}"#)
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .root)

        let rows = store.flattenedRows(root: root)
        let closing = rows.last!
        #expect(closing.id.hasSuffix(".__close"))
    }

    @Test("Reconfigure resets expansion state")
    func reconfigureResets() async throws {
        let root = try await makeTree()
        let store = JSONExpansionStore()
        store.configure(root: root, strategy: .all)

        store.configure(root: root, strategy: .none)
        #expect(!store.isExpanded(root))
    }

    // MARK: - Helpers

    private func makeTree() async throws -> JSONNode {
        try await parse(#"{"user": {"name": "Alice", "tags": ["a", "b"]}}"#)
    }

    private func parse(_ json: String) async throws -> JSONNode {
        try await JSONTreeParser().parse(json)
    }

    private func child(of node: JSONNode, key: String) -> JSONNode? {
        node.children.first { $0.key == key }
    }
}
