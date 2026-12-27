import AppIntents
import CoreSpotlight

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

    @ComputedProperty(indexingKey: \.title) var title: String { id }
    @ComputedProperty(title: "Name", indexingKey: \.displayName) var name: String { id }
    @ComputedProperty(customIndexingKey: CSCustomAttributeKey(keyName: "note_code")!) var code: String { id }
}
