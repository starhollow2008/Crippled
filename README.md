# Crippled

A Windows 11-inspired file explorer and local knowledge engine, written in Blood. The independent Explorer Shell owns filesystem access, metadata persistence, indexing, and retrieval. The modular desktop UI is a client of the shell API.

**Current prototype:** 0.1.0 · Blood 0.0.26 · Windows x64

## Architecture

- `core/` — shared JSON contracts, normalization, Unicode n-grams, and search ranking.
- `shell/` — independent loopback HTTP service, SQLite metadata index, root scan generations, filename/path search, and the FTS5 content-chunk store.
- `desktop/` — native Blood UI for browsing, tabs, view modes, sorting, indexing, and search.
- `docs/explorer-ui.md` — Windows 11-style UI architecture and standard Explorer feature inventory.
- `docs/branding.md` — brand colors, logo assets, usage guidance, and packaging notes.
- `docs/behavior.md` — target behavior and current implementation gaps.
- `docs/architecture.md` — process boundaries and ownership.
- `docs/roadmap.md` — planned milestones.

The shell listens on `127.0.0.1:47831`. Its SQLite database is stored at `%LOCALAPPDATA%\Crippled\index.db`.

## Build

Install Blood 0.0.26 for Windows x64, then run:

```powershell
.\build.ps1
```

The build script runs package lock/fetch, checks, tests, and builds both executables into `dist/`.
It also copies the brand assets into `dist/branding/` for use alongside the executables.

If Blood is not on `PATH`, the script checks `%LOCALAPPDATA%\Programs\Blood\bin`. If `C:\Users\<you>\tools\blood-source` exists, it uses that local clone as `BLOOD_PKG_OFFICIAL_REPO`; otherwise Blood uses its configured package source.

## Run

```powershell
.\run.ps1
```

Or double-click `run.bat`. The launcher starts the shell hidden if it is not already responding, then opens the desktop UI. The UI starts in your Windows user folder.

In the UI:

1. Browse with Back/Forward/Up, clickable breadcrumbs, or Ctrl+L to edit the address; search the current indexed namespace from the search field.
2. Open and switch folder tabs; double-click files/folders, or use Enter and the right-click/Shift+F10 context menu.
3. Use Details, List, Tiles, or Icons; cycle sort columns from the command bar. Details uses aligned, single-line metadata columns.
4. Create folders, rename, copy to, move to, and inspect properties through selection-aware dialogs.
5. Queue a folder for metadata indexing with **Index folder** and search indexed filenames and paths.

Stop only Crippled's running processes with:

```powershell
.\stop.ps1
```

## Current limitations

- Metadata indexing is synchronous and manually triggered. Persisted roots and scan generations are tracked; stale metadata is removed only after a complete, error-free rescan. Live filesystem watchers, background scan execution, cancellation/progress wiring, USN journal tracking, and MFT enumeration are not implemented yet.
- An FTS5 chunk store and bounded plain-text/Markdown chunking module exist, but content indexing/search are not yet wired into the running shell API or automatic root scans.
- Embedding generation, vector RAG, reranking, a live MCP server, provider request execution, Windows credential storage, and per-agent permissions are not implemented yet.
- The UI follows the supplied Windows 11 dark Explorer reference, with tabs, breadcrumbs, Quick Access, Details/List/Tiles/Icons, sorting, multi-selection, right-click/Shift+F10 in-app context menus, safe create/rename/copy/move dialogs, and an optional selected-item metadata pane. Native Shell context menus, media thumbnails, drive enumeration, drag/drop, Recycle Bin, and native file clipboard formats remain pending.
- The native folder picker is deferred: Blood's optional `ui.desktop` package currently trips a native-link safety gate that flags `__asm__` as MSVC x86 inline assembly, even though its checked-in Windows source contains no such instruction. The path field remains the fallback while we isolate the toolchain issue.
- Metadata updates are transactional, and overlapping scan roots are rejected. The shell is loopback-only, but API authentication and per-agent permission scopes are not implemented. Any local process able to reach the port is currently trusted; do not expose or forward it.

See `docs/roadmap.md` for the implementation milestones. The visual target is the supplied current Windows 11 Explorer screenshot.

## Branding

The Crippled wordmark, mark, and application icon are documented in [`docs/branding.md`](docs/branding.md).
