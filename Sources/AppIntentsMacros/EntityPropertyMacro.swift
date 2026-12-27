import OpenAppleMacrosBase
import SwiftDiagnostics

/// Implements both `@ComputedProperty` and `@DeferredProperty`.
struct EntityPropertyMacro: PeerMacro, AccessorMacro {
    static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        let property = try EntityProperty(declaration, attribute: node)
        guard let entity = enclosingTypeName(in: context) else {
            throw diagnostic("Internal error in @Unknown: No lexical context found", at: declaration)
        }

        let name = property.name
        let accessor: String
        switch property.kind {
        case .computed:
            accessor = "\(property.hasSetter ? "getSetter" : "getter"): \\\(entity).\(name)"
        case .deferred:
            let effects = property.isThrowing ? "try await" : "await"
            accessor = "asyncGetter: { (entity: Self) in \(effects) entity.\(name) }"
        }

        let arguments = ["identifier: \"\(name)\"", node.forwardedArguments, accessor]
            .compactMap { $0 }
            .joined(separator: ",")
        return [
            "var _\(raw: name) = EntityProperty<\(property.type)>(\(raw: arguments))",
            """
            var $\(raw: name): EntityProperty<\(property.type)> {
                _\(raw: name)
            }
            """,
        ]
    }

    // The property keeps its own accessors, but Apple's macro reports invalid properties
    // from this role as well.
    static func expansion(
        of node: AttributeSyntax,
        providingAccessorsOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [AccessorDeclSyntax] {
        _ = try EntityProperty(declaration, attribute: node)
        return []
    }
}

private enum EntityPropertyKind: String {
    case computed = "ComputedProperty"
    case deferred = "DeferredProperty"
}

private struct EntityProperty {
    var kind: EntityPropertyKind
    /// The name as written, including any backticks.
    var name: String
    var type: TypeSyntax
    var isThrowing: Bool
    var hasSetter: Bool

    init(_ declaration: some DeclSyntaxProtocol, attribute: AttributeSyntax) throws {
        kind = attribute.baseName?.text == EntityPropertyKind.deferred.rawValue ? .deferred : .computed
        let macro = kind.rawValue

        func unsupported(_ feature: String, use replacement: String) -> DiagnosticsError {
            diagnostic(
                "\(feature) are not supported for @\(macro), use @\(replacement)",
                at: declaration,
                fixIt: attribute.baseName.map { baseName in
                    FixIt(
                        message: EntityPropertyDiagnostic("Replace @\(macro) with @\(replacement)"),
                        changes: [.replace(
                            oldNode: Syntax(baseName),
                            newNode: Syntax(baseName.with(\.tokenKind, .identifier(replacement)))
                        )]
                    )
                }
            )
        }

        guard let variable = declaration.as(VariableDeclSyntax.self) else {
            throw diagnostic("\(macro) can only be applied to variable declarations", at: declaration)
        }
        guard variable.bindingSpecifier.tokenKind == .keyword(.var) else {
            throw diagnostic("\(macro) can only be applied to `var` properties", at: declaration)
        }

        // The compiler itself rejects multiple bindings.
        let binding = variable.bindings.first
        let effects: AccessorEffectSpecifiersSyntax?
        switch binding?.accessorBlock?.accessors {
        case .getter:
            effects = nil
            hasSetter = false
        case .accessors(let accessors):
            guard let getter = accessors.first(where: { $0.accessorSpecifier.tokenKind == .keyword(.get) }) else {
                throw unsupported("Stored properties", use: "Property")
            }
            effects = getter.effectSpecifiers
            hasSetter = accessors.contains { $0.accessorSpecifier.tokenKind == .keyword(.set) }
        case nil:
            throw unsupported("Stored properties", use: "Property")
        }
        guard let identifier = binding?.pattern.as(IdentifierPatternSyntax.self)?.identifier,
              let type = binding?.typeAnnotation?.type else {
            throw diagnostic("\(macro) error: Unknown failure parsing syntax", at: declaration)
        }

        let isAsync = effects?.asyncSpecifier != nil
        isThrowing = effects?.throwsClause != nil
        switch kind {
        case .computed where isAsync:
            throw unsupported("Asynchronous getters", use: EntityPropertyKind.deferred.rawValue)
        case .computed where isThrowing:
            throw diagnostic("`get throws` is not supported for @\(macro)", at: declaration)
        case .deferred where !isAsync:
            throw unsupported("Synchronous getters", use: EntityPropertyKind.computed.rawValue)
        default:
            break
        }

        name = identifier.text
        self.type = type.trimmed
    }
}

/// The name of the innermost type around the property, without any outer types.
private func enclosingTypeName(in context: some MacroExpansionContext) -> String? {
    guard let parent = context.lexicalContext.first else { return nil }
    if let ext = parent.as(ExtensionDeclSyntax.self) {
        return ext.extendedType.trimmed.description
    }
    guard parent.isProtocol((any DeclGroupSyntax).self) else { return nil }
    return parent.asProtocol((any NamedDeclSyntax).self)?.name.text
}

private extension AttributeSyntax {
    /// The macro's name, without the module in a qualified `@AppIntents.DeferredProperty`.
    var baseName: TokenSyntax? {
        attributeName.as(MemberTypeSyntax.self)?.name ?? attributeName.as(IdentifierTypeSyntax.self)?.name
    }

    /// The macro's own arguments, which are passed on to `EntityProperty.init` with their
    /// original line breaks.
    var forwardedArguments: String? {
        guard case .argumentList(var arguments) = arguments,
              let last = arguments.indices.last else { return nil }
        // Another argument follows, so drop anything that could clash with it.
        arguments[last] = arguments[last].with(\.trailingComma, nil).with(\.trailingTrivia, [])
        return arguments.description
    }
}

private func diagnostic(
    _ message: String,
    at declaration: some DeclSyntaxProtocol,
    fixIt: FixIt? = nil
) -> DiagnosticsError {
    DiagnosticsError(diagnostics: [Diagnostic(
        node: declaration,
        message: EntityPropertyDiagnostic(message),
        fixIts: fixIt.map { [$0] } ?? []
    )])
}

private struct EntityPropertyDiagnostic: DiagnosticMessage, FixItMessage {
    let message: String

    init(_ message: String) {
        self.message = message
    }

    var diagnosticID: MessageID { MessageID(domain: "AppIntentsMacros", id: message) }
    var fixItID: MessageID { diagnosticID }
    var severity: DiagnosticSeverity { .error }
}
