import SwiftUI

/// Complete visual configuration for ``JSONTreeView``.
///
/// Controls typography, sizing, syntax highlighting colors, chrome colors,
/// and interaction colors. Use one of the built-in presets or create
/// a fully custom style:
///
/// ```swift
/// let style = JSONTreeViewStyle.build(.monokai)
///
/// // Or use a preset directly
/// let dark = JSONTreeViewStyle.xcodeDark
/// ```
public struct JSONTreeViewStyle: Sendable {

    // MARK: - Typography

    /// Font for node keys and values in the tree.
    public var font: Font

    /// Font for line numbers in the gutter.
    public var lineNumberFont: Font

    /// Font for the search bar text field.
    public var searchBarFont: Font

    /// Font for toolbar labels.
    public var toolbarFont: Font

    /// Font for breadcrumb path segments.
    public var breadcrumbFont: Font

    /// Font for the breadcrumb separator character.
    public var breadcrumbSeparatorFont: Font

    // MARK: - Sizing

    /// Base font size used across the tree.
    public var fontSize: CGFloat

    /// Height of each row in the tree.
    public var rowHeight: CGFloat

    /// Horizontal indent per nesting level.
    public var indentWidth: CGFloat

    /// Width of the line number gutter column.
    public var lineNumberWidth: CGFloat

    /// Size of the disclosure chevron icon.
    public var disclosureSize: CGFloat

    /// Corner radius of the search and path input fields.
    public var searchBarCornerRadius: CGFloat

    // MARK: - Syntax Colors

    /// Color for object/array keys.
    public var keyColor: Color

    /// Color for JSON string values.
    public var stringColor: Color

    /// Color for JSON numeric values.
    public var numberColor: Color

    /// Color for JSON boolean values.
    public var boolColor: Color

    /// Color for JSON `null` values.
    public var nullColor: Color

    /// Color for structural brackets (`{`, `}`, `[`, `]`).
    public var bracketColor: Color

    /// Color for colons, commas, and other separators.
    public var separatorColor: Color

    // MARK: - Chrome Colors

    /// Main background color of the tree view.
    public var background: Color

    /// Background color of the line number gutter.
    public var lineNumberBackground: Color

    /// Text color of line numbers.
    public var lineNumberForeground: Color

    /// Background color of the toolbar area.
    public var toolbarBackground: Color

    /// Background color of the breadcrumb bar.
    public var breadcrumbBackground: Color

    /// Background color of search and path input fields.
    public var searchFieldBackground: Color

    // MARK: - Chrome Text Colors

    /// Primary text color for chrome elements (toolbar labels, breadcrumb segments, icons).
    public var chromePrimary: Color

    /// Dimmed text color for secondary chrome elements (separators, counts, placeholders).
    public var chromeSecondary: Color

    /// Very faint color for empty-state / placeholder chrome text.
    public var chromeTertiary: Color

    // MARK: - Interaction Colors

    /// Background color for the selected row.
    public var selectionColor: Color

    /// Background color for rows matching the search query.
    public var searchHighlight: Color

    /// Background color for the currently focused search match.
    public var currentMatchHighlight: Color

    /// Background color shown on mouse hover (macOS).
    public var hoverColor: Color

    /// Color of the vertical indent guide lines.
    public var indentGuideColor: Color

    // MARK: - Value Color Lookup

    /// Returns the syntax color for a given ``JSONType``.
    /// - Parameter type: The JSON type to look up.
    /// - Returns: The appropriate syntax color.
    public func valueColor(for type: JSONType) -> Color {
        switch type {
        case .string: stringColor
        case .number: numberColor
        case .bool: boolColor
        case .null: nullColor
        case .object, .array: bracketColor
        }
    }

    // MARK: - Factory

    /// Creates a style from a named ``Preset``.
    /// - Parameter preset: The preset to use.
    /// - Returns: A fully configured style instance.
    public static func build(_ preset: Preset) -> JSONTreeViewStyle {
        switch preset {
        case .xcodeDark: .xcodeDark
        case .xcodeLight: .xcodeLight
        case .monokai: .monokai
        case .solarizedDark: .solarizedDark
        case .solarizedLight: .solarizedLight
        case .gitHubDark: .gitHubDark
        case .gitHubLight: .gitHubLight
        }
    }

    /// The default style. Currently ``xcodeDark``.
    public static let `default` = JSONTreeViewStyle.xcodeDark
}

// MARK: - Preset Enum

extension JSONTreeViewStyle {

    /// Named color theme presets available via ``build(_:)``.
    public enum Preset: String, CaseIterable, Sendable {
        /// Dark theme inspired by Xcode's default dark appearance.
        case xcodeDark
        /// Light theme inspired by Xcode's default light appearance.
        case xcodeLight
        /// Classic Monokai color scheme.
        case monokai
        /// Solarized Dark color scheme.
        case solarizedDark
        /// Solarized Light color scheme.
        case solarizedLight
        /// GitHub Dark color scheme.
        case gitHubDark
        /// GitHub Light color scheme.
        case gitHubLight
    }
}

// MARK: - Shared Font Helpers

private func monoFont(_ size: CGFloat) -> Font {
    .system(size: size, design: .monospaced)
}

private func monoFontSmall(_ base: CGFloat) -> Font {
    .system(size: base - 1, design: .monospaced)
}

private func chromeFont(_ size: CGFloat) -> Font {
    .system(size: size)
}

// MARK: - Xcode Dark

extension JSONTreeViewStyle {

    /// Xcode Dark preset — warm tones on a dark background.
    public static let xcodeDark = JSONTreeViewStyle(
        font: monoFont(13),
        lineNumberFont: monoFontSmall(13),
        searchBarFont: monoFont(12),
        toolbarFont: chromeFont(11),
        breadcrumbFont: monoFont(11),
        breadcrumbSeparatorFont: chromeFont(10),
        fontSize: 13,
        rowHeight: 24,
        indentWidth: 20,
        lineNumberWidth: 44,
        disclosureSize: 10,
        searchBarCornerRadius: 6,
        keyColor: Color(red: 0.60, green: 0.80, blue: 1.00),
        stringColor: Color(red: 0.84, green: 0.47, blue: 0.44),
        numberColor: Color(red: 0.68, green: 0.88, blue: 0.53),
        boolColor: Color(red: 0.95, green: 0.68, blue: 0.38),
        nullColor: Color.gray,
        bracketColor: Color(red: 0.86, green: 0.86, blue: 0.78),
        separatorColor: Color.gray.opacity(0.6),
        background: Color(red: 0.12, green: 0.12, blue: 0.14),
        lineNumberBackground: Color(red: 0.10, green: 0.10, blue: 0.12),
        lineNumberForeground: Color.gray.opacity(0.5),
        toolbarBackground: Color.white.opacity(0.03),
        breadcrumbBackground: Color.white.opacity(0.03),
        searchFieldBackground: Color.white.opacity(0.06),
        chromePrimary: Color(red: 0.78, green: 0.78, blue: 0.80),
        chromeSecondary: Color(red: 0.55, green: 0.55, blue: 0.58),
        chromeTertiary: Color(red: 0.40, green: 0.40, blue: 0.43),
        selectionColor: Color.blue.opacity(0.3),
        searchHighlight: Color.yellow.opacity(0.25),
        currentMatchHighlight: Color.yellow.opacity(0.5),
        hoverColor: Color.white.opacity(0.05),
        indentGuideColor: Color.gray.opacity(0.15)
    )
}

// MARK: - Xcode Light

extension JSONTreeViewStyle {

    /// Xcode Light preset — standard light-mode colors.
    public static let xcodeLight = JSONTreeViewStyle(
        font: monoFont(13),
        lineNumberFont: monoFontSmall(13),
        searchBarFont: monoFont(12),
        toolbarFont: chromeFont(11),
        breadcrumbFont: monoFont(11),
        breadcrumbSeparatorFont: chromeFont(10),
        fontSize: 13,
        rowHeight: 24,
        indentWidth: 20,
        lineNumberWidth: 44,
        disclosureSize: 10,
        searchBarCornerRadius: 6,
        keyColor: Color(red: 0.11, green: 0.30, blue: 0.53),
        stringColor: Color(red: 0.76, green: 0.22, blue: 0.17),
        numberColor: Color(red: 0.11, green: 0.43, blue: 0.60),
        boolColor: Color(red: 0.64, green: 0.23, blue: 0.60),
        nullColor: Color(red: 0.50, green: 0.50, blue: 0.50),
        bracketColor: Color(red: 0.25, green: 0.25, blue: 0.25),
        separatorColor: Color(red: 0.55, green: 0.55, blue: 0.55),
        background: Color(red: 1.00, green: 1.00, blue: 1.00),
        lineNumberBackground: Color(red: 0.96, green: 0.96, blue: 0.96),
        lineNumberForeground: Color(red: 0.65, green: 0.65, blue: 0.65),
        toolbarBackground: Color.black.opacity(0.03),
        breadcrumbBackground: Color.black.opacity(0.03),
        searchFieldBackground: Color.black.opacity(0.05),
        chromePrimary: Color(red: 0.25, green: 0.25, blue: 0.28),
        chromeSecondary: Color(red: 0.45, green: 0.45, blue: 0.48),
        chromeTertiary: Color(red: 0.62, green: 0.62, blue: 0.65),
        selectionColor: Color.blue.opacity(0.15),
        searchHighlight: Color.yellow.opacity(0.35),
        currentMatchHighlight: Color.orange.opacity(0.35),
        hoverColor: Color.black.opacity(0.04),
        indentGuideColor: Color.gray.opacity(0.18)
    )
}

// MARK: - Monokai

extension JSONTreeViewStyle {

    /// Monokai preset — vibrant syntax colors on a dark charcoal background.
    public static let monokai = JSONTreeViewStyle(
        font: monoFont(13),
        lineNumberFont: monoFontSmall(13),
        searchBarFont: monoFont(12),
        toolbarFont: chromeFont(11),
        breadcrumbFont: monoFont(11),
        breadcrumbSeparatorFont: chromeFont(10),
        fontSize: 13,
        rowHeight: 24,
        indentWidth: 20,
        lineNumberWidth: 44,
        disclosureSize: 10,
        searchBarCornerRadius: 6,
        keyColor: Color(red: 0.40, green: 0.85, blue: 0.94),
        stringColor: Color(red: 0.90, green: 0.86, blue: 0.45),
        numberColor: Color(red: 0.68, green: 0.51, blue: 1.00),
        boolColor: Color(red: 0.68, green: 0.51, blue: 1.00),
        nullColor: Color(red: 0.60, green: 0.60, blue: 0.55),
        bracketColor: Color(red: 0.97, green: 0.97, blue: 0.95),
        separatorColor: Color(red: 0.60, green: 0.60, blue: 0.55),
        background: Color(red: 0.16, green: 0.16, blue: 0.14),
        lineNumberBackground: Color(red: 0.14, green: 0.14, blue: 0.12),
        lineNumberForeground: Color(red: 0.55, green: 0.55, blue: 0.47),
        toolbarBackground: Color.white.opacity(0.03),
        breadcrumbBackground: Color.white.opacity(0.03),
        searchFieldBackground: Color.white.opacity(0.06),
        chromePrimary: Color(red: 0.85, green: 0.85, blue: 0.80),
        chromeSecondary: Color(red: 0.60, green: 0.60, blue: 0.55),
        chromeTertiary: Color(red: 0.45, green: 0.45, blue: 0.40),
        selectionColor: Color(red: 0.28, green: 0.28, blue: 0.22).opacity(0.8),
        searchHighlight: Color(red: 0.90, green: 0.86, blue: 0.45).opacity(0.2),
        currentMatchHighlight: Color(red: 0.90, green: 0.86, blue: 0.45).opacity(0.45),
        hoverColor: Color.white.opacity(0.05),
        indentGuideColor: Color(red: 0.55, green: 0.55, blue: 0.47).opacity(0.2)
    )
}

// MARK: - Solarized Dark

extension JSONTreeViewStyle {

    /// Solarized Dark preset — Ethan Schoonover's dark palette.
    public static let solarizedDark = JSONTreeViewStyle(
        font: monoFont(13),
        lineNumberFont: monoFontSmall(13),
        searchBarFont: monoFont(12),
        toolbarFont: chromeFont(11),
        breadcrumbFont: monoFont(11),
        breadcrumbSeparatorFont: chromeFont(10),
        fontSize: 13,
        rowHeight: 24,
        indentWidth: 20,
        lineNumberWidth: 44,
        disclosureSize: 10,
        searchBarCornerRadius: 6,
        keyColor: Color(red: 0.15, green: 0.63, blue: 0.60),
        stringColor: Color(red: 0.52, green: 0.60, blue: 0.00),
        numberColor: Color(red: 0.42, green: 0.44, blue: 0.77),
        boolColor: Color(red: 0.80, green: 0.29, blue: 0.09),
        nullColor: Color(red: 0.40, green: 0.48, blue: 0.51),
        bracketColor: Color(red: 0.51, green: 0.58, blue: 0.59),
        separatorColor: Color(red: 0.40, green: 0.48, blue: 0.51),
        background: Color(red: 0.00, green: 0.17, blue: 0.21),
        lineNumberBackground: Color(red: 0.00, green: 0.15, blue: 0.19),
        lineNumberForeground: Color(red: 0.35, green: 0.43, blue: 0.46),
        toolbarBackground: Color.white.opacity(0.03),
        breadcrumbBackground: Color.white.opacity(0.03),
        searchFieldBackground: Color.white.opacity(0.06),
        chromePrimary: Color(red: 0.51, green: 0.58, blue: 0.59),
        chromeSecondary: Color(red: 0.40, green: 0.48, blue: 0.51),
        chromeTertiary: Color(red: 0.33, green: 0.40, blue: 0.43),
        selectionColor: Color(red: 0.07, green: 0.26, blue: 0.31),
        searchHighlight: Color(red: 0.71, green: 0.54, blue: 0.00).opacity(0.3),
        currentMatchHighlight: Color(red: 0.71, green: 0.54, blue: 0.00).opacity(0.55),
        hoverColor: Color.white.opacity(0.04),
        indentGuideColor: Color(red: 0.40, green: 0.48, blue: 0.51).opacity(0.2)
    )
}

// MARK: - Solarized Light

extension JSONTreeViewStyle {

    /// Solarized Light preset — Ethan Schoonover's light palette.
    public static let solarizedLight = JSONTreeViewStyle(
        font: monoFont(13),
        lineNumberFont: monoFontSmall(13),
        searchBarFont: monoFont(12),
        toolbarFont: chromeFont(11),
        breadcrumbFont: monoFont(11),
        breadcrumbSeparatorFont: chromeFont(10),
        fontSize: 13,
        rowHeight: 24,
        indentWidth: 20,
        lineNumberWidth: 44,
        disclosureSize: 10,
        searchBarCornerRadius: 6,
        keyColor: Color(red: 0.15, green: 0.63, blue: 0.60),
        stringColor: Color(red: 0.52, green: 0.60, blue: 0.00),
        numberColor: Color(red: 0.42, green: 0.44, blue: 0.77),
        boolColor: Color(red: 0.80, green: 0.29, blue: 0.09),
        nullColor: Color(red: 0.51, green: 0.58, blue: 0.59),
        bracketColor: Color(red: 0.40, green: 0.48, blue: 0.51),
        separatorColor: Color(red: 0.51, green: 0.58, blue: 0.59),
        background: Color(red: 0.99, green: 0.96, blue: 0.89),
        lineNumberBackground: Color(red: 0.93, green: 0.90, blue: 0.83),
        lineNumberForeground: Color(red: 0.58, green: 0.63, blue: 0.60),
        toolbarBackground: Color.black.opacity(0.03),
        breadcrumbBackground: Color.black.opacity(0.03),
        searchFieldBackground: Color.black.opacity(0.05),
        chromePrimary: Color(red: 0.40, green: 0.48, blue: 0.51),
        chromeSecondary: Color(red: 0.51, green: 0.58, blue: 0.59),
        chromeTertiary: Color(red: 0.62, green: 0.68, blue: 0.70),
        selectionColor: Color(red: 0.93, green: 0.90, blue: 0.83).opacity(0.7),
        searchHighlight: Color(red: 0.71, green: 0.54, blue: 0.00).opacity(0.2),
        currentMatchHighlight: Color(red: 0.71, green: 0.54, blue: 0.00).opacity(0.45),
        hoverColor: Color.black.opacity(0.04),
        indentGuideColor: Color(red: 0.51, green: 0.58, blue: 0.59).opacity(0.2)
    )
}

// MARK: - GitHub Dark

extension JSONTreeViewStyle {

    /// GitHub Dark preset — GitHub's dark mode color scheme.
    public static let gitHubDark = JSONTreeViewStyle(
        font: monoFont(13),
        lineNumberFont: monoFontSmall(13),
        searchBarFont: monoFont(12),
        toolbarFont: chromeFont(11),
        breadcrumbFont: monoFont(11),
        breadcrumbSeparatorFont: chromeFont(10),
        fontSize: 13,
        rowHeight: 24,
        indentWidth: 20,
        lineNumberWidth: 44,
        disclosureSize: 10,
        searchBarCornerRadius: 6,
        keyColor: Color(red: 0.49, green: 0.71, blue: 1.00),
        stringColor: Color(red: 0.63, green: 0.83, blue: 0.65),
        numberColor: Color(red: 0.49, green: 0.71, blue: 1.00),
        boolColor: Color(red: 1.00, green: 0.48, blue: 0.32),
        nullColor: Color(red: 0.55, green: 0.58, blue: 0.64),
        bracketColor: Color(red: 0.90, green: 0.91, blue: 0.93),
        separatorColor: Color(red: 0.48, green: 0.51, blue: 0.56),
        background: Color(red: 0.06, green: 0.09, blue: 0.13),
        lineNumberBackground: Color(red: 0.06, green: 0.09, blue: 0.13),
        lineNumberForeground: Color(red: 0.30, green: 0.34, blue: 0.39),
        toolbarBackground: Color.white.opacity(0.03),
        breadcrumbBackground: Color.white.opacity(0.03),
        searchFieldBackground: Color.white.opacity(0.06),
        chromePrimary: Color(red: 0.80, green: 0.82, blue: 0.85),
        chromeSecondary: Color(red: 0.55, green: 0.58, blue: 0.64),
        chromeTertiary: Color(red: 0.40, green: 0.43, blue: 0.48),
        selectionColor: Color(red: 0.19, green: 0.33, blue: 0.58).opacity(0.5),
        searchHighlight: Color(red: 0.90, green: 0.70, blue: 0.15).opacity(0.25),
        currentMatchHighlight: Color(red: 0.90, green: 0.70, blue: 0.15).opacity(0.5),
        hoverColor: Color.white.opacity(0.04),
        indentGuideColor: Color(red: 0.19, green: 0.22, blue: 0.27)
    )
}

// MARK: - GitHub Light

extension JSONTreeViewStyle {

    /// GitHub Light preset — GitHub's light mode color scheme.
    public static let gitHubLight = JSONTreeViewStyle(
        font: monoFont(13),
        lineNumberFont: monoFontSmall(13),
        searchBarFont: monoFont(12),
        toolbarFont: chromeFont(11),
        breadcrumbFont: monoFont(11),
        breadcrumbSeparatorFont: chromeFont(10),
        fontSize: 13,
        rowHeight: 24,
        indentWidth: 20,
        lineNumberWidth: 44,
        disclosureSize: 10,
        searchBarCornerRadius: 6,
        keyColor: Color(red: 0.01, green: 0.33, blue: 0.64),
        stringColor: Color(red: 0.05, green: 0.35, blue: 0.28),
        numberColor: Color(red: 0.01, green: 0.33, blue: 0.64),
        boolColor: Color(red: 0.81, green: 0.26, blue: 0.05),
        nullColor: Color(red: 0.34, green: 0.38, blue: 0.42),
        bracketColor: Color(red: 0.14, green: 0.17, blue: 0.20),
        separatorColor: Color(red: 0.34, green: 0.38, blue: 0.42),
        background: Color(red: 1.00, green: 1.00, blue: 1.00),
        lineNumberBackground: Color(red: 1.00, green: 1.00, blue: 1.00),
        lineNumberForeground: Color(red: 0.70, green: 0.73, blue: 0.76),
        toolbarBackground: Color.black.opacity(0.03),
        breadcrumbBackground: Color.black.opacity(0.03),
        searchFieldBackground: Color.black.opacity(0.05),
        chromePrimary: Color(red: 0.14, green: 0.17, blue: 0.20),
        chromeSecondary: Color(red: 0.34, green: 0.38, blue: 0.42),
        chromeTertiary: Color(red: 0.55, green: 0.58, blue: 0.62),
        selectionColor: Color(red: 0.84, green: 0.92, blue: 1.00),
        searchHighlight: Color(red: 1.00, green: 0.87, blue: 0.34).opacity(0.4),
        currentMatchHighlight: Color(red: 1.00, green: 0.87, blue: 0.34).opacity(0.7),
        hoverColor: Color.black.opacity(0.04),
        indentGuideColor: Color(red: 0.85, green: 0.87, blue: 0.89)
    )
}
