OBJCOPY ?= llvm-objcopy
ARCHS ?= x86_64 aarch64

MACRO_MODULES = $(sort $(notdir $(wildcard Sources/*Macros)))

all: preflight
	@$(MAKE) build-archs

smoke: preflight
	swift build --product OpenAppleMacrosServer

preflight: umbrella-check check-foundation

docker:
	@+$(MAKE) docker-build
	@+$(MAKE) docker-run

docker-build:
	docker build -t openapplemacros:latest .

docker-run:
	@mkdir -p output
	docker run --rm -v .:/src -v ./.build/docker:/src/.build openapplemacros:latest make ARCHS="$(ARCHS)"

docker-smoke:
	docker build . --build-arg SMOKE=1 -t openapplemacros:smoke
	docker run --rm -v .:/src -v ./.build/docker:/src/.build openapplemacros:smoke make smoke

build-archs: $(addprefix build-arch-,$(ARCHS))

build-arch-%: build-info build-server-%
	@rm -f output/OpenAppleMacrosServer-$*.tar.gz
	@mkdir -p output
	COPYFILE_DISABLE=1 tar czf output/OpenAppleMacrosServer-$*.tar.gz \
		-C $(abspath tmp/info) info.json \
		-C $(abspath tmp/server-$*) OpenAppleMacrosServer

build-info:
	@rm -rf tmp/info
	@mkdir -p tmp/info
	@{ \
		printf '{"plugins":['; \
		separator=''; \
		for module in $(MACRO_MODULES); do \
			printf '%s"%s"' "$$separator" "$$module"; \
			separator=','; \
		done; \
		printf ']}\n'; \
	} > tmp/info/info.json

build-server-%:
	@rm -rf tmp/server-$*
	@mkdir -p tmp/server-$*
	swift build --product OpenAppleMacrosServer --swift-sdk $*-swift-linux-musl -c release
	$(OBJCOPY) --strip-all .build/out/Products/Release-staticlinux-$*/OpenAppleMacrosServer tmp/server-$*/OpenAppleMacrosServer

UMBRELLA_FILE = Sources/OpenAppleMacrosKit/Generated/All.swift
UMBRELLA_TMP = tmp/oam-generated/Umbrella.swift

umbrella: umbrella-tmp
	@cp -a $(UMBRELLA_TMP) $(UMBRELLA_FILE)
	@echo "Found modules: $(MACRO_MODULES)"

umbrella-check: umbrella-tmp
	@if ! cmp -s $(UMBRELLA_TMP) $(UMBRELLA_FILE); then \
		echo "Umbrella file is out of date. Run 'make umbrella' to update it."; \
		exit 1; \
	fi

umbrella-tmp:
	@mkdir -p $(dir $(UMBRELLA_TMP))
	@echo '// Generated with `make umbrella`. Do not modify manually.' > $(UMBRELLA_TMP)
	@echo >> $(UMBRELLA_TMP)
	@echo 'import OpenAppleMacrosBase' >> $(UMBRELLA_TMP)
	@$(foreach mod,$(MACRO_MODULES),echo 'import $(mod)' >> $(UMBRELLA_TMP);)
	@echo >> $(UMBRELLA_TMP)
	@echo 'var allMacros: [[any Macro.Type]] { [' >> $(UMBRELLA_TMP)
	@$(foreach mod,$(MACRO_MODULES),echo '    $(mod).all,' >> $(UMBRELLA_TMP);)
	@echo '] }' >> $(UMBRELLA_TMP)
	@echo 'var allModules: [String] { [' >> $(UMBRELLA_TMP)
	@$(foreach mod,$(MACRO_MODULES),echo '    "$(mod)",' >> $(UMBRELLA_TMP);)
	@echo '] }' >> $(UMBRELLA_TMP)

clean:
	@rm -rf .build output tmp

# We need to vendor our own copy of swift-foundation so we can compile
# FoundationMacros with the FOUNDATION_FRAMEWORK setting

# When the Xcode version is bumped, update the other variables here too
LAST_CHECKED_XCODE_VERSION_FOR_FOUNDATION := 27.2.0
# The version of swift-foundation corresponding to the Xcode version
SWIFT_FOUNDATION_REF := swift-6.4.2-RELEASE
SWIFT_FOUNDATION_FILES = \
	Sources/FoundationMacros/PredicateMacro.swift \
	Sources/FoundationMacros/BundleMacro.swift \
	LICENSE.md \
	NOTICE.txt

FOUNDATION_VENDOR_DIR = Sources/FoundationMacros/Vendored
FOUNDATION_VENDOR_TMP = tmp/foundation-vendor

EXPECTED_XCODE_VERSION := $(shell cat .xcode-version 2>/dev/null)

check-foundation:
ifneq ($(EXPECTED_XCODE_VERSION),$(LAST_CHECKED_XCODE_VERSION_FOR_FOUNDATION))
	@echo "LAST_CHECKED_XCODE_VERSION_FOR_FOUNDATION ($(LAST_CHECKED_XCODE_VERSION_FOR_FOUNDATION)) does not match .xcode-version ($(EXPECTED_XCODE_VERSION))" >&2
	@echo "Please update LAST_CHECKED_XCODE_VERSION_FOR_FOUNDATION and also update the related variables." >&2
	@exit 1
endif
# read REF when the recipe runs (not when the Makefile is parsed), so that
# `make vendor-foundation smoke` checks the freshly vendored copy
	@actual="$$(cat $(FOUNDATION_VENDOR_DIR)/REF 2>/dev/null)"; \
	if [ "$$actual" != "$(SWIFT_FOUNDATION_REF)" ]; then \
		echo "Vendored Swift Foundation ($$actual) does not match expected ref ($(SWIFT_FOUNDATION_REF))" >&2; \
		echo "Run 'make vendor-foundation' to update it." >&2; \
		exit 1; \
	fi

vendor-foundation:
	@rm -rf $(FOUNDATION_VENDOR_TMP)
	@mkdir -p $(FOUNDATION_VENDOR_TMP)
	@for file in $(SWIFT_FOUNDATION_FILES); do \
		curl -fsSL "https://raw.githubusercontent.com/swiftlang/swift-foundation/$(SWIFT_FOUNDATION_REF)/$$file" \
			-o "$(FOUNDATION_VENDOR_TMP)/$$(basename $$file)" || exit 1; \
	done
	@echo "$(SWIFT_FOUNDATION_REF)" > $(FOUNDATION_VENDOR_TMP)/REF
	@rm -rf $(FOUNDATION_VENDOR_DIR)
	@mv $(FOUNDATION_VENDOR_TMP) $(FOUNDATION_VENDOR_DIR)
