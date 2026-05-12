import SwiftUI

struct JSONBreadcrumbView: View {
    let path: String?
    let style: JSONTreeViewStyle
    let localization: JSONTreeLocalization
    var onApplyPath: ((String) -> Void)?

    var body: some View {
        HStack(spacing: 2) {
            Image(systemName: "chevron.right.2")
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(style.chromeSecondary)

            if let path {
                let segments = parsePathSegments(path)
                ForEach(Array(segments.enumerated()), id: \.offset) { index, segment in
                    if index > 0 {
                        Text("›")
                            .font(style.breadcrumbSeparatorFont)
                            .foregroundStyle(style.chromeTertiary)
                    }
                    Text(segment)
                        .font(style.breadcrumbFont)
                        .foregroundStyle(style.chromePrimary)
                }
            } else {
                Text(localization.noSelection)
                    .font(style.breadcrumbFont)
                    .foregroundStyle(style.chromeTertiary)
            }

            Spacer()

            if let path {
                Button {
                    copyToClipboard(path)
                } label: {
                    Image(systemName: "doc.on.doc")
                        .font(.system(size: 10))
                        .foregroundStyle(style.chromeSecondary)
                }
                .buttonStyle(.plain)
                .help(localization.copyPathTooltip)

                Button {
                    onApplyPath?(path)
                } label: {
                    Image(systemName: "arrow.down.to.line")
                        .font(.system(size: 10))
                        .foregroundStyle(style.chromeSecondary)
                }
                .buttonStyle(.plain)
                .help(localization.applyPathTooltip)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
        .background(style.breadcrumbBackground)
    }

    private func parsePathSegments(_ path: String) -> [String] {
        var result: [String] = []
        var current = path
        while !current.isEmpty {
            if current.hasPrefix("$.") {
                result.append("$")
                current = String(current.dropFirst(2))
            } else if current.hasPrefix("$[") {
                result.append("$")
                current = String(current.dropFirst())
            } else if current.hasPrefix("$") && current.count == 1 {
                result.append("$")
                current = ""
            } else if current.hasPrefix("[") {
                if let end = current.firstIndex(of: "]") {
                    let segment = String(current[current.startIndex...end])
                    result.append(segment)
                    current = String(current[current.index(after: end)...])
                    if current.hasPrefix(".") {
                        current = String(current.dropFirst())
                    }
                } else {
                    result.append(current)
                    current = ""
                }
            } else if let dotIndex = current.firstIndex(of: ".") {
                let bracketIndex = current.firstIndex(of: "[")
                let splitIndex: String.Index
                if let bi = bracketIndex, bi < dotIndex {
                    splitIndex = bi
                } else {
                    splitIndex = dotIndex
                }
                let segment = String(current[current.startIndex..<splitIndex])
                if !segment.isEmpty { result.append(segment) }
                if current[splitIndex] == "." {
                    current = String(current[current.index(after: splitIndex)...])
                } else {
                    current = String(current[splitIndex...])
                }
            } else if let bracketIndex = current.firstIndex(of: "[") {
                let segment = String(current[current.startIndex..<bracketIndex])
                if !segment.isEmpty { result.append(segment) }
                current = String(current[bracketIndex...])
            } else {
                result.append(current)
                current = ""
            }
        }
        return result
    }
}

// MARK: - Previews

#if DEBUG
#Preview("Breadcrumb — With Path") {
    JSONBreadcrumbView(
        path: "$.user.address.city",
        style: PreviewData.style,
        localization: PreviewData.localization
    )
    .background(PreviewData.style.background)
}

#Preview("Breadcrumb — Array Path") {
    JSONBreadcrumbView(
        path: "$.items[0].title",
        style: PreviewData.style,
        localization: PreviewData.localization
    )
    .background(PreviewData.style.background)
}

#Preview("Breadcrumb — No Selection") {
    JSONBreadcrumbView(
        path: nil,
        style: PreviewData.style,
        localization: PreviewData.localization
    )
    .background(PreviewData.style.background)
}

#Preview("Breadcrumb — Light") {
    JSONBreadcrumbView(
        path: "$.user.name",
        style: PreviewData.lightStyle,
        localization: PreviewData.localization
    )
    .background(PreviewData.lightStyle.background)
}
#endif
