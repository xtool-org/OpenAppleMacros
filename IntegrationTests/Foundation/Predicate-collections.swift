import Foundation

struct Item {
    var tags: [String]
    var scores: [String: Int]
}

let contains = #Predicate<Item> { $0.tags.contains("x") }
let containsWhere = #Predicate<Item> { $0.tags.contains { $0.count > 2 } }
let allSatisfy = #Predicate<Item> { $0.tags.allSatisfy { !$0.isEmpty } }
let filtered = #Predicate<Item> { $0.tags.filter { $0 == "a" }.count == 1 }
let subscripts = #Predicate<Item> { $0.tags[0] == "a" && $0.scores["a", default: 0] > 1 }
let minMax = #Predicate<Item> { ($0.tags.min() ?? "") < ($0.tags.max() ?? "") }
let keyPathFunction = #Predicate<Item> { $0.tags.contains(where: \.isEmpty) }
