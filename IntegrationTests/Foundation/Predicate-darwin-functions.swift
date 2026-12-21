import Foundation

struct Item {
    var name: String
}

let standardContains = #Predicate<Item> { $0.name.localizedStandardContains("a") }
let ascending = ComparisonResult.orderedAscending
let same = ComparisonResult.orderedSame

let localizedCompare = #Predicate<Item> { $0.name.localizedCompare("b") == ascending }
let caseInsensitive = #Predicate<Item> { $0.name.caseInsensitiveCompare("c") == same }

let inner = #Predicate<Item> { $0.name.isEmpty }
let evaluate = #Predicate<Item> { inner.evaluate($0) }
