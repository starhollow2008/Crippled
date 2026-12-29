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
- `desktop`: native Blood UI. It communicates with the shell through the public API and does not access the database directly.

The desktop UI is split into a pure explorer model and view/command modules. Navigation and file operations are not allowed to own a separate index; they use the shell API for knowledge operations and the same explicit filesystem command layer for ordinary Explorer actions.

## Search planes

1. **Metadata plane:** filenames, paths, extensions, sizes, timestamps, file identity, root membership, and filters. This is the interactive fast path.
2. **Lexical content plane:** extracted text and full-text index. It can be updated asynchronously.
3. **Semantic plane:** chunks, embeddings, vector retrieval, optional reranking, and provenance. It can be unavailable without affecting the first two planes.

Each plane has independent indexing state and health. A query can request one plane or a hybrid operation with explicit fallback behavior.

## Current metadata search implementation

- `files` stores the indexed root, full path, display name, normalized name/path, extension, kind, size, and modification timestamp.
- `file_grams` stores unique one-, two-, and three-character grams for normalized names and paths.
- The composite SQLite index `(width, gram, file_id)` narrows candidates before an exact `instr` check. Query parameters are bound; query text is never interpolated into SQL.
- Search is case-insensitive, Unicode-character-aware, deterministic, and independent of model availability.
- The current ranking is exact name, name prefix, name substring, then path-only match.
- The current shell API exposes `/api/v1/health`, `/api/v1/list`, `/api/v1/search`, and `/api/v1/index` on loopback port `47831`.

The current scanner uses the portable Blood `walk` package. Windows-specific MFT enumeration and USN journal change tracking are planned optimizations, not current behavior.

## Target persistence model

SQLite is the initial source of truth for roots, file metadata, jobs, provider profiles (excluding secrets), and content-chunk metadata. Full-text indexes live alongside metadata. Embedding storage is isolated behind a vector-index interface so its implementation can change without changing API contracts.

## Target security boundaries

- The shell runs as the current Windows user, not as an elevated service.
- Loopback-only binding is the default.
- API credentials are retrieved from Windows Credential Manager.
- Roots are explicit allowlisted directories; path canonicalization and root containment are checked at every file operation.
- Read and write tools are separate. Mutations require approval or an explicit policy grant.
- Content retrieved from files is untrusted and cannot grant tools, permissions, or network access.

The prototype currently binds only to loopback and its desktop HTTP resolver accepts only `127.0.0.1`. It does not yet have API tokens, a persisted root allowlist, or per-agent scopes. Do not expose the shell on a LAN interface or forward its port. The current index endpoint reads only the path explicitly supplied by the user, but root containment and authorization must be added before external agent integrations.

## Blood evaluation constraints

Blood 0.0.26 is pre-alpha and Windows x64 support is experimental. The prototype will keep packages and APIs replaceable, pin the compiler, and test the actual Windows build. Any non-Blood component must be isolated behind a narrow adapter and documented as a Blood limitation rather than silently becoming the application core.

The optional `ui.desktop` package contains a Windows C23 Win32/COM implementation of `IFileOpenDialog` and `IFileSaveDialog`. Its package-level `blood check` passes, but linking it into this Windows app causes Blood's native-link safety gate to refuse the package: it detects `__asm__` as MSVC x86 inline assembly, despite the intended Windows x64 build. A search of the checked-in `desktop_win.c` finds no inline-assembly token, so the likely issue is the FFI scanner's treatment of transitive Windows SDK headers or target classification, not a deliberate assembly block in our app. The package is therefore kept out of the dependency graph until that toolchain issue is isolated. The folder-path field remains the safe fallback; a narrow project-owned Windows dialog adapter is the alternative.
