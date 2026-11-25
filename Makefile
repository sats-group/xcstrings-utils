PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin
EXECUTABLE := xcstring-utils
BUILD_FLAGS := -c release --disable-sandbox

.PHONY: all build install uninstall test clean

all: build

build:
	swift build $(BUILD_FLAGS)

install: build
	install -d "$(DESTDIR)$(BINDIR)"
	install -m 755 "$$(swift build $(BUILD_FLAGS) --show-bin-path)/$(EXECUTABLE)" "$(DESTDIR)$(BINDIR)/$(EXECUTABLE)"

uninstall:
	rm -f "$(DESTDIR)$(BINDIR)/$(EXECUTABLE)"

test:
	swift test

clean:
	swift package clean
