import SwiftUI

/// A full-featured SwiftUI JSON inspector view.
///
/// `JSONTreeView` parses JSON input into a navigable, searchable, and
/// expandable tree with syntax highlighting, breadcrumb navigation,
/// and JSON path filtering.
///
/// ```swift
/// JSONTreeView(json: jsonString)
///
/// JSONTreeView(
///     json: jsonString,
///     configuration: .init(style: .build(.monokai), localization: .uk),
///     searchEngine: searchEngine,
///     expansionStore: expansionStore
/// )
/// ```
@MainActor
public struct JSONTreeView: View {
    private let jsonInput: JSONInput
    private let configuration: JSONTreeConfiguration
    @Bindable private var searchEngine: JSONSearchEngine
    @Bindable private var expansionStore: JSONExpansionStore

    @State private var rootNode: JSONNode?
    @State private var rows: [FlatRow] = []
    @State private var selectedNodeID: String?
    @State private var scrollTarget: String?
    @State private var parseError: JSONParserError?
    @State private var isLoading = true
    @State private var totalNodeCount = 0
    @State private var pathFilterInput: String = ""
    @FocusState private var isSearchFieldFocused: Bool
    @FocusState private var isPathFieldFocused: Bool

    private var style: JSONTreeViewStyle { configuration.style }
    private var loc: JSONTreeLocalization { configuration.localization }

    /// Creates a JSON tree view from a JSON string.
    /// - Parameters:
    ///   - jsonString: A UTF-8 JSON string to parse and display.
    ///   - configuration: Display and behavior options.
    ///   - searchEngine: Shared search engine for external control.
    ///   - expansionStore: Shared expansion store for external control.
    public init(
        json jsonString: String,
        configuration: JSONTreeConfiguration = .default,
        searchEngine: JSONSearchEngine = .init(),
        expansionStore: JSONExpansionStore = .init()
    ) {
        self.jsonInput = .string(jsonString)
        self.configuration = configuration
        self.searchEngine = searchEngine
        self.expansionStore = expansionStore
    }

    /// Creates a JSON tree view from raw JSON data.
    /// - Parameters:
    ///   - data: JSON data to parse and display.
    ///   - configuration: Display and behavior options.
    ///   - searchEngine: Shared search engine for external control.
    ///   - expansionStore: Shared expansion store for external control.
    public init(
        data: Data,
        configuration: JSONTreeConfiguration = .default,
        searchEngine: JSONSearchEngine = .init(),
        expansionStore: JSONExpansionStore = .init()
    ) {
        self.jsonInput = .data(data)
        self.configuration = configuration
        self.searchEngine = searchEngine
        self.expansionStore = expansionStore
    }

    public var body: some View {
        VStack(spacing: 0) {
            searchBar
            toolbar
            Divider()
            contentArea
            Divider()
            breadcrumb
            Divider()
            pathInput
        }
        .background(style.background)
        .task(id: jsonInput.id) { await loadJSON() }
        .onChange(of: searchEngine.currentMatch?.id) { _, matchID in
            handleMatchNavigation(matchID: matchID)
        }
        .onChange(of: pathFilterInput) { _, newPath in
            handlePathFilterChanged(newPath)
        }
        .keyboardShortcut(
            "f", modifiers: .command,
            action: { isSearchFieldFocused = true }
        )
    }

    // MARK: - Subviews

    private var searchBar: some View {
        JSONSearchBar(
            style: style,
            localization: loc,
            searchEngine: searchEngine,
            isSearchFieldFocused: $isSearchFieldFocused
        )
    }

    private var toolbar: some View {
        JSONToolbar(
            style: style,
            localization: loc,
            expansionStore: expansionStore,
            nodeCount: totalNodeCount
        )
    }

    @ViewBuilder
    private var contentArea: some View {
        if isLoading {
            loadingView
        } else if let error = parseError {
            errorView(error)
        } else if let displayRoot {
            treeContent(root: displayRoot)
        }
    }

    private var loadingView: some View {
        VStack(spacing: 12) {
            ProgressView()
            Text(loc.parsingJSON)
                .font(style.font)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func errorView(_ error: JSONParserError) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 32))
                .foregroundStyle(.red)
            Text(error.localizedDescription)
                .font(style.font)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func treeContent(root: JSONNode) -> some View {
        JSONTreeRenderer(
            rows: expansionStore.flattenedRows(root: root),
            configuration: configuration,
            expansionStore: expansionStore,
            searchEngine: searchEngine,
            selectedNodeID: $selectedNodeID,
            scrollTarget: scrollTarget
        )
    }

    private var breadcrumb: some View {
        JSONBreadcrumbView(
            path: selectedNodePath,
            style: style,
            localization: loc,
            onApplyPath: { path in
                pathFilterInput = path
                isPathFieldFocused = true
            }
        )
    }

    private var pathInput: some View {
        JSONPathInputView(
            style: style,
            localization: loc,
            isFocused: $isPathFieldFocused,
            pathInput: $pathFilterInput,
            resolvedNode: resolvedFilterNode
        )
    }

    // MARK: - Path Filtering

    private var resolvedFilterNode: JSONNode? {
        guard !pathFilterInput.isEmpty, let root = rootNode else { return nil }
        return JSONPathResolver.resolveToDisplayNode(pathFilterInput, in: root)
    }

    private var displayRoot: JSONNode? {
        guard let root = rootNode else { return nil }
        if pathFilterInput.isEmpty { return root }
        return resolvedFilterNode ?? root
    }

    private var isWildcardResult: Bool {
        pathFilterInput.contains("[*]")
    }

    private func handlePathFilterChanged(_ newPath: String) {
        guard let root = rootNode else { return }
        if newPath.isEmpty {
            expansionStore.configure(root: root, strategy: configuration.expansionStrategy)
            return
        }
        if let target = JSONPathResolver.resolveToDisplayNode(newPath, in: root) {
            let strategy: ExpansionStrategy = isWildcardResult ? .all : .root
            expansionStore.configure(root: target, strategy: strategy)
            selectedNodeID = target.id
            scrollTarget = target.id
        }
    }

    // MARK: - Data Loading

    private func loadJSON() async {
        isLoading = true
        parseError = nil

        let parser = JSONTreeParser()

        do {
            let node: JSONNode
            switch jsonInput {
            case .string(let str):
                node = try await parser.parse(str)
            case .data(let data):
                node = try await parser.parse(data)
            }

            rootNode = node
            totalNodeCount = countNodes(node)
            expansionStore.configure(root: node, strategy: configuration.expansionStrategy)
            searchEngine.configure(root: node)
        } catch let error as JSONParserError {
            parseError = error
        } catch {
            parseError = .invalidJSON(error)
        }

        isLoading = false
    }

    private func countNodes(_ node: JSONNode) -> Int {
        1 + node.children.reduce(0) { $0 + countNodes($1) }
    }

    // MARK: - Navigation

    private func handleMatchNavigation(matchID: String?) {
        guard let matchID, let root = displayRoot else { return }
        if let matchNode = findNode(byID: matchID, in: root) {
            expansionStore.expandPathToNode(matchNode)
        }
        scrollTarget = matchID
    }

    private func findNode(byID id: String, in node: JSONNode) -> JSONNode? {
        if node.id == id { return node }
        for child in node.children {
            if let found = findNode(byID: id, in: child) { return found }
        }
        return nil
    }

    private var selectedNodePath: String? {
        guard let selectedNodeID, let root = rootNode else { return nil }
        return findNode(byID: selectedNodeID, in: root)?.jsonPath
    }
}

// MARK: - Input Type

private enum JSONInput {
    case string(String)
    case data(Data)

    var id: String {
        switch self {
        case .string(let s): "str_\(s.hashValue)"
        case .data(let d): "data_\(d.hashValue)"
        }
    }
}

// MARK: - Previews

#if DEBUG
#Preview("JSON Tree — Dark") {
    JSONTreeView(json: PreviewData.sampleJSON)
        .frame(width: 500, height: 600)
}

#Preview("JSON Tree — Light") {
    JSONTreeView(
        json: PreviewData.sampleJSON,
        configuration: JSONTreeConfiguration(
            style: .build(.xcodeLight)
        )
    )
    .frame(width: 500, height: 600)
}

#Preview("JSON Tree — Monokai") {
    JSONTreeView(
        json: PreviewData.sampleJSON,
        configuration: JSONTreeConfiguration(
            style: .build(.monokai)
        )
    )
    .frame(width: 500, height: 600)
}

#Preview("JSON Tree — Ukrainian") {
    JSONTreeView(
        json: PreviewData.sampleJSON,
        configuration: JSONTreeConfiguration(
            localization: .uk
        )
    )
    .frame(width: 500, height: 600)
}
#endif

// MARK: - Keyboard Shortcut Helper

private extension View {
    func keyboardShortcut(
        _ key: KeyEquivalent,
        modifiers: EventModifiers,
        action: @escaping () -> Void
    ) -> some View {
        self.background(
            Button("") { action() }
                .keyboardShortcut(key, modifiers: modifiers)
                .frame(width: 0, height: 0)
                .opacity(0)
        )
    }
}
