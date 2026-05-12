import Testing
import Foundation
@testable import JSONInspector

@Suite("JSONTreeParser")
struct JSONTreeParserTests {

    // MARK: - Basic Parsing

    @Test("Parses simple object")
    func parseSimpleObject() async throws {
        let root = try await parse(#"{"name": "Alice", "age": 30, "active": true}"#)

        #expect(root.jsonType == .object)
        #expect(root.children.count == 3)
        #expect(root.jsonPath == "$")
        #expect(root.key == nil)
        #expect(root.depth == 0)
        #expect(root.parentPath == nil)
    }

    @Test("Parses top-level array")
    func parseTopLevelArray() async throws {
        let root = try await parse(#"[1, "two", true, null]"#)

        #expect(root.jsonType == .array)
        #expect(root.childCount == 4)
        #expect(root.children[0].jsonType == .number)
        #expect(root.children[1].jsonType == .string)
        #expect(root.children[2].jsonType == .bool)
        #expect(root.children[3].jsonType == .null)
    }

    @Test("Parses empty object")
    func parseEmptyObject() async throws {
        let root = try await parse("{}")

        #expect(root.jsonType == .object)
        #expect(root.childCount == 0)
        #expect(root.isExpandable)
    }

    @Test("Parses empty array")
    func parseEmptyArray() async throws {
        let root = try await parse("[]")

        #expect(root.jsonType == .array)
        #expect(root.childCount == 0)
        #expect(root.isExpandable)
    }

    // MARK: - Type Detection

    @Test("Parses string values")
    func parseStrings() async throws {
        let root = try await parse(#"{"text": "hello world"}"#)
        let text = root.children.first!

        #expect(text.jsonType == .string)
        #expect(text.rawValue == #""hello world""#)
        #expect(text.displayValue == #""hello world""#)
        #expect(!text.isExpandable)
    }

    @Test("Parses integer numbers")
    func parseIntegers() async throws {
        let root = try await parse(#"{"count": 42}"#)
        let count = root.children.first!

        #expect(count.jsonType == .number)
        #expect(count.rawValue == "42")
    }

    @Test("Parses floating point numbers")
    func parseFloats() async throws {
        let root = try await parse(#"{"pi": 3.14159}"#)
        let pi = root.children.first!

        #expect(pi.jsonType == .number)
        #expect(pi.rawValue.hasPrefix("3.14"))
    }

    @Test("Parses negative numbers")
    func parseNegativeNumbers() async throws {
        let root = try await parse(#"{"temp": -20}"#)
        let temp = root.children.first!

        #expect(temp.jsonType == .number)
        #expect(temp.rawValue == "-20")
    }

    @Test("Distinguishes bool true from number 1")
    func boolTrueNotNumber() async throws {
        let root = try await parse(#"{"flag": true}"#)
        let flag = root.children.first!

        #expect(flag.jsonType == .bool)
        #expect(flag.rawValue == "true")
    }

    @Test("Distinguishes bool false from number 0")
    func boolFalseNotNumber() async throws {
        let root = try await parse(#"{"flag": false}"#)
        let flag = root.children.first!

        #expect(flag.jsonType == .bool)
        #expect(flag.rawValue == "false")
    }

    @Test("Parses null values")
    func parseNull() async throws {
        let root = try await parse(#"{"value": null}"#)
        let value = root.children.first!

        #expect(value.jsonType == .null)
        #expect(value.rawValue == "null")
        #expect(value.displayValue == "null")
    }

    // MARK: - Nested Structures

    @Test("Parses nested objects")
    func parseNestedObjects() async throws {
        let root = try await parse(#"{"user": {"name": "Bob", "address": {"city": "NYC"}}}"#)

        let user = root.children.first { $0.key == "user" }!
        #expect(user.jsonType == .object)
        #expect(user.depth == 1)
        #expect(user.parentPath == "$")

        let address = user.children.first { $0.key == "address" }!
        #expect(address.jsonType == .object)
        #expect(address.depth == 2)
        #expect(address.parentPath == "$.user")

        let city = address.children.first { $0.key == "city" }!
        #expect(city.jsonType == .string)
        #expect(city.depth == 3)
    }

    @Test("Parses arrays of objects")
    func parseArraysOfObjects() async throws {
        let root = try await parse(#"{"items": [{"id": 1}, {"id": 2}]}"#)

        let items = root.children.first { $0.key == "items" }!
        #expect(items.jsonType == .array)
        #expect(items.childCount == 2)

        let first = items.children[0]
        #expect(first.jsonType == .object)
        #expect(first.key == "[0]")
    }

    @Test("Parses nested arrays")
    func parseNestedArrays() async throws {
        let root = try await parse("[[1, 2], [3, 4]]")

        #expect(root.jsonType == .array)
        #expect(root.childCount == 2)
        #expect(root.children[0].jsonType == .array)
        #expect(root.children[0].childCount == 2)
    }

    // MARK: - JSON Paths

    @Test("Root path is $")
    func rootPath() async throws {
        let root = try await parse(#"{"a": 1}"#)
        #expect(root.jsonPath == "$")
    }

    @Test("Object child paths use dot notation")
    func objectChildPaths() async throws {
        let root = try await parse(#"{"user": {"name": "Alice"}}"#)

        let user = root.children.first!
        #expect(user.jsonPath == "$.user")

        let name = user.children.first!
        #expect(name.jsonPath == "$.user.name")
    }

    @Test("Array child paths use bracket notation")
    func arrayChildPaths() async throws {
        let root = try await parse(#"{"items": ["a", "b", "c"]}"#)

        let items = root.children.first!
        #expect(items.children[0].jsonPath == "$.items[0]")
        #expect(items.children[1].jsonPath == "$.items[1]")
        #expect(items.children[2].jsonPath == "$.items[2]")
    }

    @Test("Mixed paths for arrays of objects")
    func mixedPaths() async throws {
        let root = try await parse(#"{"data": [{"name": "X"}]}"#)

        let name = root.children.first!.children[0].children.first!
        #expect(name.jsonPath == "$.data[0].name")
    }

    // MARK: - Display Values

    @Test("Object display value shows key count")
    func objectDisplayValue() async throws {
        let root = try await parse(#"{"a": 1, "b": 2, "c": 3}"#)
        #expect(root.displayValue == "{3 keys}")
    }

    @Test("Object display value singular key")
    func objectDisplayValueSingular() async throws {
        let root = try await parse(#"{"a": 1}"#)
        #expect(root.displayValue == "{1 key}")
    }

    @Test("Array display value shows item count")
    func arrayDisplayValue() async throws {
        let root = try await parse("[1, 2]")
        #expect(root.displayValue == "[2 items]")
    }

    @Test("Array display value singular item")
    func arrayDisplayValueSingular() async throws {
        let root = try await parse("[42]")
        #expect(root.displayValue == "[1 item]")
    }

    // MARK: - Stable IDs

    @Test("IDs are stable across parses")
    func stableIDs() async throws {
        let json = #"{"a": 1, "b": {"c": 2}}"#
        let root1 = try await parse(json)
        let root2 = try await parse(json)

        #expect(root1.id == root2.id)
        #expect(root1.children[0].id == root2.children[0].id)
        #expect(root1.children[1].id == root2.children[1].id)
    }

    @Test("ID equals jsonPath")
    func idEqualsPath() async throws {
        let root = try await parse(#"{"x": [1]}"#)
        #expect(root.id == root.jsonPath)

        let x = root.children.first!
        #expect(x.id == x.jsonPath)
    }

    // MARK: - Sorted Keys

    @Test("Object keys are sorted alphabetically")
    func sortedKeys() async throws {
        let root = try await parse(#"{"zebra": 1, "apple": 2, "mango": 3}"#)

        let keys = root.children.map(\.key)
        #expect(keys == ["apple", "mango", "zebra"])
    }

    // MARK: - Data Parsing

    @Test("Parses from Data")
    func parseFromData() async throws {
        let data = #"{"key": "value"}"#.data(using: .utf8)!
        let parser = JSONTreeParser()
        let root = try await parser.parse(data)

        #expect(root.jsonType == .object)
        #expect(root.childCount == 1)
    }

    // MARK: - Error Handling

    @Test("Rejects invalid JSON string")
    func rejectInvalidJSON() async {
        let parser = JSONTreeParser()
        await #expect(throws: JSONParserError.self) {
            try await parser.parse("{invalid}")
        }
    }

    @Test("Rejects non-UTF8 encoding")
    func rejectBadEncoding() async throws {
        let data = Data([0xFF, 0xFE])
        let parser = JSONTreeParser()
        await #expect(throws: JSONParserError.self) {
            try await parser.parse(data)
        }
    }

    @Test("Error descriptions are non-empty")
    func errorDescriptions() {
        let encoding = JSONParserError.invalidEncoding
        #expect(encoding.errorDescription != nil)
        #expect(!encoding.errorDescription!.isEmpty)

        let invalid = JSONParserError.invalidJSON(NSError(domain: "test", code: 0))
        #expect(invalid.errorDescription != nil)
        #expect(invalid.errorDescription!.contains("Invalid JSON"))
    }

    // MARK: - Raw Values

    @Test("Object rawValue is valid JSON")
    func objectRawValue() async throws {
        let root = try await parse(#"{"a": 1}"#)
        let data = root.rawValue.data(using: .utf8)!
        let obj = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        #expect(obj["a"] as? Int == 1)
    }

    @Test("Array rawValue is valid JSON")
    func arrayRawValue() async throws {
        let root = try await parse("[1, 2, 3]")
        let data = root.rawValue.data(using: .utf8)!
        let arr = try JSONSerialization.jsonObject(with: data) as! [Any]
        #expect(arr.count == 3)
    }

    // MARK: - Deep Nesting

    @Test("Handles deeply nested structure")
    func deepNesting() async throws {
        var json = #"{"a":"#
        for _ in 0..<50 {
            json += #"{"b":"#
        }
        json += "1"
        for _ in 0..<50 {
            json += "}"
        }
        json += "}"

        let root = try await parse(json)
        #expect(root.jsonType == .object)

        var current = root
        var steps = 0
        while !current.children.isEmpty {
            current = current.children.first!
            steps += 1
        }
        #expect(current.jsonType == .number)
        #expect(current.depth == steps)
        #expect(steps == 51)
    }

    // MARK: - Helper

    private func parse(_ json: String) async throws -> JSONNode {
        try await JSONTreeParser().parse(json)
    }
}
