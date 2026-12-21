import Foundation

struct Item {
    var count: Int
    var name: String
}

let count = #Expression<Item, Int> { $0.count * 2 }
let comparison = #Expression<Int, Bool> { $0 > 3 }
let multiple = #Expression<Item, Int, Bool> { item, value in item.count == value }
let string = #Expression<Item, String> { $0.name.localizedStandardContains("a") ? $0.name : "" }
let unsupported = #Expression<Item, Bool> { $0.name.hasPrefix("a") }
