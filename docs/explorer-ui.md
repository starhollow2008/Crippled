# Explorer UI modules and feature inventory

## Visual target

The supplied screenshot is the visual source of truth: current Windows 11 File Explorer in dark mode.

- Folder tabs at the top, with a compact combined Back/Forward/Up/Refresh and breadcrumb/address/search row beneath.
- A compact contextual command bar. Only implemented operations are exposed; no fake commands.
- A flat navigation pane for Home, known folders, and This PC. Home currently opens the user-profile folder rather than a pinned/recent landing surface. The current drive shortcut is available; Gallery, Recycle Bin, Network, Linux, dynamic drive enumeration, and an expandable native shell tree remain future work.
- A central file surface with single-line Details rows and aligned Name, Date modified, Type, and Size columns; List, Tiles, and Icons remain alternate layouts.
- An optional right pane showing a picture or text preview and metadata.
- A thin status bar with visible item and selection counts.
- Dark charcoal surfaces, 11-12pt Segoe UI-like typography, subtle separators, flat hover/selection states, and 24-28px file rows.

## Module boundaries

The desktop package is split by responsibility, even though the UI remains one process:

- `explorer_model.blood`: view modes, sorting, navigation history, selection.
- `view_model.blood`: file categories, text preview, grid movement.
- `main.blood`: app state, message handling, views, keyboard shortcuts.
- `shell_client.blood`: shell API client and Known Folder resolution.
- `commands.blood`: context-menu entries.
- `file_clipboard.blood`, `file_ops.blood`, `file_ops_ui.blood`: paste, undo, file operations and dialogs.
- `shell_actions.blood`: open, Recycle Bin, ZIP, terminal.
- `icons.blood`, `media.blood`: vector icons, picture and text loading.

Current behavior and known gaps are recorded in `behavior.md`.

## Standard Explorer command policy

All entry points must call one shared command layer. The same operation should behave identically whether invoked from the ribbon, a context menu, a keyboard shortcut, or an agent tool. Destructive operations must have explicit confirmation in the UI and an approval policy in the agent API. Permanent deletion must never be silently substituted for Recycle Bin behavior.
