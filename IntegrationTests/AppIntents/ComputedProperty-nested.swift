import AppIntents

@available(macOS 26.0, *)
enum Outer {
    struct InnerQuery: EntityQuery {
        func entities(for identifiers: [String]) async throws -> [InnerEntity] { [] }
    }

    struct InnerEntity: AppEntity {
        static var typeDisplayRepresentation: TypeDisplayRepresentation { "Inner" }
        static var defaultQuery: InnerQuery { InnerQuery() }

        var id: String
        var storage: String
        var displayRepresentation: DisplayRepresentation { DisplayRepresentation(title: "\(id)") }

        @ComputedProperty(title: "Optional") var optional: String? { storage }
        @ComputedProperty(title: "ReadWrite") var readWrite: String {
            get { storage }
            set { storage = newValue }
        }
    }
}
