import OpenAppleMacrosBase

// The macros in Vendored/ come from swift-foundation (see `make vendor-foundation`).
// The toolchain ships its own FoundationMacros plugin, but that one is built for the
// open source FoundationEssentials module, so its expansions don't compile against
// the Darwin SDKs. We build the same sources with FOUNDATION_FRAMEWORK instead, which
// is how they're configured for Foundation.framework.

package var all: [Macro.Type] {
    [
        PredicateMacro.self,
        ExpressionMacro.self,
        BundleMacro.self,
    ]
}
