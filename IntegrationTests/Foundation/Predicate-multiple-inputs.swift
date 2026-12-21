import Foundation

let none = #Predicate { true }
let two = #Predicate<Int, String> { number, string in
    string.count == number
}
let shorthand = #Predicate<Int, Int> { $0 < $1 }
let explicitTypes = #Predicate<Int> { (value: Int) in value > 0 }
