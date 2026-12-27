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

    @ComputedProperty let immutable: String = ""
    @ComputedProperty var stored: String
    @ComputedProperty var storedDefault: String = ""
    @ComputedProperty var observed: String = "" { didSet {} }
    @ComputedProperty var first: String, second: String
    @ComputedProperty var missingType { "" }
    @ComputedProperty var throwing: String { get throws { "" } }
    @ComputedProperty static var shared: String { "" }
    @ComputedProperty var implicitlyUnwrapped: String! { "" }
    @ComputedProperty func function() -> String { "" }
}
