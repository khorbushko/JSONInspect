import Foundation
import Observation

/// Full-text search engine for a ``JSONNode`` tree.
///
/// `JSONSearchEngine` pre-builds a lowercased index of keys, values, and paths
/// for fast case-insensitive search. Searches are cancellable — each new query
/// automatically cancels any in-flight search.
///
/// ```swift
/// let engine = JSONSearchEngine()
/// engine.configure(root: rootNode)
/// engine.search("alice")
/// ```
@Observable
@MainActor
public final class JSONSearchEngine {
    /// The current (trimmed) search query.
    public private(set) var query: String = ""

    /// Nodes matching the current query, in tree traversal order.
    public private(set) var matches: [JSONNode] = []

    /// Zero-based index of the currently focused match, or `-1` when there are no matches.
    public private(set) var currentMatchIndex: Int = -1

    /// Whether a search operation is currently running.
    public private(set) var isSearching: Bool = false

    private var rootNode: JSONNode?
    private var indexCache: [IndexEntry] = []
    private var searchTask: Task<Void, Never>?

    /// The node at ``currentMatchIndex``, or `nil` if no match is selected.
    public var currentMatch: JSONNode? {
        guard currentMatchIndex >= 0, currentMatchIndex < matches.count else { return nil }
        return matches[currentMatchIndex]
    }

    /// Total number of matches for the current query.
    public var matchCount: Int { matches.count }

    /// Set of all matched node IDs, useful for highlighting.
    public var matchIDs: Set<String> {
        Set(matches.map(\.id))
    }

    nonisolated public init() {}

    /// Configures the engine with a root node and rebuilds the search index.
    /// - Parameter root: The root of the JSON tree to index.
    public func configure(root: JSONNode) {
        rootNode = root
        rebuildIndex(root: root)
    }

    /// Performs a case-insensitive search across keys, values, and paths.
    ///
    /// Calling this method cancels any previous in-flight search.
    /// An empty or whitespace-only query clears results immediately.
    /// - Parameter text: The search query text.
    public func search(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        query = trimmed

        searchTask?.cancel()

        guard !trimmed.isEmpty,
                rootNode != nil else {
            matches = []
            currentMatchIndex = -1
            isSearching = false
            return
        }

        isSearching = true

        searchTask = Task { [indexCache] in
            let lowered = trimmed.lowercased()
            let results = indexCache.compactMap { entry -> JSONNode? in
                if Task.isCancelled { return nil }
                if entry.searchableText.contains(lowered) {
                    return entry.node
                }
                return nil
            }

            guard !Task.isCancelled else { return }

            self.matches = results
            self.currentMatchIndex = results.isEmpty ? -1 : 0
            self.isSearching = false
        }
    }

    /// Advances to the next match, wrapping around to the first.
    public func nextMatch() {
        guard !matches.isEmpty else { return }
        currentMatchIndex = (currentMatchIndex + 1) % matches.count
    }

    /// Moves to the previous match, wrapping around to the last.
    public func previousMatch() {
        guard !matches.isEmpty else { return }
        currentMatchIndex = (currentMatchIndex - 1 + matches.count) % matches.count
    }

    /// Clears the query, matches, and cancels any running search.
    public func clearSearch() {
        query = ""
        matches = []
        currentMatchIndex = -1
        isSearching = false
        searchTask?.cancel()
    }

    // MARK: - Indexing

    private func rebuildIndex(root: JSONNode) {
        var entries: [IndexEntry] = []
        buildIndex(node: root, entries: &entries)
        indexCache = entries
    }

    private func buildIndex(node: JSONNode, entries: inout [IndexEntry]) {
        let searchable = buildSearchableText(for: node)
        entries.append(IndexEntry(node: node, searchableText: searchable))
        for child in node.children {
            buildIndex(node: child, entries: &entries)
        }
    }

    private func buildSearchableText(for node: JSONNode) -> String {
        var parts: [String] = []
        if let key = node.key {
            parts.append(key)
        }
        if !node.isExpandable {
            parts.append(node.rawValue)
        }
        parts.append(node.jsonPath)
        return parts.joined(separator: " ").lowercased()
    }
}

private struct IndexEntry: Sendable {
    let node: JSONNode
    let searchableText: String
}
