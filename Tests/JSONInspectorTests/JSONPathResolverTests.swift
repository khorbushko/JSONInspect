import Testing
import Foundation
@testable import JSONInspector

@Suite("JSONPathResolver")
struct JSONPathResolverTests {

    // MARK: - Segment Parsing

    @Test("Parses root-only path")
    func parseRoot() {
        let segments = JSONPathResolver.parse("$")
        #expect(segments == [.root])
    }

    @Test("Parses dot-notation keys")
    func parseDotKeys() {
        let segments = JSONPathResolver.parse("$.user.name")
        #expect(segments == [.root, .key("user"), .key("name")])
    }

    @Test("Parses array index")
    func parseIndex() {
        let segments = JSONPathResolver.parse("$.items[0]")
        #expect(segments == [.root, .key("items"), .index(0)])
    }

    @Test("Parses wildcard")
    func parseWildcard() {
        let segments = JSONPathResolver.parse("$[*]")
        #expect(segments == [.root, .wildcard])
    }

    @Test("Parses wildcard followed by key")
    func parseWildcardThenKey() {
        let segments = JSONPathResolver.parse("$[*].version")
        #expect(segments == [.root, .wildcard, .key("version")])
    }

    @Test("Parses nested wildcards")
    func parseNestedWildcards() {
        let segments = JSONPathResolver.parse("$[*].tags[*]")
        #expect(segments == [.root, .wildcard, .key("tags"), .wildcard])
    }

    @Test("Parses mixed index and wildcard")
    func parseMixed() {
        let segments = JSONPathResolver.parse("$.data[0].items[*].name")
        #expect(segments == [.root, .key("data"), .index(0), .key("items"), .wildcard, .key("name")])
    }

    @Test("Empty string yields no segments")
    func parseEmpty() {
        let segments = JSONPathResolver.parse("")
        #expect(segments.isEmpty)
    }

    @Test("String without $ prefix yields no segments")
    func parseNoRoot() {
        let segments = JSONPathResolver.parse("user.name")
        #expect(segments.isEmpty)
    }

    // MARK: - Exact Path Resolution

    @Test("Resolves root")
    func resolveRoot() async throws {
        let root = try await parse(#"{"a": 1}"#)
        let results = JSONPathResolver.resolve("$", in: root)
        #expect(results.count == 1)
        #expect(results[0].id == root.id)
    }

    @Test("Resolves dot-notation key")
    func resolveDotKey() async throws {
        let root = try await parse(#"{"user": {"name": "Alice"}}"#)
        let results = JSONPathResolver.resolve("$.user.name", in: root)
        #expect(results.count == 1)
        #expect(results[0].rawValue == #""Alice""#)
    }

    @Test("Resolves array index")
    func resolveArrayIndex() async throws {
        let root = try await parse(#"[10, 20, 30]"#)
        let results = JSONPathResolver.resolve("$[1]", in: root)
        #expect(results.count == 1)
        #expect(results[0].rawValue == "20")
    }

    @Test("No match for nonexistent key")
    func resolveNonexistentKey() async throws {
        let root = try await parse(#"{"a": 1}"#)
        let results = JSONPathResolver.resolve("$.zzz", in: root)
        #expect(results.isEmpty)
    }

    @Test("No match for out-of-bounds index")
    func resolveOutOfBounds() async throws {
        let root = try await parse("[1, 2]")
        let results = JSONPathResolver.resolve("$[5]", in: root)
        #expect(results.isEmpty)
    }

    // MARK: - Wildcard Resolution

    @Test("Wildcard on array returns all children")
    func wildcardArray() async throws {
        let root = try await parse("[1, 2, 3]")
        let results = JSONPathResolver.resolve("$[*]", in: root)
        #expect(results.count == 3)
    }

    @Test("Wildcard then key filters matching children")
    func wildcardThenKey() async throws {
        let json = #"[{"version": "1.0"}, {"name": "X"}, {"version": "2.0"}]"#
        let root = try await parse(json)
        let results = JSONPathResolver.resolve("$[*].version", in: root)
        #expect(results.count == 2)
        #expect(results[0].rawValue == #""1.0""#)
        #expect(results[1].rawValue == #""2.0""#)
    }

    @Test("Wildcard on object fans out to all values")
    func wildcardOnObject() async throws {
        let root = try await parse(#"{"a": {"x": 1}, "b": {"x": 2}}"#)
        let results = JSONPathResolver.resolve("$[*].x", in: root)
        #expect(results.count == 2)
    }

    @Test("Wildcard with no matches returns empty")
    func wildcardNoMatch() async throws {
        let json = #"[{"name": "A"}, {"name": "B"}]"#
        let root = try await parse(json)
        let results = JSONPathResolver.resolve("$[*].zzz", in: root)
        #expect(results.isEmpty)
    }

    @Test("Nested wildcards")
    func nestedWildcards() async throws {
        let json = #"[{"tags": ["a", "b"]}, {"tags": ["c"]}]"#
        let root = try await parse(json)
        let results = JSONPathResolver.resolve("$[*].tags[*]", in: root)
        #expect(results.count == 3)
        #expect(results[0].rawValue == #""a""#)
        #expect(results[1].rawValue == #""b""#)
        #expect(results[2].rawValue == #""c""#)
    }

    @Test("Wildcard after key")
    func keyThenWildcard() async throws {
        let json = #"{"items": [{"id": 1}, {"id": 2}, {"id": 3}]}"#
        let root = try await parse(json)
        let results = JSONPathResolver.resolve("$.items[*].id", in: root)
        #expect(results.count == 3)
        #expect(results[0].rawValue == "1")
        #expect(results[2].rawValue == "3")
    }

    @Test("Wildcard on empty array returns empty")
    func wildcardEmptyArray() async throws {
        let root = try await parse("[]")
        let results = JSONPathResolver.resolve("$[*]", in: root)
        #expect(results.isEmpty)
    }

    @Test("Wildcard on primitive returns empty")
    func wildcardOnPrimitive() async throws {
        let root = try await parse(#"{"x": 42}"#)
        let results = JSONPathResolver.resolve("$.x[*]", in: root)
        #expect(results.isEmpty)
    }

    // MARK: - resolveToDisplayNode

    @Test("Display node for exact path returns node directly")
    func displayNodeExact() async throws {
        let root = try await parse(#"{"name": "Alice"}"#)
        let result = JSONPathResolver.resolveToDisplayNode("$.name", in: root)
        #expect(result != nil)
        #expect(result?.jsonPath == "$.name")
        #expect(result?.jsonType == .string)
    }

    @Test("Display node for no match returns nil")
    func displayNodeNoMatch() async throws {
        let root = try await parse(#"{"a": 1}"#)
        let result = JSONPathResolver.resolveToDisplayNode("$.zzz", in: root)
        #expect(result == nil)
    }

    @Test("Display node for wildcard creates virtual array")
    func displayNodeWildcard() async throws {
        let json = #"[{"v": 1}, {"v": 2}, {"v": 3}]"#
        let root = try await parse(json)
        let result = JSONPathResolver.resolveToDisplayNode("$[*].v", in: root)

        #expect(result != nil)
        #expect(result?.jsonType == .array)
        #expect(result?.childCount == 3)
        #expect(result?.depth == 0)
        #expect(result?.jsonPath == "$[*].v")
    }

    @Test("Virtual array children are re-indexed")
    func virtualArrayReindex() async throws {
        let json = #"[{"v": 10}, {"v": 20}]"#
        let root = try await parse(json)
        let result = JSONPathResolver.resolveToDisplayNode("$[*].v", in: root)!

        #expect(result.children[0].key == "[0]")
        #expect(result.children[1].key == "[1]")
        #expect(result.children[0].depth == 1)
        #expect(result.children[0].parentPath == "$[*].v")
    }

    @Test("Virtual array display value shows result count")
    func virtualArrayDisplayValue() async throws {
        let json = #"[{"id": 1}, {"id": 2}]"#
        let root = try await parse(json)
        let result = JSONPathResolver.resolveToDisplayNode("$[*].id", in: root)!
        #expect(result.displayValue.contains("2"))
        #expect(result.displayValue.contains("results"))
    }

    @Test("Single wildcard result returns node directly, not wrapped")
    func singleWildcardResult() async throws {
        let json = #"[{"v": 1}]"#
        let root = try await parse(json)
        let result = JSONPathResolver.resolveToDisplayNode("$[*].v", in: root)

        #expect(result != nil)
        #expect(result?.jsonType == .number)
        #expect(result?.rawValue == "1")
    }

    // MARK: - Complex Paths

    @Test("Deep nested path with wildcard")
    func deepNestedWildcard() async throws {
        let json = #"{"data": {"users": [{"profile": {"age": 25}}, {"profile": {"age": 30}}]}}"#
        let root = try await parse(json)
        let results = JSONPathResolver.resolve("$.data.users[*].profile.age", in: root)
        #expect(results.count == 2)
        #expect(results[0].rawValue == "25")
        #expect(results[1].rawValue == "30")
    }

    @Test("Index then wildcard")
    func indexThenWildcard() async throws {
        let json = #"[[1, 2], [3, 4]]"#
        let root = try await parse(json)
        let results = JSONPathResolver.resolve("$[0][*]", in: root)
        #expect(results.count == 2)
        #expect(results[0].rawValue == "1")
        #expect(results[1].rawValue == "2")
    }

    @Test("Multiple wildcards produce cartesian fan-out")
    func doubleWildcard() async throws {
        let json = #"[[1, 2], [3]]"#
        let root = try await parse(json)
        let results = JSONPathResolver.resolve("$[*][*]", in: root)
        #expect(results.count == 3)
    }

    @Test("Wildcard on objects extracts all values for a shared key")
    func wildcardObjectSharedKey() async throws {
        let json = #"{"servers": {"us": {"port": 80}, "eu": {"port": 443}}}"#
        let root = try await parse(json)
        let results = JSONPathResolver.resolve("$.servers[*].port", in: root)
        #expect(results.count == 2)
    }

    // MARK: - Edge Cases

    @Test("Invalid path returns empty")
    func invalidPath() async throws {
        let root = try await parse(#"{"a": 1}"#)
        let results = JSONPathResolver.resolve("not-a-path", in: root)
        #expect(results.isEmpty)
    }

    @Test("Root-only wildcard path on non-collection")
    func wildcardOnNonCollection() async throws {
        let root = try await parse(#""hello""#)
        let results = JSONPathResolver.resolve("$[*]", in: root)
        #expect(results.isEmpty)
    }

    // MARK: - Helper

    private func parse(_ json: String) async throws -> JSONNode {
        try await JSONTreeParser().parse(json)
    }
}
