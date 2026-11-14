---
name: gerome-fresh-start
description: Launch Gerome with a fresh isolated profile to test the new-install or first-run experience. Use when asked to try a fresh Gerome build, clean-slate install experience, fresh profile, onboarding, or to spin up Gerome as a new user.
---

# Gerome fresh start

Run `bash .agents/skills/gerome-fresh-start/scripts/launch.sh` from the repository root. Do the launch, not merely explain how. The script selects the most recently modified runtime directory under `~/GeromeBuild`, creates a new empty user-data directory, and launches the app with `--force-first-run` and `--enable-features=PreFirstRunDesktopRefresh`. It does not rebuild or download anything. If the user names an app build, set `GEROME_APP_PATH` to that `.app` path before running it.

Report the app and fresh profile path printed by the script. The extra feature flag was tested with the branding-work build and opened a window titled `Sign in to Gerome`; without it, that build opened a normal New Tab. This is a testing override, not a change to the build's default behavior. Feature dependencies and policies can still affect the result; do not claim Google sign-in works without testing it. If the expected screen is missing, ask the user which screen they saw before and investigate the build's first-run flow; don't claim it is verified. This isolates cookies, history, profiles and other browser data; it is not a full OS reinstall and does not reset Keychain identity. Never delete any existing profile or cache; don't close other browser windows. If no local app is found or the launch fails, explain the error and ask for a build path rather than silently downloading or building.
