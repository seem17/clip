.PHONY: all app run install dmg archive open clean icon

all: app

app:
	@./scripts/build_app.sh

run:
	@./scripts/build_app.sh --run

install:
	@./scripts/build_app.sh --install

# Signed Mac App Store .pkg in build/export (no upload).
archive:
	@./scripts/archive_appstore.sh

dmg:
	@./scripts/create_dmg.sh

open:
	@open Clip.xcodeproj

ICONSET := Sources/Clip/Resources/Assets.xcassets/AppIcon.appiconset
icon:
	@swift scripts/generate_icon.swift
	@cp AppIcon.iconset/*.png $(ICONSET)/
	@rm -rf AppIcon.iconset

clean:
	@rm -rf build
