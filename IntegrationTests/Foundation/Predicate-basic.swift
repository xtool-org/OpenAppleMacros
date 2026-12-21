import Foundation

struct Item {
    var id: Int
    var name: String
}

func byID(_ id: Int) -> Predicate<Item> {
    #Predicate<Item> { $0.id == id }
}

let inferred: Predicate<Item> = #Predicate { item in item.id > 3 && item.name != "" }
