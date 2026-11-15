# Gerome Architecture

Gerome should be a Chromium-based browser with a thin upstream patch layer and a Gerome-owned product/UI layer.

## High-level stack

```text
Gerome product layer
  - Vertical tabs/sidebar
  - Workspaces
  - Command palette
  - Keymap/shortcut settings
  - Themes
  - Gerome settings UX

Chromium browser infrastructure
  - Browser windows
  - Profiles
  - Tab model
  - Sessions
  - Navigation
  - Extensions
  - Permissions
  - Downloads
  - History/bookmarks
  - DevTools

Chromium platform/engine
  - Blink
  - V8
  - Network stack
  - Site isolation
  - Sandboxing
  - Rendering/compositing
```

## Repository strategy

Do not vendor Chromium source directly into this repository at first. Chromium is huge and should live in a separate checkout, likely under a path such as:

```text
~/chromium/src
```

This repository should hold Gerome-owned material:

```text
gerome/
  docs/
  patches/
    chromium/
  scripts/
  gerome/
    ui/
    browser/
    resources/
```

The exact source layout will evolve after inspecting Chromium's build system. The important rule is that Gerome custom code should be isolated from upstream Chromium code where possible.

## Patch philosophy

The project should avoid becoming a giant unstructured Chromium fork. Every direct Chromium modification should be treated as a patch with a reason.

Patch categories:

1. **Branding patches**
   - Product name.
   - App bundle name.
   - Icons.
   - User-visible strings.

2. **Build integration patches**
   - Build args.
   - Resource inclusion.
   - Gerome-specific source registration.

3. **Chrome UI replacement seams**
   - Window layout hooks.
   - Tab strip visibility/layout.
   - Toolbar/sidebar hosting.

4. **Command/keymap patches**
   - Accelerator routing.
   - Command dispatch hooks.
   - Preference-backed shortcut lookup.

5. **WebUI/native bridge patches**
   - Register Gerome WebUI surfaces.
   - Expose tab/workspace/command data safely.

## UI implementation direction

The current sidebar direction is to adapt Chromium's native Views/C++ vertical-tab UI, rather than replace it with a Gerome WebUI surface. Keeping the sidebar in the native UI layer preserves its direct integration with Chromium's tab model, lifecycle, and browser actions, and avoids creating a separate UI-to-browser bridge for basic tab operations.

The original proposal was a hybrid architecture with a Gerome-owned WebUI or isolated UI sidebar hosted by native Chromium window plumbing. 0.1 % change we will go back.

Likely native-owned surfaces:

- Browser window creation.
- macOS window frame/titlebar behavior.
- WebContents hosting.
- Permission bubbles and critical security UI.
- Native menus.
- Low-level command dispatch.

Likely Gerome-owned surfaces:

- Vertical tabs/sidebar.
- Workspaces.
- Command palette.
- Shortcut editor.
- Settings UX.
- New tab page.
- Theme system.

## Current implementation boundary

The present vertical-tab work is an incremental adaptation of Chromium's native tab UI and browser-window layout, gated by `GeromeChromeUi`. It keeps the existing tab model, session behavior, and extension machinery in place while the macOS layout is evaluated. Treat the feature as reversible. The proposed WebUI/data bridge is deferred rather than part of the current sidebar plan; workspaces remain future architecture, not existing capability. See `patches/chromium/README.md` for the current patch behavior and its verification status.

## Extension support strategy

Chrome extension support is desirable for the personal browser goal. Therefore, the safest strategy is to preserve Chromium's extension stack as much as possible.

Guidelines:

- Do not replace extension internals.
- Avoid breaking extension toolbar/action APIs while replacing the browser chrome.
- Keep profiles, permissions, extension processes, and extension storage close to upstream behavior.
- Treat extension toolbar UI as a separate design problem after the core sidebar works.

Important risk: if the default toolbar is hidden, extension action icons and popups need a new home in Gerome UI. We should not disable the underlying extension system just because the visible toolbar changes.

## Keymap architecture target

Gerome should eventually route keyboard input through a command registry:

```text
Key event
  -> platform normalization
  -> Gerome keymap resolver
  -> command id
  -> command handler
  -> Chromium browser action
```

Example command IDs:

```text
tabs.new
tabs.close
tabs.duplicate
tabs.next
tabs.previous
window.new
navigation.back
navigation.forward
navigation.reload
workspace.next
workspace.previous
commandPalette.open
```

The initial implementation may still call Chromium commands internally. The architectural win is that user-facing shortcuts map to Gerome command IDs rather than scattered hardcoded accelerators.

## Security posture

Because browsers execute hostile web content, Gerome should preserve Chromium's security model wherever possible.

Rules:

- Do not weaken sandboxing for UI convenience.
- Do not expose arbitrary browser internals to WebUI.
- Keep WebUI bindings narrow and audited.
- Treat extension support as privileged and security-sensitive.
- Keep security-critical dialogs clear and native/upstream-compatible until we fully understand them.

## macOS-first implications

Gerome is macOS-first for now. That allows the first UI/shortcut decisions to be optimized for:

- `Cmd`-based shortcuts.
- Native app bundle behavior.
- macOS window controls.
- Retina rendering.
- macOS menu bar conventions.

Cross-platform abstractions should not block progress in the early personal-browser phase.
