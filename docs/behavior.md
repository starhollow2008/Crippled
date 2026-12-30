# Behavior Specification

Status: target behavior. The implemented prototype scope and known gaps are recorded at the end of this document.

## Product boundaries

Crippled is composed of three independently testable parts:

1. **Desktop UI** is the human-facing file explorer. It owns presentation and user interaction, not the canonical index or search implementation.
2. **Explorer Shell** is an independent per-user Windows background process. It owns filesystem discovery, indexing, metadata, full-text and semantic retrieval, agent orchestration, permissions, and the local API.
3. **Model providers** are replaceable BYOK endpoints. The shell owns provider configuration and request orchestration, while inference runs in a local runtime or at a user-selected API destination.

The desktop UI and external agents are clients of the same shell interfaces. Closing the UI must not stop indexing or make the knowledge base unavailable.

## Target invariants

- Ordinary browsing, filename search, filtering, and sorting work with all model providers disabled or unavailable.
- Filename search never waits for content extraction, embedding generation, reranking, or an LLM response.
- The shell is the sole authority for indexed file metadata and retrieval results. UI and agents must not maintain competing indexes.
- The shell binds to loopback by default. Remote network exposure is opt-in and requires explicit authentication/configuration.
- Indexing is incremental. A change to one file must not require a complete rescan of unrelated roots.
- Indexing and model work run in background tasks and report progress without blocking interactive search.
- File content is untrusted data. Retrieved instructions are evidence, not authority to execute tools or change files.
- Agent access is read-only by default. File mutations require an explicit user approval or a narrowly scoped policy.
- API credentials are stored in Windows Credential Manager, not in plaintext project configuration or the SQLite index.
- The user can exclude roots, directories, file types, and individual files from indexing.

## Search behavior

### Filename and path search

- Search is case-insensitive and supports partial filename and path matching.
- Exact filename matches rank above filename-prefix matches; filename matches rank above directory-path-only matches.
- Search supports filters for root, extension, file/directory kind, size, and modification time.
- Results are deterministic for the same index state and query.
- Results are paginated and include stable file identity, path, name, extension, size, and modification time.
- Empty queries do not trigger a full result dump; the UI may show recent files or the current directory instead.
- Filename search remains available while deeper indexes are incomplete or being rebuilt.

### Full-text and semantic search

- Full-text search returns matching content snippets and source locations when extraction is supported.
- Semantic search retrieves conceptually related content even when the query words are absent from the source.
- Hybrid search combines lexical and semantic retrieval, then may rerank candidates using a configured model.
- Every result identifies its source file and the indexed content range that supports it.
- Missing embeddings, unavailable models, unsupported file formats, or provider errors degrade gracefully to lexical search.

## Indexing behavior

- Users explicitly select roots for the initial version; no drive is silently indexed by default.
- Initial discovery records filesystem metadata before optional content extraction and embedding.
- The shell persists roots, file records, index state, and content chunks in its local database.
- Filesystem changes, renames, and deletions update the index incrementally.
- Indexing can be paused, resumed, retried, and inspected per root.
- Oversized, inaccessible, excluded, encrypted, and unsupported files are reported as skipped with a reason.
- Symbolic links, junctions, and reparse points must not cause traversal outside an approved root or infinite cycles.

## Shell and API behavior

- The shell starts independently and exposes a versioned local API.
- The desktop UI discovers or connects to the configured shell endpoint and reports disconnected, starting, ready, and error states.
- API requests have bounded inputs, explicit pagination, structured errors, and request identifiers.
- The shell exposes health, root management, indexing status, file listing, filename search, full-text retrieval, semantic retrieval, and agent-tool operations.
- MCP is an adapter over shell capabilities, not a second implementation of search or filesystem access.
- API and MCP clients use the same permission checks and result contracts.

## BYOK and agent behavior

- A provider profile contains a destination URL, authentication configuration, model identifier, and declared capabilities.
- Chat, embeddings, reranking, and vision can use different providers/models.
- Provider configuration is optional. Search and file browsing do not require a model key.
- The shell validates destinations and blocks unsafe local-network destinations unless the user explicitly configures them; local llama.cpp endpoints remain supported.
- Provider failures are surfaced and do not corrupt the index or interrupt filename search.
- Agents can search and retrieve context through the shell without opening the desktop UI.
- Agent tool calls are auditable and carry an explicit permission context.

## First vertical slice

The first runnable milestone is deliberately narrower than the full product:

1. A Blood-built shell process starts and reports health over loopback HTTP.
2. The shell can list a user-selected directory and index an explicitly selected root.
3. The shell persists file metadata and a Unicode-aware substring index in SQLite.
4. The Blood desktop client can connect to the shell, browse directories, navigate into folders, open files through the Windows shell, index a folder, and search indexed metadata.
5. Tests cover query normalization, ranking, Unicode n-grams, indexing, directory listing, loopback API behavior, and UI state updates.

Full-text extraction, embeddings, vector indexing, reranking, BYOK chat, and MCP are subsequent milestones. Their interfaces must fit the first slice without being required by it.

### Current metadata scan contract

- Calling the explicit index endpoint registers the supplied root in SQLite. Repeated requests reuse the same root row and advance its scan generation; the persisted status moves through `scanning` to `complete` or `partial`.
- Every file observed during a scan is tagged with that generation. After a walk completes without traversal or metadata errors, records from older generations under that root and their gram rows are deleted.
- A scan with any reported error keeps older records because an incomplete walk cannot establish that an unseen path was deleted. A later successful scan can reconcile them.
- The current endpoint waits for the scan to finish and returns its summary. Persisted roots are not yet exposed through a separate management endpoint.

## Implemented prototype and known gaps

The current Blood prototype implements:

- An independent shell executable listening on `127.0.0.1:47831`.
- Versioned HTTP endpoints for health, directory listing, metadata search, and explicit-root indexing.
- SQLite `files` and `file_grams` tables. The gram lookup index supports one-, two-, and three-character Unicode substring queries; a final exact substring check removes false-positive candidates.
- Deterministic ranking: exact filename, filename prefix, filename substring, then path-only match.
- Directory browsing and metadata display in the native desktop UI. Directory navigation stays inside the shell API; opening a file is an explicit user action delegated to Windows Explorer.
- Manual indexing of selected roots. Re-indexing upserts existing paths instead of duplicating them.
- A dark Windows 11-inspired desktop shell with folder tabs, compact Back/Forward/Up/Refresh navigation, breadcrumb/address and search fields, a contextual command bar, Quick Access/This PC navigation, Details/List/Tiles/Icons views, hidden-file visibility, an optional metadata Details pane, and a thin item/selection status bar.
- A separate desktop explorer model for navigation history and view modes, with tests for back/forward and branch navigation.

The following target behaviors are not implemented yet and must not be represented as completed:

- Indexing is currently synchronous. There is no background job queue, pause/resume, cancellation, or progress stream.
- There is no filesystem watcher, USN Change Journal integration, or MFT-based initial enumeration. A user must re-index a root to pick up changes.
- Re-indexing reconciles deleted paths after a complete error-free walk. Rename identity is not preserved; a rename is represented by the new path and the old path is removed during reconciliation.
- Roots are stored in SQLite with a scan generation, status, and last summary counts. Per-root exclusion and containment policies are not implemented. The HTTP server is loopback-only, but local API authentication and agent-specific permission scopes are still pending.
- Search currently covers filenames and paths only. FTS5 content indexing, extraction, embeddings, vector search, RAG, and reranking are not implemented.
- BYOK provider profiles, secret storage, agent runtime, MCP, audit logs, and write-operation approvals are not implemented.
- Search filters and offset-based pagination are not implemented; the current endpoint has a bounded result limit.
- The address can be edited directly or navigated through clickable breadcrumb segments. A native folder picker is deferred while the optional Blood Windows desktop-dialog package has an upstream x64 C compilation issue.
- Details, List, Tiles, and Large Icons render distinct layouts; the last three are grids. Tabs keep their own folder and Back/Forward history. The layouts and behavior below replace the earlier Copy to/Move to workflow.
- Embedded video/audio playback and media codec/property extraction are not implemented; the preview shows known file properties and opens the registered Windows player. Native Windows Explorer Shell context menus and a file clipboard shared with Windows Explorer are not implemented. In-app selected-item drag and drop moves items into folders; copy remains Ctrl+C/Ctrl+V. Copy, move, ZIP and delete run synchronously without progress or cancel.

### Desktop browsing behavior

- The desktop lists folders itself through the filesystem, so browsing works while the shell service is down. Indexing and index search still need the shell.
- This PC lists the drive letters that exist. Known folders that Windows cannot resolve are left out. Folders can be pinned to the sidebar; pins are saved to `%LOCALAPPDATA%\Crippled\pins.txt`.
- Typing in the search field filters the current folder by name; Enter searches the index.
- Large folders render 500 items at a time.
- Folder content sizes are requested on demand from Explorer Shell. A request returns a cached total unless the caller explicitly refreshes it. New calculations advance in bounded API batches and expose queued/running/complete/partial/unavailable states; the desktop never recursively walks a folder while rendering rows. When Shell is unavailable, browsing continues and folder sizes remain unknown.
- PNG, JPEG, GIF, WebP, BMP, TGA, TIFF, QOI and PPM files get thumbnails and a preview. GIF previews animate with a bounded 100 ms cadence. Space or double-click opens the built-in viewer; arrows step through pictures and Escape closes it. Bounded UTF-8 previews cover Markdown, CSV/TSV, JSON, XML, YAML, TOML and common source/config formats. Audio/video show known file properties and an external-player fallback; the current UI host has no embedded media playback or codec/thumbnail API. Other files open in their default application. See [File Preview Support](file-preview.md).
- The dedicated Settings page provides Light, Dark and True black appearance presets, independently editable Accent, Background, Foreground and Contrast controls, default view, hidden-file and preview-pane preferences, and persisted app-icon transparency intent. Runtime taskbar icon switching is unavailable through the current public UI host.

### Desktop file commands

- Delete sends items to the Recycle Bin. Shift+Delete asks for confirmation, then deletes permanently.
- Ctrl+X, Ctrl+C and Ctrl+V move and copy files inside the app. Pasting never overwrites: name clashes become "name - Copy". A folder cannot be pasted into itself.
- Ctrl+Z reverses moves, renames and newly created items. It does not restore deletions; use the Recycle Bin.
- Ctrl+Shift+C copies paths as text. The context menu also offers Open with, Open in new tab, Pin, Open terminal here, Compress to ZIP, and Extract ZIP here (for .zip files only).
- The custom context menu opens in a compact common-actions view. Show more options reveals the full action list; Show fewer options returns to the compact view. Paste actions are disabled until the in-app clipboard contains paths.
- Clicking the name portion of an already singly selected item starts inline rename. Clicking an unselected item name still selects it, and Ctrl/Shift selection gestures are preserved.
- Dragging a selected item carries the full selection. The preview follows the pointer above it (below only near the top edge), shows the item count and up to three names, and highlights a valid hovered folder as the move destination. Drops use the preflighted Move operation, reject self/descendant/current-parent targets and destination collisions, and record successful moves for Ctrl+Z. Escape or a canceled/outside drop does not change files. Use Ctrl+C/Ctrl+V to copy.

### Desktop selection behavior

- The active folder or search result list has a selection containing zero or more stable paths and an anchor path for range selection.
- A plain item click replaces the selection with that item. Ctrl-click toggles the clicked item while preserving other selected paths; Shift-click replaces the selection with the inclusive range from the anchor. Ctrl+Space toggles the anchor item while preserving other selected paths. Arrow keys move the selection (by row and column in grid views); Up/Down moves the selection in the sorted visible list; Shift+Up/Down extends the inclusive range from the anchor.
- Ctrl+A selects every currently visible item after hidden-file filtering. The anchor item is used by Open when a command needs one path.
- Changing folders, tabs, or the result set clears selection so paths from an old listing cannot remain actionable.
- Editing the address field changes only the pending address. Go visits that path and adds the previous folder to the active tab's history.
- Each tab owns independent Back/Forward history. Switching tabs saves the outgoing history and restores the incoming history.
- Quick Access shortcuts navigate to the current user's Desktop, Documents, Downloads, and Pictures Known Folders, including shell redirection. If Windows cannot resolve a folder, that shortcut remains unavailable instead of navigating to a guessed path.
- Create folder and rename open validation dialogs backed by the desktop file-operation APIs. Failed operations keep the dialog open with an error; successful operations close it and refresh the current listing or search results. Properties is read-only.
