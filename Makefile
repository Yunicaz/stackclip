APP_NAME  = ClipboardBoard
BUILD_DIR = .build
BUNDLE    = $(BUILD_DIR)/$(APP_NAME).app
SOURCES   = $(wildcard Sources/*.swift)
SDK       = $(shell xcrun --show-sdk-path --sdk macosx)
ARCH      = $(shell uname -m)

.PHONY: build run clean install

build:
	@echo "Building $(APP_NAME) ($(ARCH))..."
	@mkdir -p $(BUNDLE)/Contents/MacOS $(BUNDLE)/Contents/Resources
	xcrun swiftc $(SOURCES) \
		-sdk $(SDK) \
		-target $(ARCH)-apple-macos13.0 \
		-vfsoverlay vfs-overlay.yaml \
		-o $(BUNDLE)/Contents/MacOS/$(APP_NAME)
	@cp Resources/Info.plist $(BUNDLE)/Contents/
	@codesign --force --deep --sign - $(BUNDLE)
	@echo "Done: $(BUNDLE)"

run: build
	@pkill -x $(APP_NAME) 2>/dev/null || true
	@open $(BUNDLE)

clean:
	@rm -rf $(BUILD_DIR)

install: build
	@cp -r $(BUNDLE) ~/Applications/
	@echo "Installed to ~/Applications/$(APP_NAME).app"
