XCODE_DOCC := /Applications/Xcode.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/docc
DOCC_EXEC ?= $(shell [ -x "$(XCODE_DOCC)" ] && echo "$(XCODE_DOCC)" || command -v docc)

.PHONY: docs test preview-docs

## Build the DocC documentation archive.
docs:
	DOCC_EXEC="$(DOCC_EXEC)" swift package generate-documentation --target HolidayTours

## Preview DocC docs on a custom port (e.g. `make preview-docs PORT=9000`).
preview-docs:
	scripts/preview-docs.sh $(if $(PORT),--port $(PORT),)

## Run the test suite.
test:
	swift test
