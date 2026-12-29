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

- `explorer_model.blood`: view modes, sort keys, tab data, and pure navigation-history transitions.
- `main.blood`: app composition, current shell client, view rendering, and message dispatch.
- Future `navigation.blood`: address parsing, breadcrumbs, Quick access, This PC, tabs, and history persistence.
- Future `views.blood`: details/list/tiles/icon renderers, column sizing, sorting, virtualized rows, and preview pane.
- Future `commands.blood`: shared command registry for ribbon, context menus, keyboard shortcuts, and selection-aware file operations.
- Future `platform_windows.blood`: drives, known folders, native shell menus, icon/thumbnail extraction, drag/drop, recycle bin, and the isolated Windows FFI adapter.

## Current feature status

| Feature | Status |
|---|---|
| Address bar and direct navigation | Implemented |
| Back/Forward history model | Implemented and tested |
| Quick access / This PC layout | UI placeholders only |
| Multi-tab management | Model type only |
| Details/List/Tiles/Icons selectors | State selectors; distinct renderers pending |
| Hidden-file visibility | Implemented |
| File/folder opening | Implemented |
| Sorting and multi-selection | Pending |
| New folder, rename, copy, move, paste, delete | Pending |
| Context menus and keyboard command map | Pending |
| Properties and preview pane | Pending |
| Native folder picker | Blocked by Blood native-link safety gate on `ui.desktop` |
| Drag/drop, Shell icons/thumbnails, recycle bin | Windows Shell COM adapter pending |

## Standard Explorer command policy

All entry points must call one shared command layer. The same operation should behave identically whether invoked from the ribbon, a context menu, a keyboard shortcut, or an agent tool. Destructive operations must have explicit confirmation in the UI and an approval policy in the agent API. Permanent deletion must never be silently substituted for Recycle Bin behavior.
