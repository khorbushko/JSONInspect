import SwiftUI

#if DEBUG
enum PreviewData {

    static let sampleJSON = """
    {
    "user":{
      "name":"kyryl",
      "age":30,
      "active":true,
      "email":"khorbushko@gmail.com",
      "tags":[
         "swift",
         "ios",
         "developer"
      ],
      "address":{
         "city":"Lviv",
         "state":"unknown"
      },
      "blog":{
         "url":"khorbushko.github.io",
         "posts_count":1000
      }
    },
    "items":[
      {
         "id":1,
         "title":"Book",
         "price":12.99
      },
      {
         "id":2,
         "title":"Pen",
         "price":1.50
      }
    ],
    "metadata":{
      "version":"2.0",
      "debug":false
    }
    }
    """

    static let style = JSONTreeViewStyle.gitHubDark
    static let lightStyle = JSONTreeViewStyle.gitHubLight
    static let localization = JSONTreeLocalization.default
    static let configuration = JSONTreeConfiguration.default

    static func sampleRow(
        key: String? = "name",
        path: String = "$.user.name",
        type: JSONType = .string,
        depth: Int = 2,
        rawValue: String = "\"Olha\"",
        displayValue: String = "\"Olha\"",
        children: [JSONNode] = []
    ) -> FlatRow {
        let node = JSONNode(
            key: key,
            jsonPath: path,
            jsonType: type,
            depth: depth,
            parentPath: "$.user",
            rawValue: rawValue,
            displayValue: displayValue,
            children: children
        )
        return FlatRow(id: node.id, node: node, lineNumber: 1, kind: .node)
    }

    static func objectRow(
        key: String = "user",
        path: String = "$.user",
        depth: Int = 1,
        childCount: Int = 3
    ) -> FlatRow {
        let children = (0..<childCount).map { i in
            JSONNode(
                key: "child\(i)",
                jsonPath: "\(path).child\(i)",
                jsonType: .string,
                depth: depth + 1,
                parentPath: path,
                rawValue: "\"val\(i)\"",
                displayValue: "\"val\(i)\"",
                children: []
            )
        }
        let node = JSONNode(
            key: key,
            jsonPath: path,
            jsonType: .object,
            depth: depth,
            parentPath: "$",
            rawValue: "{}",
            displayValue: "{\(childCount) keys}",
            children: children
        )
        return FlatRow(id: node.id, node: node, lineNumber: 1, kind: .node)
    }

    static func closingBracketRow(for objectRow: FlatRow, lineNumber: Int = 5) -> FlatRow {
        FlatRow(
            id: objectRow.id + ".__close",
            node: objectRow.node,
            lineNumber: lineNumber,
            kind: .closingBracket(objectRow.node.jsonType)
        )
    }
}
#endif
