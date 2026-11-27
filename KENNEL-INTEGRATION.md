# Kennel integration — GA36-OS

## Upstream source and version
- Project: https://github.com/rincewindcz/kennel
- Pinned tag: v1.2.0
- Pinned commit: 4c4bff03d434c2a7bf99ffed077b07c2b0ddd6f6
- Source location: third_party/kennel (Git submodule)
- Upstream release payload: tools/kennel-glos-v1.2.0.zip
- SHA-256: 682bdc383984f334d5841071cca98cf303e6950206e47a913fdb6dc6e3775be7
- Kennel license: MIT. Fonts and icon assets retain their own licenses.

## Integration
The v1.2.0 ARMHF release payload is staged into home/overlay:
- ports/kennel/: launcher, readers, terminal, calculator, editor, music player, assets and platform profile.
- .local/share/applications/: Puppy entries for Kennel and the companion apps.
- books/ and music/: user content folders.
- .local/launcher.sh: launches Kennel first and falls back to /usr/bin/puppy on failure.
- .local/launcher-puppy.sh: saved copy of the original launcher.

The goodluckos.ini platform profile is retained. Kennel reads the existing .puppy entries and ROM directories, so it does not replace the emulator configuration.

## Compatibility status
The upstream Kennel is explicitly developed for GA36-MB / goodluckOS and its primary tested target is an Allwinner A23 board with 640x480 display. The ARMHF package is staged, not rebuilt in this environment. Treat A33 and alternate panel variants as requiring hardware validation before a release claim.

## Build and safety
- Do not write to an SD card as part of this integration.
- Do not construct a bootable image without the correct board's original boot region.
- Confirm the OS rootfs includes the SDL3, SDL3_ttf, ALSA and zlib runtime libraries required by the packaged binaries.
- Validate the launcher fallback and each Kennel companion app on hardware before calling the image stable.

## Reproducible CI build
The GitHub Actions workflow rebuilds the six ARMHF Kennel executables from the pinned submodule and checks their dynamic symbols against the extracted Buildroot rootfs. The prebuilt release archive is retained for provenance and offline recovery; CI output uses the source build, not blindly copied binaries.
