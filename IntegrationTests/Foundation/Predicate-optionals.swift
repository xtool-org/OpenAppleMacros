import Foundation

struct Owner {
    var name: String?
}

struct Item {
    var owner: Owner?
    var tag: String?
}

let chaining = #Predicate<Item> { $0.owner?.name == "Kim" }
let ifLet = #Predicate<Item> { item in
    if let tag = item.tag {
        tag.starts(with: "a")
    } else {
        false
    }
}
let flatMapped = #Predicate<Item> { $0.tag.flatMap { $0.isEmpty } ?? true }
