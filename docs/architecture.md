# Architecture

## Process model

```text
Crippled Desktop (Blood native UI)
              |
              | versioned loopback HTTP API
              v
Explorer Shell (independent Blood process)
  |-- filesystem discovery and change tracking
  |-- metadata and indexing coordinator
  |-- filename/path search
  |-- full-text and semantic retrieval
  |-- permissions and agent orchestration
  |-- MCP adapter
  |-- BYOK provider adapters
              |
              +--> SQLite metadata / FTS / job state
              +--> vector index and extracted content
              +--> local llama.cpp or configured remote APIs

External agents ---------------- MCP / HTTP API --------> Explorer Shell
```

## Ownership

- `core`: shared request/response types, search normalization and ranking, stable identifiers, and API version contracts. It has no UI, database, network, or model-provider dependency.
- `shell`: background service, filesystem access, persistence, search/retrieval, agent permissions, MCP, and provider orchestration.
- `desktop`: native Blood UI. It uses the public shell API for indexing and search and does not access the database directly.

The desktop UI is split into a pure explorer model and view/command modules. It lists folders and runs file operations directly through `std.sys.Fs`; indexing and index search go through the shell API, so the desktop owns no index. Recycle Bin, ZIP and terminal actions run PowerShell (`shell_actions.blood`). Pictures are decoded in-process with the `image` package (`media.blood`).

## Search planes

1. **Metadata plane:** filenames, paths, extensions, sizes, timestamps, file identity, root membership, and filters. This is the interactive fast path.
2. **Lexical content plane:** extracted text and full-text index. It can be updated asynchronously.
3. **Semantic plane:** chunks, embeddings, vector retrieval, optional reranking, and provenance. It can be unavailable without affecting the first two planes.

Each plane has independent indexing state and health. A query can request one plane or a hybrid operation with explicit fallback behavior.

## Current metadata search implementation

- `files` stores the indexed root, full path, display name, normalized name/path, extension, kind, size, and modification timestamp.
- `file_grams` stores unique one-, two-, and three-character grams for normalized names and paths.
- A file metadata upsert and replacement of its gram rows run in one SQLite transaction. If any gram write fails, the previous metadata and grams remain intact.
- The composite SQLite index `(width, gram, file_id)` narrows candidates before an exact `instr` check. Query parameters are bound; query text is never interpolated into SQL.
- Search is case-insensitive, Unicode-character-aware, deterministic, and independent of model availability.
- The current ranking is exact name, name prefix, name substring, then path-only match.
- The current shell API exposes `/api/v1/health`, `/api/v1/list`, `/api/v1/search`, and `/api/v1/index` on loopback port `47831`.
- Folder sizes use `/api/v1/folder-size` to reuse a cached total or create a persisted job, and `/api/v1/folder-size/status?job_id=...` to advance a bounded batch and read progress. Each status request processes at most eight directory chunks and 512 entries; completed totals have a five-minute monotonic-time cache TTL and can be explicitly refreshed. The desktop requests folder rows only in the Details view and keeps normal filesystem browsing available when Shell cannot be reached.
- Folder-size traversal is cooperative: it advances only when the desktop polls job status, not on a detached worker thread. `Fs.list` still materializes all immediate children of one directory, so an exceptionally large single directory can make one poll slow even though entry processing is capped.

The current scanner uses the portable Blood `walk` package. Windows-specific MFT enumeration and USN journal change tracking are planned optimizations, not current behavior.

## Target persistence model

SQLite is the initial source of truth for roots, file metadata, jobs, provider profiles (excluding secrets), and content-chunk metadata. Full-text indexes live alongside metadata. Embedding storage is isolated behind a vector-index interface so its implementation can change without changing API contracts.

## Current local API security boundary

- The shell runs as the current Windows user and listens on the fixed loopback port `127.0.0.1:47831`; the desktop resolver also accepts only `127.0.0.1` (and maps `localhost` to it).
- The API has no token authentication, caller identity, per-agent scopes, or CSRF protection. Loopback limits network reachability, but it does not distinguish the desktop from another local process. Treat every local process able to reach the port as trusted with the API's current read and indexing capabilities.
- The first `/api/v1/index` request for a directory creates its persisted root entry. The shell canonicalizes the requested directory before scanning. Exact re-scans are allowed; ancestor/descendant overlap with another registered root is rejected so a scan's stale-record reconciliation cannot delete records belonging to another root.
- This persisted root table is a record of explicitly indexed roots, not an authenticated allowlist: any process that can call the local API can request a first scan of another directory. The `/api/v1/list` endpoint also accepts a caller-supplied path and returns directory-entry metadata.
- Keep the shell bound to loopback. Do not expose it on a LAN interface, forward its port, or connect untrusted agents until authentication, caller authorization, and path-scoped permissions are implemented. Content retrieved from files remains untrusted and cannot grant tools, permissions, or network access.

## Planned security boundaries

- Authenticate API clients and assign per-agent scopes before adding external agent integrations.
- Make filesystem roots an authenticated allowlist and enforce canonical path containment at every read and write operation, including symlink targets.
- Keep read and write tools separate; mutations require approval or an explicit policy grant.

## Blood evaluation constraints

Blood 0.0.26 is pre-alpha and Windows x64 support is experimental. The prototype will keep packages and APIs replaceable, pin the compiler, and test the actual Windows build. Any non-Blood component must be isolated behind a narrow adapter and documented as a Blood limitation rather than silently becoming the application core.

The optional `ui.desktop` package contains a Windows C23 Win32/COM implementation of `IFileOpenDialog` and `IFileSaveDialog`. Its package-level `blood check` passes, but linking it into this Windows app causes Blood's native-link safety gate to refuse the package: it detects `__asm__` as MSVC x86 inline assembly, despite the intended Windows x64 build. A search of the checked-in `desktop_win.c` finds no inline-assembly token, so the likely issue is the FFI scanner's treatment of transitive Windows SDK headers or target classification, not a deliberate assembly block in our app. The package is therefore kept out of the dependency graph until that toolchain issue is isolated. The folder-path field remains the safe fallback; a narrow project-owned Windows dialog adapter is the alternative.
