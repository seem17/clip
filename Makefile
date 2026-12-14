.PHONY: all app run install dmg archive upload open clean icon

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

# Same, then send it to App Store Connect (needs ASC_KEY_ID and ASC_ISSUER_ID)
upload:
	@./scripts/archive_appstore.sh --upload

# Set SIGN_IDENTITY and NOTARY_PROFILE for a notarized release (see README)
dmg:
	@./scripts/create_dmg.sh

open:
	@open Clip.xcodeproj

# Re-render docs/icon.png after editing AppIcon.icon in Icon Composer
icon:
	@swift scripts/export_icon.swift

clean:
	@rm -rf build
