## GA36-OS development
- Added Kennel v1.2.0 as the primary launcher with Puppy fallback.
- Added CI for four GA36-MB kernel and base-image variants.
- CI rebuilds Kennel against the actual target rootfs and checks dynamic symbols.
- Base images do not include vendor boot data and are not directly flashable.

## [UNRELEASED]
### Added
- USB networking: SSH, SCP and SFTP over the USB cable, switched on with `usb-mode.sh network`
### Fixed
- Shutdown and reboot no longer hang with the USB cable plugged in

## [0.1.0]  - 2026-10-10
### Added
- USB MTP
- TF-2 SUPPORT
- A23 Support
- Panel 2 Support
- Appd/Appctl for much better application management
- Evsieve for interacting with TUI/keyboard applications with the gamepad
- Several terminal applications accessible via Puppy
- Repeat-keys in Puppy
- Credits application
- 

### Changed
- Coupled Puppy's application launch behaviour to appctl instead of the OS itself.
- Fixed some button behaviour in Retroarch
- 

## [0.0.1] - 2026-09-26
- Initial release
