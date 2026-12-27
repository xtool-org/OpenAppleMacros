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

    @ComputedProperty(
        title: "Title",
        indexingKey: \.title
    ) var title: String { id }
}
