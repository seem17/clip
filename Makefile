.PHONY: all app run install dmg clean icon

all: app

app:
	@./scripts/build_app.sh

run:
	@./scripts/build_app.sh --run

install:
	@./scripts/build_app.sh --install

# Set SIGN_IDENTITY and NOTARY_PROFILE for a notarized release (see README)
dmg:
	@./scripts/create_dmg.sh

# Re-render AppIcon.icns and docs/icon.png after editing AppIcon.icon in Icon Composer
icon:
	@swift scripts/export_icon.swift

clean:
	@rm -rf .build build
