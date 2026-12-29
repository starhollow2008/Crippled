# Explorer UI modules and feature inventory

## Visual target

The default desktop experience follows the familiar Windows 10 Explorer layout:

- Traditional ribbon tabs (`File`, `Home`, `View`) rather than the Windows 11 command bar.
- Back, Forward, Up, and Home navigation controls.
- Editable address/location field and a separate search field.
- Left navigation pane for Quick access, This PC, libraries, and drives.
- Main file surface with Details as the default view and optional List, Tiles, and icon layouts.
- Bottom status bar with item/selection counts and view controls.
- Light neutral Windows-style surfaces, compact rectangular controls, and restrained separators.

## Module boundaries

The desktop package is split by responsibility, even though the UI remains one process:

- `explorer_model.blood`: view modes, sort keys, tab labels, directory/search sorting, and pure navigation-history transitions.
- `main.blood`: app composition, shell client, tab management, view rendering, keyboard shortcuts, and message dispatch.
- Future `navigation.blood`: address parsing, breadcrumbs, Quick access, This PC, and per-tab history persistence.
- Future `views.blood`: reusable details/list/tiles/icon renderers, column sizing, virtualized rows, and preview pane.
- Future `commands.blood`: shared command registry for ribbon, context menus, and selection-aware file operations.
- Future `platform_windows.blood`: drives, known folders, native shell menus, icon/thumbnail extraction, drag/drop, recycle bin, and the isolated Windows FFI adapter.

## Current feature status

| Feature | Status |
|---|---|
| Address bar and direct navigation | Implemented |
| Back/Forward history model | Implemented and tested |
| Quick access / This PC layout | UI placeholders only |
| Multi-tab management | Implemented: create, switch, close, and retain each tab's current folder |
| Details/List/Tiles/Icons selectors | Implemented: distinct row density and metadata layouts |
| Hidden-file visibility | Implemented |
| File/folder opening | Implemented |
| Sorting | Implemented: Name, Type, Size, and Modified columns; repeated selection reverses direction |
| Multi-selection | Pending; one active path can be selected |
| New folder, rename, copy, move, paste, delete | Pending |
| Keyboard commands | Partial: Ctrl+T creates a tab, Ctrl+W closes the active tab, Ctrl+Tab cycles forward, Backspace navigates up, and Enter opens the selected item |
| Context menus | Pending; the UI package exposes input and menu primitives, but no Explorer context menu is wired yet |
| Properties and preview pane | Pending |
| Native folder picker | Blocked by Blood native-link safety gate on `ui.desktop` |
| Drag/drop, Shell icons/thumbnails, recycle bin | Windows Shell COM adapter pending |

Tabs retain their current folder path. Back/Forward history is reset when switching tabs, and search text and selection are cleared. Sorting is performed in the desktop client over the current shell response; folders remain grouped before files in directory listings. Directory Type sorting derives the extension from each entry's name because the directory listing contract does not expose a separate extension field.

The keyboard shortcuts are window-level bindings. They do not provide multi-selection, clipboard operations, rename, delete, copy/move, or paste. Those commands require a selection model and filesystem operation contracts that are not part of this UI increment. Native context menus, drag/drop, and standard file mutations remain pending.

## Standard Explorer command policy

All entry points must call one shared command layer. The same operation should behave identically whether invoked from the ribbon, a context menu, a keyboard shortcut, or an agent tool. Destructive operations must have explicit confirmation in the UI and an approval policy in the agent API. Permanent deletion must never be silently substituted for Recycle Bin behavior.
