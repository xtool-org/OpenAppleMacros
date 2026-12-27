import AppIntents

@available(macOS 26.0, *)
struct NoteQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [NoteEntity] { [] }
}

@available(macOS 26.0, *)
struct NoteEntity: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation { "Note" }
    static var defaultQuery: NoteQuery { NoteQuery() }

    var id: String
    var displayRepresentation: DisplayRepresentation { DisplayRepresentation(title: "\(id)") }

    @DeferredProperty var stored: String
    @DeferredProperty var synchronous: String { "" }
    @DeferredProperty var throwing: String { get throws { "" } }
    @DeferredProperty static var shared: String { get async { "" } }
}
