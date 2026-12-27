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

    @ComputedProperty(title: "Label") var label: String { get async { id } }
    @AppIntents.ComputedProperty var qualified: String { get async { id } }
}
