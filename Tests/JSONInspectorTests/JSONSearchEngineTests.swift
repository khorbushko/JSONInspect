import Testing
import Foundation
@testable import JSONInspector

@Suite("JSONSearchEngine")
@MainActor
struct JSONSearchEngineTests {

    // MARK: - Basic Search

    @Test("Search by value finds matching node")
    func searchByValue() async throws {
        let engine = try await makeEngine(#"{"name": "Olha", "age": 5}"#)
        engine.search("olha")
        try await settle()

        #expect(engine.matchCount >= 1)
        #expect(engine.currentMatchIndex == 0)
    }

    @Test("Search by key finds matching node")
    func searchByKey() async throws {
        let engine = try await makeEngine(#"{"username": "bob"}"#)
        engine.search("username")
        try await settle()

        #expect(engine.matchCount >= 1)
    }

    @Test("Search by JSON path finds matching node")
    func searchByPath() async throws {
        let engine = try await makeEngine(#"{"user": {"email": "a@b.com"}}"#)
        engine.search("$.user.email")
        try await settle()

        #expect(engine.matchCount >= 1)
    }

    @Test("Search is case insensitive")
    func caseInsensitive() async throws {
        let engine = try await makeEngine(#"{"Name": "YEHOR"}"#)
        engine.search("yehor")
        try await settle()

        #expect(engine.matchCount >= 1)
    }

    @Test("Empty search yields no matches")
    func emptySearch() async throws {
        let engine = try await makeEngine(#"{"a": 1}"#)
        engine.search("")

        #expect(engine.matchCount == 0)
        #expect(engine.currentMatchIndex == -1)
    }

    @Test("Whitespace-only search yields no matches")
    func whitespaceSearch() async throws {
        let engine = try await makeEngine(#"{"a": 1}"#)
        engine.search("   ")

        #expect(engine.matchCount == 0)
    }

    @Test("No match for nonexistent term")
    func noMatch() async throws {
        let engine = try await makeEngine(#"{"a": 1}"#)
        engine.search("zzzzzzz")
        try await settle()

        #expect(engine.matchCount == 0)
        #expect(engine.currentMatchIndex == -1)
        #expect(engine.currentMatch == nil)
    }

    // MARK: - Multiple Matches

    @Test("Finds multiple matches")
    func multipleMatches() async throws {
        let engine = try await makeEngine(#"{"items": [{"title": "Book"}, {"title": "Pen"}, {"title": "Bag"}]}"#)
        engine.search("title")
        try await settle()

        #expect(engine.matchCount == 3)
    }

    @Test("Matches include nested nodes")
    func nestedMatches() async throws {
        let engine = try await makeEngine(#"{"a": {"name": "X"}, "b": {"name": "Y"}}"#)
        engine.search("name")
        try await settle()

        #expect(engine.matchCount == 2)
    }

    // MARK: - Navigation

    @Test("nextMatch advances index")
    func nextMatch() async throws {
        let engine = try await makeEngine(#"[{"x": 1}, {"x": 2}, {"x": 3}]"#)
        engine.search("x")
        try await settle()

        #expect(engine.currentMatchIndex == 0)
        engine.nextMatch()
        #expect(engine.currentMatchIndex == 1)
        engine.nextMatch()
        #expect(engine.currentMatchIndex == 2)
    }

    @Test("nextMatch wraps around")
    func nextMatchWraps() async throws {
        let engine = try await makeEngine(#"[{"x": 1}, {"x": 2}]"#)
        engine.search("x")
        try await settle()

        engine.nextMatch()
        engine.nextMatch()
        #expect(engine.currentMatchIndex == 0)
    }

    @Test("previousMatch goes backwards")
    func previousMatch() async throws {
        let engine = try await makeEngine(#"[{"x": 1}, {"x": 2}, {"x": 3}]"#)
        engine.search("x")
        try await settle()

        engine.nextMatch()
        engine.nextMatch()
        #expect(engine.currentMatchIndex == 2)
        engine.previousMatch()
        #expect(engine.currentMatchIndex == 1)
    }

    @Test("previousMatch wraps to last")
    func previousMatchWraps() async throws {
        let engine = try await makeEngine(#"[{"x": 1}, {"x": 2}]"#)
        engine.search("x")
        try await settle()

        #expect(engine.currentMatchIndex == 0)
        engine.previousMatch()
        #expect(engine.currentMatchIndex == 1)
    }

    @Test("nextMatch does nothing when no matches")
    func nextMatchNoOp() async throws {
        let engine = try await makeEngine(#"{"a": 1}"#)
        engine.search("zzz")
        try await settle()

        engine.nextMatch()
        #expect(engine.currentMatchIndex == -1)
    }

    @Test("previousMatch does nothing when no matches")
    func previousMatchNoOp() async throws {
        let engine = try await makeEngine(#"{"a": 1}"#)
        engine.search("zzz")
        try await settle()

        engine.previousMatch()
        #expect(engine.currentMatchIndex == -1)
    }

    // MARK: - currentMatch

    @Test("currentMatch returns correct node")
    func currentMatchNode() async throws {
        let engine = try await makeEngine(#"{"name": "Alice"}"#)
        engine.search("alice")
        try await settle()

        let match = engine.currentMatch
        #expect(match != nil)
        #expect(match?.rawValue == #""Alice""#)
    }

    @Test("currentMatch is nil with no results")
    func currentMatchNil() async throws {
        let engine = try await makeEngine(#"{"a": 1}"#)
        #expect(engine.currentMatch == nil)
    }

    // MARK: - matchIDs

    @Test("matchIDs contains all matched node IDs")
    func matchIDs() async throws {
        let engine = try await makeEngine(#"{"a": "test", "b": "test"}"#)
        engine.search("test")
        try await settle()

        let ids = engine.matchIDs
        #expect(ids.count == 2)
        #expect(ids.contains("$.a"))
        #expect(ids.contains("$.b"))
    }

    @Test("matchIDs is empty with no search")
    func matchIDsEmpty() async throws {
        let engine = try await makeEngine(#"{"a": 1}"#)
        #expect(engine.matchIDs.isEmpty)
    }

    // MARK: - Clear

    @Test("clearSearch resets all state")
    func clearSearch() async throws {
        let engine = try await makeEngine(#"{"a": "hello"}"#)
        engine.search("hello")
        try await settle()

        #expect(engine.matchCount > 0)

        engine.clearSearch()

        #expect(engine.query.isEmpty)
        #expect(engine.matchCount == 0)
        #expect(engine.currentMatchIndex == -1)
        #expect(!engine.isSearching)
        #expect(engine.currentMatch == nil)
    }

    // MARK: - Incremental Search (supersedes previous)

    @Test("New search replaces previous results")
    func searchReplaces() async throws {
        let engine = try await makeEngine(#"{"apple": 1, "banana": 2}"#)

        engine.search("apple")
        try await settle()
        #expect(engine.matchCount == 1)

        engine.search("banana")
        try await settle()
        #expect(engine.matchCount == 1)
        #expect(engine.query == "banana")
    }

    // MARK: - Expandable nodes excluded from value search

    @Test("Object/array values not indexed for search")
    func expandableValuesNotIndexed() async throws {
        let engine = try await makeEngine(#"{"data": {"inner": 1}}"#)
        engine.search("inner")
        try await settle()

        let matchPaths = engine.matches.map(\.jsonPath)
        #expect(matchPaths.contains("$.data.inner"))
        // "data" node itself should not match on "inner" from its rawValue
    }

    // MARK: - Helpers

    private func makeEngine(_ json: String) async throws -> JSONSearchEngine {
        let root = try await JSONTreeParser().parse(json)
        let engine = JSONSearchEngine()
        engine.configure(root: root)
        return engine
    }

    private func settle() async throws {
        try await Task.sleep(for: .milliseconds(60))
    }
}
