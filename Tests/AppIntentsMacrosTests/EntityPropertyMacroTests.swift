import OpenAppleMacrosBase
import SwiftSyntaxMacrosTestSupport
import XCTest

@testable import AppIntentsMacros

final class EntityPropertyMacroTests: XCTestCase {
    private let macros: [String: Macro.Type] = [
        "ComputedProperty": EntityPropertyMacro.self,
        "DeferredProperty": EntityPropertyMacro.self,
    ]

    func testComputedReadOnly() {
        assertMacroExpansion(
            """
            struct DemoEntity {
                @ComputedProperty(title: "Label") public var label: String { id }
            }
            """,
            expandedSource: #"""
            struct DemoEntity {
                public var label: String { id }

                var _label = EntityProperty<String>(identifier: "label", title: "Label", getter: \DemoEntity.label)

                var $label: EntityProperty<String> {
                    _label
                }
            }
            """#,
            macros: macros
        )
    }

    func testComputedWithoutArguments() {
        assertMacroExpansion(
            """
            struct DemoEntity {
                @ComputedProperty var label: String? { get { nil } }
            }
            """,
            expandedSource: #"""
            struct DemoEntity {
                var label: String? { get { nil } }

                var _label = EntityProperty<String?>(identifier: "label", getter: \DemoEntity.label)

                var $label: EntityProperty<String?> {
                    _label
                }
            }
            """#,
            macros: macros
        )
    }

    func testComputedReadWriteInNestedType() {
        assertMacroExpansion(
            """
            enum Outer {
                struct InnerEntity {
                    @ComputedProperty(title: "ReadWrite") var rw: String { get { raw } set { raw = newValue } }
                }
            }
            """,
            expandedSource: #"""
            enum Outer {
                struct InnerEntity {
                    var rw: String { get { raw } set { raw = newValue } }

                    var _rw = EntityProperty<String>(identifier: "rw", title: "ReadWrite", getSetter: \InnerEntity.rw)

                    var $rw: EntityProperty<String> {
                        _rw
                    }
                }
            }
            """#,
            macros: macros
        )
    }

    func testForwardsArgumentsInOrder() {
        assertMacroExpansion(
            """
            struct DemoEntity {
                @ComputedProperty(title: "Label", description: "Text", visibility: .internal, indexingKey: \\.title)
                var label: String { id }
            }
            """,
            expandedSource: #"""
            struct DemoEntity {
                var label: String { id }

                var _label = EntityProperty<String>(identifier: "label", title: "Label", description: "Text", visibility: .internal, indexingKey: \.title, getter: \DemoEntity.label)

                var $label: EntityProperty<String> {
                    _label
                }
            }
            """#,
            macros: macros
        )
    }

    func testForwardsLineBreaks() {
        assertMacroExpansion(
            """
            struct DemoEntity {
                @ComputedProperty(
                    title: "Label",
                    indexingKey: \\.title, // comment
                ) var label: String { id }
            }
            """,
            expandedSource: #"""
            struct DemoEntity {
                var label: String { id }

                var _label = EntityProperty<String>(identifier: "label",
                        title: "Label",
                        indexingKey: \.title, getter: \DemoEntity.label)

                var $label: EntityProperty<String> {
                    _label
                }
            }
            """#,
            macros: macros
        )
    }

    func testDeferred() {
        assertMacroExpansion(
            """
            struct DemoEntity {
                @DeferredProperty(title: "Def") var d: String { get async throws { try await load() } }
                @DeferredProperty var dBare: String { get async { await load() } }
            }
            """,
            expandedSource: """
            struct DemoEntity {
                var d: String { get async throws { try await load() } }

                var _d = EntityProperty<String>(identifier: "d", title: "Def", asyncGetter: { (entity: Self) in
                        try await entity.d
                    })

                var $d: EntityProperty<String> {
                    _d
                }
                var dBare: String { get async { await load() } }

                var _dBare = EntityProperty<String>(identifier: "dBare", asyncGetter: { (entity: Self) in
                        await entity.dBare
                    })

                var $dBare: EntityProperty<String> {
                    _dBare
                }
            }
            """,
            macros: macros
        )
    }

    func testReplacementMacros() {
        assertInvalid(
            "@ComputedProperty(title: \"Label\")",
            "var label: String { get async { id } }",
            "Asynchronous getters are not supported for @ComputedProperty, use @DeferredProperty",
            fixIt: "Replace @ComputedProperty with @DeferredProperty",
            fixed: "@DeferredProperty(title: \"Label\") var label: String { get async { id } }"
        )
        assertInvalid(
            "@DeferredProperty",
            "var label: String { id }",
            "Synchronous getters are not supported for @DeferredProperty, use @ComputedProperty",
            fixIt: "Replace @DeferredProperty with @ComputedProperty",
            fixed: "@ComputedProperty var label: String { id }"
        )
        for macro in ["ComputedProperty", "DeferredProperty"] {
            for property in ["var label: String", "var label: String = \"\" { didSet {} }"] {
                assertInvalid(
                    "@\(macro)",
                    property,
                    "Stored properties are not supported for @\(macro), use @Property",
                    fixIt: "Replace @\(macro) with @Property",
                    fixed: "@Property \(property)"
                )
            }
        }
    }

    func testInvalidDeclarations() {
        assertInvalid(
            "@ComputedProperty",
            "let label: String = \"\"",
            "ComputedProperty can only be applied to `var` properties"
        )
        assertInvalid(
            "@ComputedProperty",
            "var label { id }",
            "ComputedProperty error: Unknown failure parsing syntax"
        )
        assertInvalid(
            "@ComputedProperty",
            "var label: String { get throws { id } }",
            "`get throws` is not supported for @ComputedProperty"
        )
    }

    func testOutsideOfType() {
        assertMacroExpansion(
            "@ComputedProperty var label: String { \"\" }",
            expandedSource: "var label: String { \"\" }",
            diagnostics: [
                DiagnosticSpec(
                    message: "Internal error in @Unknown: No lexical context found",
                    line: 1,
                    column: 1
                )
            ],
            macros: macros
        )
    }

    /// Checks that the peer and accessor roles both report the same error for a member.
    private func assertInvalid(
        _ attribute: String,
        _ declaration: String,
        _ message: String,
        fixIt: String? = nil,
        fixed: String? = nil,
        line: UInt = #line
    ) {
        let diagnostic = DiagnosticSpec(
            message: message,
            line: 2,
            column: 5,
            fixIts: fixIt.map { [FixItSpec(message: $0)] } ?? []
        )
        assertMacroExpansion(
            "struct DemoEntity {\n    \(attribute) \(declaration)\n}",
            expandedSource: "struct DemoEntity {\n    \(declaration)\n}",
            diagnostics: [diagnostic, diagnostic],
            macros: macros,
            fixedSource: fixed.map { "struct DemoEntity {\n    \($0)\n}" },
            line: line
        )
    }
}
