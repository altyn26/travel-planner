# Changelog

All notable changes to this project. Format: [Keep a Changelog](https://keepachangelog.com).

## [1.1.0] — 2026-12-16

### Added
- Badge with the number of trips on the My Trips tab (`context.select`, rebuilds only when the count changes).
- iOS permission texts for the camera and the photo library.

### Changed
- Every `!` either removed (country cache) or explained in a comment next to it.

## [1.0.0] — 2026-12-08

### Added
- Login with dummyjson.com; token in secure storage; session restored on start; sign out.
- Explore: REST Countries v5 search, infinite scroll, country details, map link.
- Offline: countries cached in a file, stale banner; honest offline error elsewhere.
- My trips: create, edit, delete on MockAPI; trips joined with country data.
- Dashboard, profile with photo (camera permission flow), dark mode, About screen.
- One message per API error; 401 sends the user back to login.
- App icon and splash screen.
- 56 offline tests.
