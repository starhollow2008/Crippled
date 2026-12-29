# Crippled

A Windows 10-inspired file explorer and local knowledge engine, written in Blood. The independent Explorer Shell owns filesystem access, metadata persistence, indexing, and retrieval. The modular desktop UI is a client of the shell API.

**Current prototype:** 0.1.0 · Blood 0.0.26 · Windows x64

## Architecture

- `core/` — shared JSON contracts, normalization, Unicode n-grams, and search ranking.
- `shell/` — independent loopback HTTP service, SQLite metadata index, root scan generations, filename/path search, and the FTS5 content-chunk store.
- `desktop/` — native Blood UI for browsing, tabs, view modes, sorting, indexing, and search.
- `docs/explorer-ui.md` — Windows 10-style UI architecture and standard Explorer feature inventory.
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

1. Browse folders with the address field, **Go**, **Up**, Back/Forward, and folder names.
2. Open and switch tabs; choose Details, List, Tiles, or Icons and sort by name, type, size, or modified time.
3. Use **Open** to launch a file with its Windows default application.
4. Select a folder and press **Index folder** to add its metadata to the local search index.
5. Search indexed filenames and paths with exact, prefix, and partial substring matching.

Stop only Crippled's running processes with:

```powershell
.\stop.ps1
```

## Current limitations

- Metadata indexing is synchronous and manually triggered. Persisted roots and scan generations are tracked; stale metadata is removed only after a complete, error-free rescan. Live filesystem watchers, background scan execution, cancellation/progress wiring, USN journal tracking, and MFT enumeration are not implemented yet.
- An FTS5 chunk store and bounded plain-text/Markdown chunking module exist, but content indexing/search are not yet wired into the running shell API or automatic root scans.
- Embedding generation, vector RAG, reranking, a live MCP server, provider request execution, Windows credential storage, and per-agent permissions are not implemented yet.
- The UI has the Windows 10-inspired layout, tabs, view modes, sorting, and hidden-file visibility. Multi-selection, full context menus, wired file mutations, previews, drag/drop, and persisted Quick Access remain in progress.
- The native folder picker is deferred: Blood's optional `ui.desktop` package currently trips a native-link safety gate that flags `__asm__` as MSVC x86 inline assembly, even though its checked-in Windows source contains no such instruction. The path field remains the fallback while we isolate the toolchain issue.
- Metadata updates are transactional, and overlapping scan roots are rejected. The shell is loopback-only, but API authentication and per-agent permission scopes are not implemented. Any local process able to reach the port is currently trusted; do not expose or forward it.

See `docs/roadmap.md` for the implementation milestones. The UI target is the familiar Windows 10 Explorer layout, not the Windows 11 command-bar design.

## Branding

The Crippled wordmark, mark, and application icon are documented in [`docs/branding.md`](docs/branding.md).
