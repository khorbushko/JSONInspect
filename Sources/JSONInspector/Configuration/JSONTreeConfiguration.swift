import SwiftUI

/// General configuration for ``JSONTreeView``.
///
/// Groups display options, initial expansion strategy, visual style, and localization
/// into a single value type that can be passed to ``JSONTreeView``.
///
/// ```swift
/// let config = JSONTreeConfiguration(
///     showLineNumbers: true,
///     expansionStrategy: .upToDepth(2),
///     style: .build(.monokai),
///     localization: .uk
/// )
/// ```
public struct JSONTreeConfiguration: Sendable {
    /// Whether to display line numbers in the gutter.
    public var showLineNumbers: Bool

    /// How nodes should be expanded when the tree is first loaded.
    public var expansionStrategy: ExpansionStrategy

    /// Visual theme controlling colors, fonts, and sizing.
    public var style: JSONTreeViewStyle

    /// User-facing strings for all UI elements.
    public var localization: JSONTreeLocalization

    /// Creates a configuration with the specified options.
    /// - Parameters:
    ///   - showLineNumbers: Show line numbers. Defaults to `true`.
    ///   - expansionStrategy: Initial expansion. Defaults to ``ExpansionStrategy/root``.
    ///   - style: Visual style. Defaults to ``JSONTreeViewStyle/default``.
    ///   - localization: Localized strings. Defaults to ``JSONTreeLocalization/default``.
    public init(
        showLineNumbers: Bool = true,
        expansionStrategy: ExpansionStrategy = .root,
        style: JSONTreeViewStyle = .default,
        localization: JSONTreeLocalization = .default
    ) {
        self.showLineNumbers = showLineNumbers
        self.expansionStrategy = expansionStrategy
        self.style = style
        self.localization = localization
    }

    /// A sensible default configuration (line numbers on, root expanded, Xcode Dark, English).
    public static let `default` = JSONTreeConfiguration()
}
