import AppIntents

@available(macOS 26.0, *)
struct BoxQuery<T: Sendable>: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [Box<T>] { [] }
}

@available(macOS 26.0, *)
struct Box<T: Sendable>: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation { "Box" }
    static var defaultQuery: BoxQuery<T> { BoxQuery<T>() }
    var id: String
    var displayRepresentation: DisplayRepresentation { DisplayRepresentation(title: "\(id)") }
    @ComputedProperty var label: String { id }
    @DeferredProperty var later: String { get async { id } }
}
