import Foundation

struct Item {
    var name: String
    var count: Int
}

let unknownFunction = #Predicate<Item> { $0.name.hasPrefix("a") }
let suggestion = #Predicate<Item> { $0.name.localizedCaseInsensitiveContains("a") }
let declaration = #Predicate<Item> { item in
    let x = 1
    return item.count == x
}
let loop = #Predicate<Item> { item in
    for _ in 0..<1 {}
    return true
}
let assignment = #Predicate<Item> { item in item.count = 3 }
let closureArgument = #Predicate<Item>({ $0.count > 1 })
let globalFunction = #Predicate<Item> { abs($0.count) > 1 }
let implicitMember = #Predicate<Item> { $0.name.localizedCompare("b") == .orderedAscending }
