# Research: Google API keys in Chromium/Gerome

## Current Gerome build

The API-key infobar is expected for this source build. Chromium adds it when `google_apis::HasAPIKeyConfigured()` is false (`chrome/browser/ui/startup/infobar_utils.cc`). The persistent Mac build's `out/Gerome/args.gn` has no `google_api_key`, `google_default_client_id`, or `google_default_client_secret`; CI does not inject these values. Chromium's GN defaults for all three are empty (`google_apis/BUILD.gn`).

This is not evidence that a credential was exposed. It means this Chromium-derived build has not been configured with Google API credentials. Normal web browsing and Chromium's core engine do not depend on them, but some Google-backed services may be unavailable or degraded.

## Likely user-visible effects

The exact effect is service-specific. Chromium returns a dummy key when no key is configured, and callers vary in whether they disable a feature or make a request that will fail. The warning alone does not mean every Google-related feature is disabled.

### Confirmed by Chromium documentation or source

- **Google account sign-in and Chrome Sync:** Chromium's API-key guide says sign-in is restricted without an OAuth client ID and secret. Supplying a developer's own OAuth credentials does not make ordinary Google accounts eligible automatically; the guide says Chromium sign-in token access is restricted to approved test accounts. Do not promise Sync will work merely because an API key is added.
- **Translate:** `components/translate/core/browser/translate_manager.cc` checks `HasAPIKeyConfigured()` and suppresses key-dependent translation behavior when it is false. Translation requests also use the Google API key.
- **Safe Browsing online services:** source attaches the Google API key to Safe Browsing protocol, hash-prefix/realtime, password-protection, and download-protection requests. Those remote checks/updates can fail or be reduced without a valid key. This does not by itself establish that every local Safe Browsing database or cached check is disabled; the impact depends on the protection mode and available local data.
- **Optimization Guide / model delivery:** Optimization Guide prediction/model delivery and model-quality upload code uses the API key. Google-backed downloads or uploads in these paths may fail; this should not be generalized to every on-device feature.
- **`chrome.identity.getAuthToken` for extensions:** Chromium's API-key guide separately warns that the default implementation relies on restricted Google APIs and fails in Chromium derivatives. This is an extension-platform limitation, not just a missing generic API key.

### Google API integrations to assess only if Gerome needs them

Chromium's API-key guide lists APIs such as Geolocation, Chrome Sync, Safe Browsing, Google Drive, Time Zone, Cloud Translation, Nearby Messages, and others. Some are primarily relevant to ChromeOS or optional components, and the list may change. Google-backed network geolocation, for example, may be unavailable where that provider is used; it should not be taken to mean macOS CoreLocation or all location access is disabled.

There are also service-specific keys (for example, speech/on-device language components, Read Aloud, Nearby Sharing, and other integrations) and OAuth-based services. Their availability needs to be checked against the exact Gerome feature and current Chromium code before treating them as required.

## What remains available

- Ordinary websites and web standards (Blink/V8), local browser UI, and general navigation.
- Chromium facilities that do not need a Google API request.
- Extensions generally remain supported. Individual extensions that rely on restricted Google OAuth or `chrome.identity.getAuthToken` may not work as they do in Google Chrome.

The missing-key notice should therefore be treated as a capability/configuration warning, not as a general browser failure.

## If we decide to configure keys later

The official Chromium guide is <https://www.chromium.org/developers/how-tos/api-keys/>. It describes supplying `google_api_key`, `google_default_client_id`, and `google_default_client_secret` through GN args, or corresponding environment variables at runtime. It also notes that API access has terms, service-specific enablement and quotas; some APIs require Chromium developer-group access, and keys acquired for one legal entity must not be shared outside that entity.

For Gerome:

- Do not use or copy Google's/Chrome's private official keys, or keys found in other Chromium forks.
- Do not commit personal credentials to `args.gn`, patches, workflow YAML, or logs. `args.gn` is normally local and ignored, but confirm that before putting values there.
- Remember a key compiled into a client binary is recoverable by its users; an OAuth client secret in a distributed desktop app is not truly secret.
- If this remains a personal build, decide which Google-backed capabilities are actually needed before acquiring/configuring keys. If broader distribution is planned, first resolve API terms, quotas, OAuth restrictions, privacy, and key ownership.
- Do not add a dummy key merely to hide the infobar: it can suppress the notice without making the Google services work.

## Sources checked

- Chromium API key guide: <https://www.chromium.org/developers/how-tos/api-keys/>.
- Pinned Chromium revision `61040b7900126f1ade968be7041b86b1f58ed763`:
  - `chrome/browser/ui/startup/infobar_utils.cc` (infobar condition).
  - `google_apis/BUILD.gn` and `google_apis/google_api_keys.h` (empty defaults and key semantics).
  - `components/translate/core/browser/translate_manager.cc` and `translate_url_util.cc`.
  - `components/safe_browsing/core/browser/` and `chrome/browser/safe_browsing/` request code.
  - `components/optimization_guide/core/` key-dependent delivery/upload code.

This is a practical inventory, not an exhaustive per-feature guarantee. Recheck the relevant Chromium call sites and test the actual feature if/when Gerome decides it needs one.
