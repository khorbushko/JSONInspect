import Testing
import Foundation
@testable import JSONInspector

// MARK: - JSONType

@Suite("JSONType")
struct JSONTypeTests {

    @Test("Expandable types are object and array only")
    func expandableTypes() {
        #expect(JSONType.object.isExpandable)
        #expect(JSONType.array.isExpandable)
        #expect(!JSONType.string.isExpandable)
        #expect(!JSONType.number.isExpandable)
        #expect(!JSONType.bool.isExpandable)
        #expect(!JSONType.null.isExpandable)
    }

    @Test("Display names are capitalized type names")
    func displayNames() {
        #expect(JSONType.object.displayName == "Object")
        #expect(JSONType.array.displayName == "Array")
        #expect(JSONType.string.displayName == "String")
        #expect(JSONType.number.displayName == "Number")
        #expect(JSONType.bool.displayName == "Bool")
        #expect(JSONType.null.displayName == "Null")
    }

    @Test("All cases are hashable")
    func hashable() {
        var set = Set<JSONType>()
        set.insert(.object)
        set.insert(.array)
        set.insert(.string)
        set.insert(.number)
        set.insert(.bool)
        set.insert(.null)
        #expect(set.count == 6)
    }
}

// MARK: - JSONNode

@Suite("JSONNode")
struct JSONNodeTests {

    @Test("Equality is based on id")
    func equality() async throws {
        let parser = JSONTreeParser()
        let root1 = try await parser.parse(#"{"a": 1}"#)
        let root2 = try await parser.parse(#"{"a": 1}"#)

        #expect(root1 == root2)
    }

    @Test("Hash is based on id")
    func hashing() async throws {
        let parser = JSONTreeParser()
        let root1 = try await parser.parse(#"{"a": 1}"#)
        let root2 = try await parser.parse(#"{"a": 1}"#)

        var set = Set<JSONNode>()
        set.insert(root1)
        set.insert(root2)
        #expect(set.count == 1)
    }

    @Test("isExpandable delegates to jsonType")
    func isExpandable() async throws {
        let root = try await JSONTreeParser().parse(#"{"arr": [1], "str": "x"}"#)
        let arr = root.children.first { $0.key == "arr" }!
        let str = root.children.first { $0.key == "str" }!

        #expect(root.isExpandable)
        #expect(arr.isExpandable)
        #expect(!str.isExpandable)
    }

    @Test("childCount equals children.count")
    func childCount() async throws {
        let root = try await JSONTreeParser().parse(#"{"a": 1, "b": 2}"#)
        #expect(root.childCount == root.children.count)
        #expect(root.childCount == 2)
    }

    @Test("Leaf node has no children")
    func leafNode() async throws {
        let root = try await JSONTreeParser().parse(#"{"x": 42}"#)
        let x = root.children.first!
        #expect(x.children.isEmpty)
        #expect(x.childCount == 0)
    }
}

// MARK: - FlatRow

@Suite("FlatRow")
struct FlatRowTests {

    @Test("Node kind is not closing bracket")
    func nodeKind() async throws {
        let node = try await makeNode()
        let row = FlatRow(id: node.id, node: node, lineNumber: 1, kind: .node)

        #expect(!row.isClosingBracket)
    }

    @Test("Closing bracket kind is detected")
    func closingKind() async throws {
        let node = try await makeNode()
        let row = FlatRow(id: "\(node.id).__close", node: node, lineNumber: 2, kind: .closingBracket(.object))

        #expect(row.isClosingBracket)
    }

    @Test("Equality uses id and lineNumber")
    func equality() async throws {
        let node = try await makeNode()
        let row1 = FlatRow(id: "test", node: node, lineNumber: 1, kind: .node)
        let row2 = FlatRow(id: "test", node: node, lineNumber: 1, kind: .node)
        let row3 = FlatRow(id: "test", node: node, lineNumber: 2, kind: .node)

        #expect(row1 == row2)
        #expect(row1 != row3)
    }

    @Test("ID is the identifiable key")
    func identifiable() async throws {
        let node = try await makeNode()
        let row = FlatRow(id: "my-id", node: node, lineNumber: 5, kind: .node)
        #expect(row.id == "my-id")
    }

    private func makeNode() async throws -> JSONNode {
        try await JSONTreeParser().parse(#"{"a": 1}"#)
    }
}

// MARK: - JSONTreeConfiguration

@Suite("JSONTreeConfiguration")
struct JSONTreeConfigurationTests {

    @Test("Default configuration has expected values")
    func defaults() {
        let config = JSONTreeConfiguration.default
        #expect(config.showLineNumbers == true)
        #expect(config.expansionStrategy == .root)
    }

    @Test("Custom configuration preserves values")
    func custom() {
        let config = JSONTreeConfiguration(
            showLineNumbers: false,
            expansionStrategy: .all,
            style: .build(.monokai)
        )
        #expect(config.showLineNumbers == false)
    }
}

// MARK: - JSONTreeLocalization

@Suite("JSONTreeLocalization")
struct JSONTreeLocalizationTests {

    @Test("Default localization has non-empty strings")
    func defaults() {
        let loc = JSONTreeLocalization.default
        #expect(!loc.searchPlaceholder.isEmpty)
        #expect(!loc.pathInputPlaceholder.isEmpty)
        #expect(!loc.expandAll.isEmpty)
        #expect(!loc.collapseAll.isEmpty)
        #expect(!loc.noSelection.isEmpty)
        #expect(!loc.copyPathTooltip.isEmpty)
        #expect(!loc.applyPathTooltip.isEmpty)
        #expect(!loc.parsingJSON.isEmpty)
        #expect(!loc.copyJSONPath.isEmpty)
        #expect(!loc.copyValue.isEmpty)
        #expect(!loc.copyKey.isEmpty)
        #expect(!loc.collapse.isEmpty)
        #expect(!loc.expand.isEmpty)
    }

    @Test("nodeCountFormat produces correct string")
    func nodeCountFormat() {
        let loc = JSONTreeLocalization.default
        #expect(loc.nodeCountFormat(42) == "42 nodes")
        #expect(loc.nodeCountFormat(0) == "0 nodes")
    }

    @Test("objectChildCountFormat pluralizes correctly")
    func objectChildCount() {
        let loc = JSONTreeLocalization.default
        #expect(loc.objectChildCountFormat(1) == "1 key")
        #expect(loc.objectChildCountFormat(5) == "5 keys")
    }

    @Test("arrayChildCountFormat pluralizes correctly")
    func arrayChildCount() {
        let loc = JSONTreeLocalization.default
        #expect(loc.arrayChildCountFormat(1) == "1 item")
        #expect(loc.arrayChildCountFormat(3) == "3 items")
    }

    @Test("Custom localization overrides defaults")
    func custom() {
        let loc = JSONTreeLocalization(
            searchPlaceholder: "Suchen…",
            expandAll: "Alle aufklappen"
        )
        #expect(loc.searchPlaceholder == "Suchen…")
        #expect(loc.expandAll == "Alle aufklappen")
        #expect(loc.collapseAll == "Collapse All")
    }

    // MARK: - Locale Factory

    @Test("Default equals en locale")
    func defaultIsEn() {
        let def = JSONTreeLocalization.default
        let en = JSONTreeLocalization.en
        #expect(def.searchPlaceholder == en.searchPlaceholder)
        #expect(def.expandAll == en.expandAll)
    }

    @Test("Init with Locale enum produces correct locale")
    func initWithLocaleEnum() {
        let en = JSONTreeLocalization(locale: .en)
        #expect(en.expandAll == "Expand All")

        let uk = JSONTreeLocalization(locale: .uk)
        #expect(uk.expandAll == "Розгорнути все")
    }

    @Test("Init with locale string produces correct locale")
    func initWithLocaleString() {
        let en = JSONTreeLocalization(locale: "en")
        #expect(en.collapseAll == "Collapse All")

        let uk = JSONTreeLocalization(locale: "uk")
        #expect(uk.collapseAll == "Згорнути все")
    }

    @Test("Unknown locale string falls back to en")
    func unknownLocaleFallback() {
        let loc = JSONTreeLocalization(locale: "fr")
        #expect(loc.expandAll == "Expand All")
    }

    @Test("Ukrainian locale has non-empty strings")
    func ukLocaleNonEmpty() {
        let loc = JSONTreeLocalization.uk
        #expect(!loc.searchPlaceholder.isEmpty)
        #expect(!loc.pathInputPlaceholder.isEmpty)
        #expect(!loc.expandAll.isEmpty)
        #expect(!loc.collapseAll.isEmpty)
        #expect(!loc.noSelection.isEmpty)
        #expect(!loc.copyPathTooltip.isEmpty)
        #expect(!loc.applyPathTooltip.isEmpty)
        #expect(!loc.parsingJSON.isEmpty)
        #expect(!loc.copyJSONPath.isEmpty)
        #expect(!loc.copyValue.isEmpty)
        #expect(!loc.copyKey.isEmpty)
        #expect(!loc.collapse.isEmpty)
        #expect(!loc.expand.isEmpty)
    }

    @Test("Ukrainian pluralization rules")
    func ukPluralization() {
        let loc = JSONTreeLocalization.uk

        #expect(loc.nodeCountFormat(1) == "1 вузол")
        #expect(loc.nodeCountFormat(2) == "2 вузли")
        #expect(loc.nodeCountFormat(5) == "5 вузлів")
        #expect(loc.nodeCountFormat(11) == "11 вузлів")
        #expect(loc.nodeCountFormat(21) == "21 вузол")
        #expect(loc.nodeCountFormat(22) == "22 вузли")

        #expect(loc.objectChildCountFormat(1) == "1 ключ")
        #expect(loc.objectChildCountFormat(3) == "3 ключі")
        #expect(loc.objectChildCountFormat(7) == "7 ключів")

        #expect(loc.arrayChildCountFormat(1) == "1 елемент")
        #expect(loc.arrayChildCountFormat(4) == "4 елементи")
        #expect(loc.arrayChildCountFormat(10) == "10 елементів")
    }

    @Test("All Locale cases are iterable")
    func allLocales() {
        #expect(JSONTreeLocalization.Locale.allCases.count == 2)
        #expect(JSONTreeLocalization.Locale.allCases.contains(.en))
        #expect(JSONTreeLocalization.Locale.allCases.contains(.uk))
    }
}

// MARK: - ExpansionStrategy

@Suite("ExpansionStrategy")
struct ExpansionStrategyTests {

    @Test("Strategies are distinct")
    func distinct() {
        let strategies: [ExpansionStrategy] = [.none, .root, .all, .upToDepth(2)]
        #expect(strategies.count == 4)
    }
}
