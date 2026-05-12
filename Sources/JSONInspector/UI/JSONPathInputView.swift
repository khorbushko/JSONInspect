import SwiftUI

struct JSONPathInputView: View {
    let style: JSONTreeViewStyle
    let localization: JSONTreeLocalization
    @FocusState.Binding var isFocused: Bool
    @Binding var pathInput: String
    let resolvedNode: JSONNode?

    var body: some View {
        HStack(spacing: 8) {
            HStack(spacing: 4) {
                Image(systemName: "app.connected.to.app.below.fill")
                    .foregroundStyle(statusColor)
                    .font(.system(size: 12))

                TextField(localization.pathInputPlaceholder, text: $pathInput)
                    .textFieldStyle(.plain)
                    .font(style.searchBarFont)
                    .foregroundStyle(style.chromePrimary)
                    .focused($isFocused)

                if !pathInput.isEmpty {
                    statusIndicator

                    Button {
                        pathInput = ""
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
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
    }

    private var statusColor: Color {
        if pathInput.isEmpty { return style.chromeSecondary }
        return resolvedNode != nil ? .green.opacity(0.7) : .red.opacity(0.6)
    }

    @ViewBuilder
    private var statusIndicator: some View {
        if resolvedNode != nil {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green.opacity(0.7))
                .font(.system(size: 11))
        } else {
            Image(systemName: "exclamationmark.circle.fill")
                .foregroundStyle(.red.opacity(0.6))
                .font(.system(size: 11))
        }
    }
}

// MARK: - Previews

#if DEBUG
#Preview("Path Input — Empty") {
    @Previewable @FocusState var focused: Bool
    @Previewable @State var path = ""
    JSONPathInputView(
        style: PreviewData.style,
        localization: PreviewData.localization,
        isFocused: $focused,
        pathInput: $path,
        resolvedNode: nil
    )
    .background(PreviewData.style.background)
}

#Preview("Path Input — Valid Path") {
    @Previewable @FocusState var focused: Bool
    @Previewable @State var path = "$.user.name"
    let node = PreviewData.sampleRow().node
    JSONPathInputView(
        style: PreviewData.style,
        localization: PreviewData.localization,
        isFocused: $focused,
        pathInput: $path,
        resolvedNode: node
    )
    .background(PreviewData.style.background)
}

#Preview("Path Input — Invalid Path") {
    @Previewable @FocusState var focused: Bool
    @Previewable @State var path = "$.nonexistent"
    JSONPathInputView(
        style: PreviewData.style,
        localization: PreviewData.localization,
        isFocused: $focused,
        pathInput: $path,
        resolvedNode: nil
    )
    .background(PreviewData.style.background)
}

#Preview("Path Input — Light") {
    @Previewable @FocusState var focused: Bool
    @Previewable @State var path = "$.user"
    let node = PreviewData.objectRow().node
    JSONPathInputView(
        style: PreviewData.lightStyle,
        localization: PreviewData.localization,
        isFocused: $focused,
        pathInput: $path,
        resolvedNode: node
    )
    .background(PreviewData.lightStyle.background)
}
#endif
