import Foundation

struct Item {
    var count: Int
    var price: Double
    var tag: String?
}

let arithmetic = #Predicate<Item> { ($0.count + 1) * 2 - 3 >= 10 || $0.count % 2 == 0 }
let division = #Predicate<Item> { $0.price / 2.0 < 5.0 }
let negation = #Predicate<Item> { !($0.count == 0) && -$0.count < 0 }
let ranges = #Predicate<Item> { (1...5).contains($0.count) || (10..<20).contains($0.count) }
let nilCoalesce = #Predicate<Item> { ($0.tag ?? "none") == "none" }
let forceUnwrap = #Predicate<Item> { $0.tag != nil && $0.tag! == "a" }
