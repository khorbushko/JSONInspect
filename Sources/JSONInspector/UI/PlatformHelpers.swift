import SwiftUI

#if canImport(AppKit)
import AppKit
/// Platform-specific color type — `NSColor` on macOS, `UIColor` on iOS.
public typealias PlatformColor = NSColor
#elseif canImport(UIKit)
import UIKit
/// Platform-specific color type — `NSColor` on macOS, `UIColor` on iOS.
public typealias PlatformColor = UIColor
#endif

extension Color {
    init(nsOrUIColor color: PlatformColor) {
        self.init(color)
    }
}

extension View {
    @ViewBuilder
    func onHoverIfAvailable(_ action: @escaping (Bool) -> Void) -> some View {
        #if os(macOS)
        self.onHover(perform: action)
        #else
        self
        #endif
    }
}

func copyToClipboard(_ string: String) {
    #if os(macOS)
    NSPasteboard.general.clearContents()
    NSPasteboard.general.setString(string, forType: .string)
    #elseif os(iOS)
    UIPasteboard.general.string = string
    #endif
}
