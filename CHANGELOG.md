# Changelog

All notable changes to NumLockManager are documented here.
Format loosely follows [Keep a Changelog](https://keepachangelog.com/);
this project uses simple `major.minor.patch` versioning.

## [Unreleased]

Planned for v0.2:
- Per-application profiles with automatic switching on the active window
  (e.g. Num = Always On in Excel, Always Off in a given game, Normal elsewhere).
- Persist selected modes between runs via `NumLockManager.ini`.

## [0.1.2] - 2026-07-14

### Changed
- UI and code comments switched to English (project i18n).

## [0.1.1] - 2026-07-14

### Fixed
- Script exited immediately after the auto-execute section on some setups, so
  the tray icon never appeared. Added `Persistent()` to keep it resident.

### Added
- Startup `TrayTip` confirming the script launched.

## [0.1.0] - 2026-07-14

### Added
- Initial release.
- Five modes per key — **Always On**, **Always Off**, **On**, **Off**, **Normal**.
- Radio-style tray submenus for Num Lock, Caps Lock and Scroll Lock.
- Defaults: Num = Always On, Caps = Always Off, Scroll = Normal.
- Autostart toggle (creates/removes a shortcut in the user's Startup folder,
  no admin rights required).
- About / Exit tray items.
