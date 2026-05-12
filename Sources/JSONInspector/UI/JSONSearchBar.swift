import SwiftUI

struct JSONSearchBar: View {
    let style: JSONTreeViewStyle
    let localization: JSONTreeLocalization
    @Bindable var searchEngine: JSONSearchEngine
    @FocusState.Binding var isSearchFieldFocused: Bool
    @State private var searchText: String = ""

    var body: some View {
        HStack(spacing: 8) {
            HStack(spacing: 4) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(style.chromeSecondary)
                    .font(.system(size: 12))

                TextField(localization.searchPlaceholder, text: $searchText)
                    .textFieldStyle(.plain)
                    .font(style.searchBarFont)
                    .foregroundStyle(style.chromePrimary)
                    .focused($isSearchFieldFocused)
                    .onSubmit { searchEngine.nextMatch() }
                    .onChange(of: searchText) { _, newValue in
                        searchEngine.search(newValue)
                    }

                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                        searchEngine.clearSearch()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(style.chromeSecondary)
                            .font(.system(size: 11))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(
                RoundedRectangle(cornerRadius: style.searchBarCornerRadius)
                    .fill(style.searchFieldBackground)
            )

            if !searchEngine.matches.isEmpty {
                matchNavigation
            }

            if searchEngine.isSearching {
                ProgressView()
                    .controlSize(.small)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
    }

    private var matchNavigation: some View {
        HStack(spacing: 4) {
            Text(matchLabel)
                .font(style.breadcrumbFont)
                .foregroundStyle(style.chromeSecondary)
                .monospacedDigit()

            Button { searchEngine.previousMatch() } label: {
                Image(systemName: "chevron.up")
                    .font(.system(size: 10, weight: .semibold))
            }
            .buttonStyle(.plain)
            .keyboardShortcut("g", modifiers: [.command, .shift])

            Button { searchEngine.nextMatch() } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 10, weight: .semibold))
            }
            .buttonStyle(.plain)
            .keyboardShortcut("g", modifiers: .command)
        }
    }

    private var matchLabel: String {
        let current = searchEngine.currentMatchIndex + 1
        let total = searchEngine.matchCount
        return "\(current)/\(total)"
    }
}

// MARK: - Previews

#if DEBUG
#Preview("Search Bar — Empty") {
    @Previewable @FocusState var focused: Bool
    JSONSearchBar(
        style: PreviewData.style,
        localization: PreviewData.localization,
        searchEngine: JSONSearchEngine(),
        isSearchFieldFocused: $focused
    )
    .background(PreviewData.style.background)
}

#Preview("Search Bar — Light") {
    @Previewable @FocusState var focused: Bool
    JSONSearchBar(
        style: PreviewData.lightStyle,
        localization: PreviewData.localization,
        searchEngine: JSONSearchEngine(),
        isSearchFieldFocused: $focused
    )
    .background(PreviewData.lightStyle.background)
}
#endif
