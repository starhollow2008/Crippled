# Desktop file operations

The desktop command layer is split into `desktop/commands.blood` and
`desktop/file_ops.blood`. Both use the `explorer_desktop` namespace and can be
called from the ribbon, keyboard handlers or a `ui.kit.menu_with` callback.

## Selection and commands

`FileSelection.new()` creates an ordered selection. `add(path)` ignores empty
and duplicate paths; `clear()`, `len()`, `is_empty()` and `paths()` expose its
state. `selection_path_text(selection)` returns CRLF-separated paths for a
platform clipboard adapter, or `None` for an empty selection.

`file_context_menu(selection_count)` returns `Vec<ui.kit.MenuEntry>` with
selection-sensitive disabled states. Feed it to `ui.kit.menu_with`. Convert an
activated action using `command_from_menu_id(id)` or
`command_from_menu_index(index)`, which return `Option<ExplorerCommand>`.
`ExplorerCommand` covers rename, new folder, copy, move, permanent delete,
properties and copy path.

## Operations

| API | Behavior |
|---|---|
| `rename_entry(path, new_name)` | Renames one item after validating a leaf name and checking for collisions. |
| `create_folder(parent, name)` | Creates one child directory and refuses an existing target. |
| `copy_entry(source, destination)` | Copies one file or directory into an existing directory. |
| `copy_selection(selection, destination)` | Preflights all selected paths and destination names, then copies each item. |
| `move_entry(source, destination)` | Moves one item with filesystem rename. |
| `move_selection(selection, destination)` | Preflights all selected paths and destination names, then moves each item. |
| `permanently_delete(path, confirmed)` | Recursively removes one path only when `confirmed` is true. |
| `permanently_delete_selection(selection, confirmed)` | Validates the whole selection, then permanently removes each path. |
| `file_properties(path)` | Returns path, kind, byte size and modified timestamp, or `None`. |

Mutation functions return `FileOpResult { success, affected, message }`.
Batch operations stop on the first failure and report how many earlier items
completed. Copy and move reject existing destination names. Directory copies
recurse through ordinary files and directories to a maximum depth of 128,
inspect each entry with `lstat`, reject symbolic links and unsupported entry
types, and remove a partially copied destination on error. Batch operations
reject a selection containing both a directory and one of its descendants.
Moves use the filesystem rename operation, so a cross-volume move reports a
failure and leaves the source in place.

## Safety rules and current limits

Names reject empty values, dot components, separators, control characters,
Windows reserved punctuation and reserved device names (including names with
extensions). Paths must be absolute and must not identify a
drive or UNC share root. A destination cannot be the source itself or a child
of the source directory. Copy operations use `CopyOverwrite.FailIfExists` and
preserve source permissions. Permanent deletion calls `std.sys.Fs.remove_tree`;
it is not a Recycle Bin operation. The UI must label it permanent and ask for
confirmation before calling the operation.

The desktop package has no standalone clipboard handle. `selection_path_text`
provides the payload for a window-host clipboard adapter; native clipboard
write and file-content copy/paste staging are not implemented in this module.
The operation layer is ready for UI integration; `desktop/main.blood` remains
the caller that owns selection state, dialogs, confirmation and refresh.
