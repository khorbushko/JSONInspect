import Foundation

/// Parses raw JSON into a ``JSONNode`` tree.
///
/// `JSONTreeParser` is an `actor`, so all parsing runs off the main thread.
/// Object keys are sorted alphabetically in the resulting tree.
///
/// ```swift
/// let parser = JSONTreeParser()
/// let root = try await parser.parse(jsonString)
/// ```
public actor JSONTreeParser {
    public init() {}

    /// Parses a JSON string into a node tree.
    /// - Parameter jsonString: A UTF-8 encoded JSON string.
    /// - Returns: The root ``JSONNode`` of the parsed tree.
    /// - Throws: ``JSONParserError`` if the input is not valid UTF-8 or valid JSON.
    public func parse(_ jsonString: String) throws -> JSONNode {
        guard let data = jsonString.data(using: .utf8) else {
            throw JSONParserError.invalidEncoding
        }
        return try parse(data)
    }

    /// Parses raw JSON data into a node tree.
    /// - Parameter data: JSON data.
    /// - Returns: The root ``JSONNode`` of the parsed tree.
    /// - Throws: ``JSONParserError`` if the data is not valid JSON.
    public func parse(_ data: Data) throws -> JSONNode {
        let raw: Any
        do {
            raw = try JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])
        } catch {
            throw JSONParserError.invalidJSON(error)
        }
        return buildNode(key: nil, value: raw, path: "$", depth: 0, parentPath: nil)
    }

    // MARK: - Tree Construction

    private func buildNode(
        key: String?,
        value: Any,
        path: String,
        depth: Int,
        parentPath: String?
    ) -> JSONNode {
        switch value {
            case let dict as [String: Any]:
                return buildObjectNode(key: key, dict: dict, path: path, depth: depth, parentPath: parentPath)
            case let arr as [Any]:
                return buildArrayNode(key: key, array: arr, path: path, depth: depth, parentPath: parentPath)
            case let str as String:
                return JSONNode(
                    key: key, jsonPath: path, jsonType: .string,
                    depth: depth, parentPath: parentPath,
                    rawValue: "\"\(str)\"", displayValue: "\"\(str)\"",
                    children: []
                )
            case let num as NSNumber:
                if num.isBoolValue {
                    let boolVal = num.boolValue
                    return JSONNode(
                        key: key, jsonPath: path, jsonType: .bool,
                        depth: depth, parentPath: parentPath,
                        rawValue: boolVal ? "true" : "false",
                        displayValue: boolVal ? "true" : "false",
                        children: []
                    )
                }
                let numStr = "\(num)"
                return JSONNode(
                    key: key, jsonPath: path, jsonType: .number,
                    depth: depth, parentPath: parentPath,
                    rawValue: numStr, displayValue: numStr,
                    children: []
                )
            case is NSNull:
                return JSONNode(
                    key: key, jsonPath: path, jsonType: .null,
                    depth: depth, parentPath: parentPath,
                    rawValue: "null", displayValue: "null",
                    children: []
                )
            default:
                let desc = String(describing: value)
                return JSONNode(
                    key: key, jsonPath: path, jsonType: .string,
                    depth: depth, parentPath: parentPath,
                    rawValue: desc, displayValue: desc,
                    children: []
                )
        }
    }

    private func buildObjectNode(
        key: String?,
        dict: [String: Any],
        path: String,
        depth: Int,
        parentPath: String?
    ) -> JSONNode {
        let sortedKeys = dict.keys.sorted()
        let children = sortedKeys.map { childKey in
            let childPath = "\(path).\(childKey)"
            return buildNode(
                key: childKey, value: dict[childKey]!,
                path: childPath, depth: depth + 1, parentPath: path
            )
        }
        let raw = formatRawJSON(value: dict)
        return JSONNode(
            key: key, jsonPath: path, jsonType: .object,
            depth: depth, parentPath: parentPath,
            rawValue: raw,
            displayValue: "{\(dict.count) \(dict.count == 1 ? "key" : "keys")}",
            children: children
        )
    }

    private func buildArrayNode(
        key: String?,
        array: [Any],
        path: String,
        depth: Int,
        parentPath: String?
    ) -> JSONNode {
        let children = array.enumerated().map { index, element in
            let childPath = "\(path)[\(index)]"
            return buildNode(
                key: "[\(index)]", value: element,
                path: childPath, depth: depth + 1, parentPath: path
            )
        }
        let raw = formatRawJSON(value: array)
        return JSONNode(
            key: key, jsonPath: path, jsonType: .array,
            depth: depth, parentPath: parentPath,
            rawValue: raw,
            displayValue: "[\(array.count) \(array.count == 1 ? "item" : "items")]",
            children: children
        )
    }

    private func formatRawJSON(value: Any) -> String {
        guard let data = try? JSONSerialization.data(withJSONObject: value, options: [.sortedKeys]),
              let str = String(data: data, encoding: .utf8) else {
            return String(describing: value)
        }
        return str
    }
}

// MARK: - Helpers

extension NSNumber {
    fileprivate var isBoolValue: Bool {
        CFBooleanGetTypeID() == CFGetTypeID(self)
    }
}

/// Errors produced by ``JSONTreeParser`` during parsing.
public enum JSONParserError: Error, LocalizedError {
    /// The input string could not be encoded as UTF-8.
    case invalidEncoding
    /// The input data is not valid JSON. The associated value contains the underlying error.
    case invalidJSON(Error)

    public var errorDescription: String? {
        switch self {
            case .invalidEncoding:
                "Input string has invalid encoding."
            case .invalidJSON(let error): 
                "Invalid JSON: \(error.localizedDescription)"
        }
    }
}
