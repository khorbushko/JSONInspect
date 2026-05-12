import SwiftUI

struct JSONToolbar: View {
    let style: JSONTreeViewStyle
    let localization: JSONTreeLocalization
    let expansionStore: JSONExpansionStore
    let nodeCount: Int

    var body: some View {
        HStack(spacing: 12) {
            Button {
                expansionStore.expandAll()
            } label: {
                Label(localization.expandAll, systemImage: "arrow.down.right.and.arrow.up.left")
                    .font(style.toolbarFont)
            }
            .buttonStyle(.plain)
            .foregroundStyle(style.chromeSecondary)

            Button {
                expansionStore.collapseAll()
            } label: {
                Label(localization.collapseAll, systemImage: "arrow.up.left.and.arrow.down.right")
                    .font(style.toolbarFont)
            }
            .buttonStyle(.plain)
            .foregroundStyle(style.chromeSecondary)

            Spacer()

            Text(localization.nodeCountFormat(nodeCount))
                .font(style.breadcrumbFont)
                .foregroundStyle(style.chromeTertiary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
        .background(style.toolbarBackground)
    }
}

// MARK: - Previews

#if DEBUG
#Preview("Toolbar") {
    JSONToolbar(
        style: PreviewData.style,
        localization: PreviewData.localization,
        expansionStore: JSONExpansionStore(),
        nodeCount: 42
    )
    .background(PreviewData.style.background)
}

#Preview("Toolbar — Light") {
    JSONToolbar(
        style: PreviewData.lightStyle,
        localization: PreviewData.localization,
        expansionStore: JSONExpansionStore(),
        nodeCount: 128
    )
    .background(PreviewData.lightStyle.background)
}

#Preview("Toolbar — Ukrainian") {
    JSONToolbar(
        style: PreviewData.style,
        localization: .uk,
        expansionStore: JSONExpansionStore(),
        nodeCount: 21
    )
    .background(PreviewData.style.background)
}
#endif
