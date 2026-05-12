import Foundation

/// Resolves JSON path expressions — including `[*]` wildcards — against a ``JSONNode`` tree.
///
/// Supports paths like:
/// - `$.user.name` — exact key traversal
/// - `$[0].title` — array index access
/// - `$[*].version` — fan-out across all array elements
/// - `$.data[*].tags[*]` — nested wildcards
///
/// ```swift
/// let results = JSONPathResolver.resolve("$[*].version", in: root)
/// ```
public enum JSONPathResolver {

    /// Resolves a path expression against a root node.
    ///
    /// Returns all nodes matching the path. For paths without wildcards
    /// this is either zero or one node. For wildcard paths it may be many.
    /// - Parameters:
    ///   - path: A JSON path expression (e.g. `$[*].name`).
    ///   - root: The root node to resolve against.
    /// - Returns: Matched nodes in tree traversal order.
    public static func resolve(_ path: String, in root: JSONNode) -> [JSONNode] {
        let segments = parse(path)
        guard let first = segments.first, first == .root else { return [] }
        let remaining = Array(segments.dropFirst())
        return resolveSegments(remaining, from: [root])
    }

    /// Resolves a path and wraps multiple results in a virtual array node.
    ///
    /// - If no nodes match, returns `nil`.
    /// - If exactly one node matches, returns that node directly.
    /// - If multiple nodes match, returns a synthetic array node whose
    ///   children are re-indexed copies of the matched nodes.
    /// - Parameters:
    ///   - path: A JSON path expression.
    ///   - root: The root node to resolve against.
    /// - Returns: A single node representing the result, or `nil`.
    public static func resolveToDisplayNode(_ path: String, in root: JSONNode) -> JSONNode? {
        let matches = resolve(path, in: root)
        switch matches.count {
        case 0: return nil
        case 1: return matches[0]
        default: return buildVirtualArray(path: path, matches: matches)
        }
    }

    // MARK: - Segment Parsing

    enum Segment: Equatable {
        case root
        case key(String)
        case index(Int)
        case wildcard
    }

    static func parse(_ path: String) -> [Segment] {
        var segments: [Segment] = []
        var remaining = path[path.startIndex...]

        guard remaining.hasPrefix("$") else { return [] }
        segments.append(.root)
        remaining = remaining.dropFirst()

        while !remaining.isEmpty {
            if remaining.hasPrefix(".") {
                remaining = remaining.dropFirst()
                let (key, rest) = consumeKey(remaining)
                if !key.isEmpty {
                    segments.append(.key(key))
                }
                remaining = rest
            } else if remaining.hasPrefix("[") {
                let (seg, rest) = consumeBracket(remaining)
                if let seg {
                    segments.append(seg)
                }
                remaining = rest
            } else {
                let (key, rest) = consumeKey(remaining)
                if !key.isEmpty {
                    segments.append(.key(key))
                }
                remaining = rest
            }
        }

        return segments
    }

    private static func consumeKey(_ input: Substring) -> (String, Substring) {
        var end = input.startIndex
        while end < input.endIndex && input[end] != "." && input[end] != "[" {
            end = input.index(after: end)
        }
        return (String(input[input.startIndex..<end]), input[end...])
    }

    private static func consumeBracket(_ input: Substring) -> (Segment?, Substring) {
        guard input.hasPrefix("["),
              let closeBracket = input.firstIndex(of: "]") else {
            return (nil, input.dropFirst())
        }
        let inner = input[input.index(after: input.startIndex)..<closeBracket]
        let rest = input[input.index(after: closeBracket)...]

        if inner == "*" {
            return (.wildcard, rest)
        } else if let idx = Int(inner) {
            return (.index(idx), rest)
        } else {
            return (.key(String(inner)), rest)
        }
    }

    // MARK: - Resolution

    private static func resolveSegments(_ segments: [Segment], from nodes: [JSONNode]) -> [JSONNode] {
        guard let segment = segments.first else { return nodes }
        let remaining = Array(segments.dropFirst())

        var next: [JSONNode] = []

        for node in nodes {
            switch segment {
            case .root:
                next.append(node)

            case .key(let key):
                if let child = node.children.first(where: { $0.key == key }) {
                    next.append(child)
                }

            case .index(let idx):
                if idx >= 0 && idx < node.children.count {
                    next.append(node.children[idx])
                }

            case .wildcard:
                next.append(contentsOf: node.children)
            }
        }

        return resolveSegments(remaining, from: next)
    }

    // MARK: - Virtual Node

    private static func buildVirtualArray(path: String, matches: [JSONNode]) -> JSONNode {
        let children = matches.enumerated().map { index, original in
            JSONNode(
                key: "[\(index)]",
                jsonPath: "\(path)[\(index)]",
                jsonType: original.jsonType,
                depth: 1,
                parentPath: path,
                rawValue: original.rawValue,
                displayValue: original.displayValue,
                children: original.children
            )
        }

        return JSONNode(
            key: nil,
            jsonPath: path,
            jsonType: .array,
            depth: 0,
            parentPath: nil,
            rawValue: "[\(matches.count) results]",
            displayValue: "[\(matches.count) \(matches.count == 1 ? "result" : "results")]",
            children: children
        )
    }
}
