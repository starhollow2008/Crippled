# Explorer UI modules and feature inventory

## Visual target

The supplied screenshot is the visual source of truth: current Windows 11 File Explorer in dark mode.

- Folder tabs at the top, with a compact combined Back/Forward/Up/Refresh and breadcrumb/address/search row beneath.
- A compact contextual command bar. Only implemented operations are exposed; no fake clipboard, Share, or Delete commands.
- A flat navigation pane for Home, known folders, and This PC. Home currently opens the user-profile folder rather than a pinned/recent landing surface. The current drive shortcut is available; Gallery, Recycle Bin, Network, Linux, dynamic drive enumeration, and an expandable native shell tree remain future work.
- A central file surface with single-line Details rows and aligned Name, Date modified, Type, and Size columns; List, Tiles, and Icons remain alternate layouts.
- An optional right Details pane showing selected-item metadata. Native image/video thumbnail preview is not yet available.
- A thin status bar with visible item and selection counts.
- Dark charcoal surfaces, 11-12pt Segoe UI-like typography, subtle separators, flat hover/selection states, and 24-28px file rows.

## Module boundaries

The desktop package is split by responsibility, even though the UI remains one process:

- `explorer_model.blood`: view modes, sort keys, tab labels, directory/search sorting, navigation history, and plain/Ctrl/Shift selection state.
- `main.blood`: app composition, shell client, Known Folder resolution, tab management, view rendering, keyboard shortcuts, and message dispatch.
- `commands.blood`: context-menu command definitions. The command bar dispatches its selection-aware messages directly from `main.blood`.
- `file_ops_ui.blood`: operation-dialog state, input validation, and create/rename/copy/move/properties dispatch.
- `file_ops.blood`: filesystem operations and path-safety checks.
- Future `navigation.blood`: expandable This PC drive enumeration and persisted per-tab state.
- Future `views.blood`: reusable virtualized renderers, resizable columns, and media preview surfaces.
- Future `platform_windows.blood`: native shell context menus, image/video thumbnail extraction, drag/drop, recycle bin, and the isolated Windows FFI adapter.

## Current feature status

| Feature | Status |
|---|---|
| Address bar and direct navigation | Implemented |
| Back/Forward history model | Implemented and tested |
| Quick Access | Desktop, Downloads, Documents, Pictures, Music, and Videos are resolved through Windows Known Folders at startup, including redirected locations; unavailable shortcuts are hidden with a persistent warning |
| This PC | C: shortcut; dynamic drive enumeration and expandable tree are pending |
| Multi-tab management | Implemented: create, switch, close, and retain each tab's current folder |
| Details/List/Tiles/Icons selectors | Implemented: distinct row density and metadata layouts |
| Hidden-file visibility | Implemented |
| File/folder opening | Implemented |
| Sorting | Implemented: Name, Type, Size, and Modified columns; repeated selection reverses direction |
| Multi-selection | Implemented: plain click replaces, Ctrl-click toggles, Shift-click selects a range; Ctrl+A, Ctrl+Space, and Shift+Arrow are supported |
| New folder, rename, copy, move | Implemented through a shared operation dialog and filesystem-operation layer |
| Properties | Implemented as a read-only operation dialog |
| Permanent delete | Intentionally unavailable until a complete confirmation flow is integrated; the lower-level API still requires explicit confirmation |
| Keyboard commands | Ctrl+T creates a tab, Ctrl+W closes the active tab, Ctrl+Tab cycles forward, Backspace navigates Back, Alt+Up navigates to the parent, Ctrl+L/Alt+D focuses address, Ctrl+E/F3 focuses search, F5 refreshes, Shift+F10 opens the context menu, Alt+Enter opens Properties, Enter opens the selected item or applies an editable operation dialog, Escape cancels, Ctrl+A selects all, Ctrl+Space toggles, Shift+Arrow extends, Ctrl+Shift+N creates a folder, and F2 renames. |
| Context menus | In-app context menu opens on right-click or Shift+F10; supports Open, Rename, New folder, Copy to, Move to, and Properties. Native Windows Shell extension menus are pending. |
| Details pane | Implemented as an optional selected-item metadata pane; native thumbnail preview is pending |
| Native folder picker | Blocked by Blood native-link safety gate on `ui.desktop` |
| Drag/drop, native media thumbnails, recycle bin | Windows Shell COM adapter pending; file icons are rendered by the desktop UI |

Tabs retain their current folder path and per-tab Back/Forward history. Switching tabs clears search and selection. Navigation, search, refresh, tab switching, and hiding selected hidden files close an open file-operation dialog so an operation cannot target a stale selection or folder. Sorting is performed in the desktop client over the current shell response; folders remain grouped before files in directory listings. Directory Type sorting derives the extension from each entry's name because the directory listing contract does not expose a separate extension field. Details headers and rows share fixed metadata widths; the Name column consumes the remaining width, and names are kept to one line.

The keyboard shortcuts are window-level bindings. Copy and move accept a destination folder path in the operation dialog; a native folder picker is not available because Blood's native-link safety gate rejected the optional `ui.desktop` package. Native Windows Shell context menus, dynamic drive enumeration, drag/drop, image/video thumbnail extraction, file clipboard formats, and Recycle Bin integration remain pending. Permanent deletion is not exposed in the UI until a confirmation dialog and Recycle Bin behavior are implemented.

The hidden-file toggle filters directory listings and prunes hidden paths from the current selection when hidden files are turned off. The metadata search schema does not yet persist the filesystem hidden attribute, so hidden-file filtering is not applied to search results.

## Standard Explorer command policy

All entry points must call one shared command layer. The same operation should behave identically whether invoked from the ribbon, a context menu, a keyboard shortcut, or an agent tool. Destructive operations must have explicit confirmation in the UI and an approval policy in the agent API. Permanent deletion must never be silently substituted for Recycle Bin behavior.
