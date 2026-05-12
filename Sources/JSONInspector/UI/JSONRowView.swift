import SwiftUI

struct JSONRowView: View {
    let row: FlatRow
    let configuration: JSONTreeConfiguration
    let isExpanded: Bool
    let isSelected: Bool
    let isMatchHighlighted: Bool
    let isCurrentMatch: Bool
    let onToggle: () -> Void
    let onSelect: () -> Void

    @State private var isHovered = false

    private var node: JSONNode { row.node }
    private var style: JSONTreeViewStyle { configuration.style }
    private var loc: JSONTreeLocalization { configuration.localization }

    var body: some View {
        HStack(spacing: 0) {
            if configuration.showLineNumbers {
                lineNumberColumn
            }
            if row.isClosingBracket {
                closingBracketRow
            } else {
                contentRow
            }
        }
        .frame(height: style.rowHeight)
        .background(rowBackground)
        .onHoverIfAvailable { isHovered = $0 }
        .contentShape(Rectangle())
        .onTapGesture { onSelect() }
        .contextMenu { contextMenuItems }
    }

    // MARK: - Line Number

    private var lineNumberColumn: some View {
        Text("\(row.lineNumber)")
            .font(style.lineNumberFont)
            .foregroundStyle(style.lineNumberForeground)
            .frame(width: style.lineNumberWidth, alignment: .trailing)
            .padding(.trailing, 8)
            .background(style.lineNumberBackground)
    }

    // MARK: - Content

    private var contentRow: some View {
        HStack(spacing: 0) {
            indentGuides
            disclosureArea
            nodeContent
            Spacer(minLength: 0)
        }
        .padding(.trailing, 8)
    }

    // MARK: - Closing Bracket

    private var closingBracketRow: some View {
        HStack(spacing: 0) {
            indentGuides
            Spacer().frame(width: 24)
            Text(node.jsonType == .array ? "]" : "}")
                .font(style.font)
                .foregroundStyle(style.bracketColor)
                .padding(.leading, 4)
            Spacer(minLength: 0)
        }
        .padding(.trailing, 8)
    }

    // MARK: - Indent Guides

    private var indentGuides: some View {
        HStack(spacing: 0) {
            ForEach(0..<node.depth, id: \.self) { _ in
                Rectangle()
                    .fill(style.indentGuideColor)
                    .frame(width: 1)
                    .padding(.leading, style.indentWidth - 1)
            }
        }
    }

    // MARK: - Disclosure

    @ViewBuilder
    private var disclosureArea: some View {
        if node.isExpandable {
            Button(action: onToggle) {
                Image(systemName: "chevron.right")
                    .font(.system(size: style.disclosureSize, weight: .semibold))
                    .foregroundStyle(style.separatorColor)
                    .rotationEffect(.degrees(isExpanded ? 90 : 0))
                    .animation(.easeInOut(duration: 0.15), value: isExpanded)
                    .frame(width: 16, height: 16)
            }
            .buttonStyle(.plain)
            .padding(.leading, 4)
        } else {
            Spacer()
                .frame(width: 20)
                .padding(.leading, 4)
        }
    }

    // MARK: - Node Content

    @ViewBuilder
    private var nodeContent: some View {
        HStack(spacing: 0) {
            if let key = node.key {
                Text(key)
                    .font(style.font)
                    .foregroundStyle(style.keyColor)

                Text(": ")
                    .font(style.font)
                    .foregroundStyle(style.separatorColor)
            }

            valueLabel
        }
        .padding(.leading, 4)
    }

    @ViewBuilder
    private var valueLabel: some View {
        switch node.jsonType {
        case .object:
            HStack(spacing: 2) {
                Text("{")
                    .foregroundStyle(style.bracketColor)
                if !isExpanded {
                    Text(node.displayValue)
                        .foregroundStyle(style.separatorColor)
                    Text("}")
                        .foregroundStyle(style.bracketColor)
                } else {
                    Text(loc.objectChildCountFormat(node.childCount))
                        .foregroundStyle(style.separatorColor.opacity(0.7))
                }
            }
            .font(style.font)

        case .array:
            HStack(spacing: 2) {
                Text("[")
                    .foregroundStyle(style.bracketColor)
                if !isExpanded {
                    Text(node.displayValue)
                        .foregroundStyle(style.separatorColor)
                    Text("]")
                        .foregroundStyle(style.bracketColor)
                } else {
                    Text(loc.arrayChildCountFormat(node.childCount))
                        .foregroundStyle(style.separatorColor.opacity(0.7))
                }
            }
            .font(style.font)

        default:
            Text(node.displayValue)
                .font(style.font)
                .foregroundStyle(style.valueColor(for: node.jsonType))
                .lineLimit(1)
        }
    }

    // MARK: - Background

    private var rowBackground: Color {
        if isCurrentMatch { return style.currentMatchHighlight }
        if isMatchHighlighted { return style.searchHighlight }
        if isSelected { return style.selectionColor }
        if isHovered { return style.hoverColor }
        return .clear
    }

    // MARK: - Context Menu

    @ViewBuilder
    private var contextMenuItems: some View {
        Button(loc.copyJSONPath) {
            copyToClipboard(node.jsonPath)
        }
        Button(loc.copyValue) {
            copyToClipboard(node.rawValue)
        }
        if let key = node.key {
            Button(loc.copyKey) {
                copyToClipboard(key)
            }
        }
        if node.isExpandable {
            Divider()
            Button(isExpanded ? loc.collapse : loc.expand) {
                onToggle()
            }
        }
    }
}

// MARK: - Previews

#if DEBUG
#Preview("String Row") {
    JSONRowView(
        row: PreviewData.sampleRow(),
        configuration: PreviewData.configuration,
        isExpanded: false,
        isSelected: false,
        isMatchHighlighted: false,
        isCurrentMatch: false,
        onToggle: {},
        onSelect: {}
    )
    .background(PreviewData.style.background)
}

#Preview("Number Row") {
    JSONRowView(
        row: PreviewData.sampleRow(
            key: "age", path: "$.user.age",
            type: .number, rawValue: "30", displayValue: "30"
        ),
        configuration: PreviewData.configuration,
        isExpanded: false,
        isSelected: false,
        isMatchHighlighted: false,
        isCurrentMatch: false,
        onToggle: {},
        onSelect: {}
    )
    .background(PreviewData.style.background)
}

#Preview("Bool Row") {
    JSONRowView(
        row: PreviewData.sampleRow(
            key: "active", path: "$.user.active",
            type: .bool, rawValue: "true", displayValue: "true"
        ),
        configuration: PreviewData.configuration,
        isExpanded: false,
        isSelected: false,
        isMatchHighlighted: false,
        isCurrentMatch: false,
        onToggle: {},
        onSelect: {}
    )
    .background(PreviewData.style.background)
}

#Preview("Null Row") {
    JSONRowView(
        row: PreviewData.sampleRow(
            key: "email", path: "$.user.email",
            type: .null, rawValue: "null", displayValue: "null"
        ),
        configuration: PreviewData.configuration,
        isExpanded: false,
        isSelected: false,
        isMatchHighlighted: false,
        isCurrentMatch: false,
        onToggle: {},
        onSelect: {}
    )
    .background(PreviewData.style.background)
}

#Preview("Object Row — Collapsed") {
    JSONRowView(
        row: PreviewData.objectRow(),
        configuration: PreviewData.configuration,
        isExpanded: false,
        isSelected: false,
        isMatchHighlighted: false,
        isCurrentMatch: false,
        onToggle: {},
        onSelect: {}
    )
    .background(PreviewData.style.background)
}

#Preview("Object Row — Expanded") {
    JSONRowView(
        row: PreviewData.objectRow(),
        configuration: PreviewData.configuration,
        isExpanded: true,
        isSelected: false,
        isMatchHighlighted: false,
        isCurrentMatch: false,
        onToggle: {},
        onSelect: {}
    )
    .background(PreviewData.style.background)
}

#Preview("Selected Row") {
    JSONRowView(
        row: PreviewData.sampleRow(),
        configuration: PreviewData.configuration,
        isExpanded: false,
        isSelected: true,
        isMatchHighlighted: false,
        isCurrentMatch: false,
        onToggle: {},
        onSelect: {}
    )
    .background(PreviewData.style.background)
}

#Preview("Search Highlight") {
    JSONRowView(
        row: PreviewData.sampleRow(),
        configuration: PreviewData.configuration,
        isExpanded: false,
        isSelected: false,
        isMatchHighlighted: true,
        isCurrentMatch: false,
        onToggle: {},
        onSelect: {}
    )
    .background(PreviewData.style.background)
}

#Preview("Current Match") {
    JSONRowView(
        row: PreviewData.sampleRow(),
        configuration: PreviewData.configuration,
        isExpanded: false,
        isSelected: false,
        isMatchHighlighted: true,
        isCurrentMatch: true,
        onToggle: {},
        onSelect: {}
    )
    .background(PreviewData.style.background)
}

#Preview("Closing Bracket") {
    let objRow = PreviewData.objectRow()
    JSONRowView(
        row: PreviewData.closingBracketRow(for: objRow),
        configuration: PreviewData.configuration,
        isExpanded: false,
        isSelected: false,
        isMatchHighlighted: false,
        isCurrentMatch: false,
        onToggle: {},
        onSelect: {}
    )
    .background(PreviewData.style.background)
}
#endif
