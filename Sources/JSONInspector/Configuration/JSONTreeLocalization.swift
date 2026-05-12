import Foundation

/// User-facing strings for all ``JSONTreeView`` UI elements.
///
/// Allows full customization or replacement of displayed text,
/// enabling internationalization without modifying view code.
///
/// Use one of the built-in presets or create a custom instance:
/// ```swift
/// // Built-in locale
/// let ukLoc = JSONTreeLocalization(locale: .uk)
///
/// // Partial override
/// let custom = JSONTreeLocalization(searchPlaceholder: "Suche…")
/// ```
public struct JSONTreeLocalization: Sendable {

    // MARK: - Search Bar

    /// Placeholder text shown in the search field.
    public var searchPlaceholder: String

    // MARK: - Path Input

    /// Placeholder text shown in the JSON path filter field.
    public var pathInputPlaceholder: String

    // MARK: - Toolbar

    /// Label for the "Expand All" button.
    public var expandAll: String

    /// Label for the "Collapse All" button.
    public var collapseAll: String

    /// Formats the total node count shown in the toolbar (e.g. `"42 nodes"`).
    public var nodeCountFormat: @Sendable (Int) -> String

    // MARK: - Breadcrumb

    /// Text shown when no node is selected.
    public var noSelection: String

    /// Tooltip for the "Copy JSON path" button in the breadcrumb bar.
    public var copyPathTooltip: String

    /// Tooltip for the "Apply path to filter" button in the breadcrumb bar.
    public var applyPathTooltip: String

    // MARK: - Loading / Error

    /// Text shown while JSON is being parsed.
    public var parsingJSON: String

    // MARK: - Context Menu

    /// Context menu action: copy the node's JSON path.
    public var copyJSONPath: String

    /// Context menu action: copy the node's raw value.
    public var copyValue: String

    /// Context menu action: copy the node's key.
    public var copyKey: String

    /// Context menu action: collapse the node.
    public var collapse: String

    /// Context menu action: expand the node.
    public var expand: String

    // MARK: - Row Counts

    /// Formats the child count for object nodes (e.g. `"3 keys"`).
    public var objectChildCountFormat: @Sendable (Int) -> String

    /// Formats the child count for array nodes (e.g. `"5 items"`).
    public var arrayChildCountFormat: @Sendable (Int) -> String

    // MARK: - Init

    /// Creates a localization with the specified strings.
    ///
    /// Every parameter has an English default, so you can override only what you need.
    public init(
        searchPlaceholder: String = "Search keys, values, paths…",
        pathInputPlaceholder: String = "JSON path (e.g. $.user.name, $[*].id)",
        expandAll: String = "Expand All",
        collapseAll: String = "Collapse All",
        nodeCountFormat: @escaping @Sendable (Int) -> String = { "\($0) nodes" },
        noSelection: String = "No selection",
        copyPathTooltip: String = "Copy JSON path",
        applyPathTooltip: String = "Apply path to filter",
        parsingJSON: String = "Parsing JSON…",
        copyJSONPath: String = "Copy JSON Path",
        copyValue: String = "Copy Value",
        copyKey: String = "Copy Key",
        collapse: String = "Collapse",
        expand: String = "Expand",
        objectChildCountFormat: @escaping @Sendable (Int) -> String = { "\($0) \($0 == 1 ? "key" : "keys")" },
        arrayChildCountFormat: @escaping @Sendable (Int) -> String = { "\($0) \($0 == 1 ? "item" : "items")" }
    ) {
        self.searchPlaceholder = searchPlaceholder
        self.pathInputPlaceholder = pathInputPlaceholder
        self.expandAll = expandAll
        self.collapseAll = collapseAll
        self.nodeCountFormat = nodeCountFormat
        self.noSelection = noSelection
        self.copyPathTooltip = copyPathTooltip
        self.applyPathTooltip = applyPathTooltip
        self.parsingJSON = parsingJSON
        self.copyJSONPath = copyJSONPath
        self.copyValue = copyValue
        self.copyKey = copyKey
        self.collapse = collapse
        self.expand = expand
        self.objectChildCountFormat = objectChildCountFormat
        self.arrayChildCountFormat = arrayChildCountFormat
    }

    /// Default localization using English strings. Equivalent to ``en``.
    public static let `default` = JSONTreeLocalization.en

    // MARK: - Locale Factory

    /// Supported locale identifiers for built-in localizations.
    public enum Locale: String, Sendable, CaseIterable {
        /// English.
        case en
        /// Ukrainian.
        case uk
    }

    /// Creates a localization from a ``Locale`` enum value.
    /// - Parameter locale: The target locale.
    public init(locale: Locale) {
        switch locale {
        case .en: self = .en
        case .uk: self = .uk
        }
    }

    /// Creates a localization from a locale code string (e.g. `"uk"`).
    ///
    /// Falls back to English if the code is not recognized.
    /// - Parameter localeCode: A locale identifier matching ``Locale`` raw values.
    public init(locale localeCode: String) {
        let resolved = Locale(rawValue: localeCode) ?? .en
        self.init(locale: resolved)
    }

    /// English localization preset.
    public static let en = JSONTreeLocalization()

    /// Ukrainian localization preset with Slavic pluralization rules.
    public static let uk = JSONTreeLocalization(
        searchPlaceholder: "Пошук ключів, значень, шляхів…",
        pathInputPlaceholder: "JSON шлях (напр. $.user.name, $[*].id)",
        expandAll: "Розгорнути все",
        collapseAll: "Згорнути все",
        nodeCountFormat: { count in
            let form = ukPlural(count, one: "вузол", few: "вузли", many: "вузлів")
            return "\(count) \(form)"
        },
        noSelection: "Нічого не обрано",
        copyPathTooltip: "Копіювати JSON шлях",
        applyPathTooltip: "Застосувати шлях як фільтр",
        parsingJSON: "Обробка JSON…",
        copyJSONPath: "Копіювати JSON шлях",
        copyValue: "Копіювати значення",
        copyKey: "Копіювати ключ",
        collapse: "Згорнути",
        expand: "Розгорнути",
        objectChildCountFormat: { count in
            let form = ukPlural(count, one: "ключ", few: "ключі", many: "ключів")
            return "\(count) \(form)"
        },
        arrayChildCountFormat: { count in
            let form = ukPlural(count, one: "елемент", few: "елементи", many: "елементів")
            return "\(count) \(form)"
        }
    )

    private static func ukPlural(_ n: Int, one: String, few: String, many: String) -> String {
        let abs = abs(n) % 100
        let lastDigit = abs % 10
        if abs >= 11 && abs <= 19 { return many }
        if lastDigit == 1 { return one }
        if lastDigit >= 2 && lastDigit <= 4 { return few }
        return many
    }
}
