# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Website: anonymous, cookie-free visit counting with Umami, with a note in the footer. The app itself still collects nothing.
- Website: a "Common questions" section in plain search-friendly language, with matching structured data.
- A security policy (`SECURITY.md`) explaining how to report a security problem privately through GitHub.
- Website discoverability: a sitemap, a canonical link, structured data describing the app, a wide image for link previews, and an `llms.txt` summary for AI tools.

### Changed

- README menu screenshot now shows the fill-up icon and the charging state.

## [0.7.0] - 2026-11-29

### Added

- `install.sh`, which builds the app, copies it into the Applications folder and opens it.
- README: the install guide now ends with the app in Applications, and explains how to reopen, update and remove it.
- The menu bar icon now shows the battery level: the speaker is an empty outline when the battery is flat and fills up solid as it charges.
- Troubleshooting screenshot showing where to switch on notifications in System Settings.

## [0.6.0] - 2026-11-29

### Added

- Clicking the low battery notification opens Low Note's menu and takes a fresh reading.

### Changed

- README screenshots now show the Low Note name, and the install guide explains where to find Allow on the notification prompt.

## [0.5.0] - 2026-11-29

### Changed

- The app is now called **Low Note** (formerly JBL Battery), so the name no longer uses JBL's trademark. The repo moved to `gui-uxdoccom/low-note`.
- The bundle ID is now `io.github.gui-uxdoccom.low-note`. If you built an earlier version, delete the old "JBL Battery" app; macOS will ask for the Bluetooth and notification permissions once more.

### Added

- Project website at https://gui-uxdoccom.github.io/low-note/, which tells the story of a day on battery as you scroll.

## [0.4.0] - 2026-11-29

### Added

- Screenshots in the README: the menu, the low battery alert, and both permission prompts.
- Step-by-step install guide with a troubleshooting table.

### Changed

- The app's bundle ID is now `io.github.gui-uxdoccom.jbl-battery`. If you built an earlier version, macOS will ask for the Bluetooth and notification permissions once more.

### Fixed

- The test alert (`--test-notification`) now names the detected speaker instead of a generic "JBL speaker".

## [0.3.1] - 2026-11-29

### Added

- MIT license.

## [0.3.0] - 2026-11-29

### Added

- App icon: a generic speaker with a battery badge. It appears in Finder, Notification Center and System Settings.
- "Why this exists" section in the README.

## [0.2.1] - 2026-11-29

### Fixed

- Notifications were refused by macOS after the app was rebuilt, even when allowed in System Settings. The build now gives the app a stable identity, so Bluetooth and notification permissions survive rebuilds.

## [0.2.0] - 2026-11-29

### Added

- Low battery notification when the speaker falls to 10% while not charging. It is shown once per discharge and resets after the speaker has been charging or has risen above 10%.
- Menu item that appears when macOS is blocking the app's notifications and opens Notification Settings.

## [0.1.0] - 2026-11-29

### Added

- Menu bar app that shows a JBL speaker's battery percentage, with a ⚡ while charging.
- Support for the JBL Go 4, confirmed on firmware V1.25.
- Readings every three minutes, plus **Refresh Now**.
- **Forget This Speaker**, to switch to a different speaker.
- Spoken description of the battery state for VoiceOver.
- Unit tests for the protocol parsing, and build and test scripts.
