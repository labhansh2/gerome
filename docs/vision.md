# Gerome Vision

Gerome is a macOS-first, personal Chromium-based browser with a custom-owned browser chrome: vertical tabs, workspace-first navigation, beautiful minimal UI, and deeply remappable keyboard shortcuts.

The goal is not to fork Google Chrome as a product. The goal is to use Chromium's web platform foundation — Blink, V8, net stack, sandbox, profiles, sessions, extensions, permissions, downloads, history, bookmarks, and DevTools — while replacing the visible product layer with one that feels closer to Zen: calm, vertical, keyboard-first, and personal.

## Current scope

Gerome starts as a personal browser, not a mass-market browser. That means the first versions can make opinionated tradeoffs:

- macOS only.
- Built and run locally at first.
- No public updater initially.
- No cross-platform UI guarantees initially.
- Chrome extension support is highly desirable, but we will preserve Chromium's extension stack rather than attempting to recreate it.

## Product principles

1. **Use Chromium, do not fight the web platform**
   - Keep Blink, V8, Chromium networking, sandboxing, DevTools, and extension machinery.
   - Avoid rewriting browser infrastructure unless absolutely necessary.

2. **Own the browser chrome not the engine**
   - Gerome should own tabs, sidebar, workspaces, command palette, shortcuts, theme, and settings UX.
   - Chrome's default horizontal tab strip and toolbar are not the product target.

3. **Vertical tabs are primary**
   - Vertical tabs should not feel like an add-on.
   - The window layout should be designed around the sidebar from day one.
   - Strong bias on vertical tab or no tabs for full utilization the screen real estate

4. **Keyboard-first, remappable by design**
   - Every meaningful browser action should be represented as a command.
   - Commands should be searchable and remappable.
   - Default shortcuts should feel native on macOS.

5. **Thin patch layer**
   - Every change to upstream Chromium creates future rebase cost.
   - Prefer isolated Gerome-owned modules and minimal upstream touchpoints.

6. **Beauty is a core feature**
   - The UI should feel intentional, quiet, and polished.
   - Gerome should not look like Chrome with a side panel bolted on.

## Strong opinions

1. **Minimal animation overhead** 
   - No funky animation required if not totally necessary to circumvent janky looking behavior or truly enhance user behavior

## Non-goals for the first stage

- No custom browser engine.
- No public distribution pipeline.
- No Windows/Linux support.
- No mobile version.
- No sync service.
- No attempt to remove all Google-related Chromium code in the first milestone.
- No extension compatibility rewrite. We preserve Chromium's extension system instead.

## Long-term aspiration

A fast Chromium-compatible browser with a Zen-like visual philosophy, a better shortcut ecosystem than Chrome, and a browser chrome layer that is pleasant enough to use as a daily driver.
