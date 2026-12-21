import Foundation

class Animal {}
class Dog: Animal {
    var name = ""
}

struct Item {
    var flag: Bool
    var count: Int
}

let ternary = #Predicate<Item> { $0.flag ? $0.count > 1 : $0.count < 1 }
let ifExpr = #Predicate<Item> {
    if $0.flag {
        $0.count > 1
    } else if $0.count == 0 {
        true
    } else {
        false
    }
}
let doBlock = #Predicate<Item> { item in
    do {
        item.flag
    }
}
let explicitReturn = #Predicate<Item> { item in
    return item.flag
}
let typeCheck = #Predicate<Animal> { $0 is Dog }
let conditionalCast = #Predicate<Animal> { ($0 as? Dog)?.name == "Rex" }
let forcedCast = #Predicate<Animal> { ($0 as! Dog).name == "Rex" }
