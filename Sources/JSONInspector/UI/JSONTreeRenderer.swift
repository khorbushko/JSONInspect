import SwiftUI

struct JSONTreeRenderer: View {
    let rows: [FlatRow]
    let configuration: JSONTreeConfiguration
    let expansionStore: JSONExpansionStore
    let searchEngine: JSONSearchEngine
    @Binding var selectedNodeID: String?
    let scrollTarget: String?

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(rows) { row in
                        JSONRowView(
                            row: row,
                            configuration: configuration,
                            isExpanded: row.isClosingBracket ? false : expansionStore.isExpanded(row.node),
                            isSelected: !row.isClosingBracket && selectedNodeID == row.node.id,
                            isMatchHighlighted: !row.isClosingBracket && searchEngine.matchIDs.contains(row.node.id),
                            isCurrentMatch: !row.isClosingBracket && searchEngine.currentMatch?.id == row.node.id,
                            onToggle: { expansionStore.toggle(row.node) },
                            onSelect: {
                                if !row.isClosingBracket {
                                    selectedNodeID = row.node.id
                                }
                            }
                        )
                        .id(row.id)
                    }
                }
                .padding(.vertical, 4)
            }
            .onChange(of: scrollTarget) { _, target in
                guard let target else { return }
                withAnimation(.easeInOut(duration: 0.25)) {
                    proxy.scrollTo(target, anchor: .center)
                }
            }
        }
    }
}


// MARK: - Previews

#if DEBUG
#Preview("Tree Renderer") {
    @Previewable @State var selectedID: String?
    let objRow = PreviewData.objectRow(childCount: 2)
    let childRow1 = PreviewData.sampleRow(
        key: "child0", path: "$.user.child0", depth: 2,
        rawValue: "\"val0\"", displayValue: "\"val0\""
    )
    let childRow2 = PreviewData.sampleRow(
        key: "child1", path: "$.user.child1", depth: 2,
        rawValue: "\"val1\"", displayValue: "\"val1\""
    )
    let close = PreviewData.closingBracketRow(for: objRow, lineNumber: 4)
    let rows = [
        FlatRow(id: objRow.id, node: objRow.node, lineNumber: 1, kind: .node),
        FlatRow(id: childRow1.id, node: childRow1.node, lineNumber: 2, kind: .node),
        FlatRow(id: childRow2.id, node: childRow2.node, lineNumber: 3, kind: .node),
        close
    ]

    JSONTreeRenderer(
        rows: rows,
        configuration: PreviewData.configuration,
        expansionStore: JSONExpansionStore(),
        searchEngine: JSONSearchEngine(),
        selectedNodeID: $selectedID,
        scrollTarget: nil
    )
    .frame(width: 400, height: 200)
    .background(PreviewData.style.background)
}
#endif
