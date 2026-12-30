# Roadmap

Desktop app plans are in [desktop-roadmap.md](desktop-roadmap.md).

## 0.1 — Metadata explorer prototype

**Implemented**

- Independent Blood shell process and loopback HTTP API.
- SQLite metadata persistence and Unicode-aware trigram substring search.
- Deterministic exact/prefix/substring/path ranking.
- Directory listing, navigation, explicit folder indexing, and Windows file opening.
- Native Blood desktop UI and loopback client.
- Core, shell, API, and UI tests.

## 0.2 — Windows 11 Explorer shell

- Modular model/navigation/view/command/platform layers.
- Back/forward history, multi-tab locations, address bar, Quick access and This PC navigation.
- Details, list, tiles and icon views; stable sorting, multi-selection and hidden-file visibility.
- Selection-aware create, rename, copy-to, move-to, properties and open commands.
- Compact folder tabs, breadcrumb/address/search, contextual command bar, flat navigation, Details/List/Tiles/Icons, multi-selection and sortable columns.
- In-app right-click/Shift+F10 context menu and keyboard navigation; metadata Details pane.
- [x] Picture thumbnails and viewer, text preview, drive list, Recycle Bin delete, in-app cut/copy/paste and undo, pinned folders.
- [ ] Native Shell context menus, video thumbnails and playback, drag/drop, system file clipboard, background file operations with progress.
- Match the supplied Windows 11 command-bar interaction model; do not reintroduce the old File/Home/View ribbon.
- Use virtual lists for large directories and keep navigation independent of indexing/model state.

## 0.3 — Reliable filesystem index

- [x] Persist explicitly indexed roots and per-root scan generation, status, and summary counts.
- [x] Reconcile deleted paths after a complete error-free scan; retain older records after partial scans.
- [ ] Move indexing into background jobs with progress, cancellation, pause, and resume.
- [ ] Add filesystem watcher integration and recovery after missed notifications.
- Investigate NTFS MFT enumeration for fast initial metadata discovery and USN Change Journal for incremental updates.
- Add root containment, reparse-point policy, exclusions, and local API authentication.
- Add benchmarks for 10k, 100k, and 1M paths; measure p50/p95 search latency and indexing throughput.

### Verified Blood building blocks

- `watch` already provides recursive Windows IOCP / `ReadDirectoryChangesW` notifications, event coalescing, and overflow reporting. Overflow recovery must trigger a full root reconciliation.
- `std.tasks.PoolTasks` provides a native work-stealing pool for bounded background indexing and extraction jobs.
- `std.sys.Stat.file_id()` exposes volume identity plus the full 128-bit file ID. Persist the complete identity, not only an inode-like low word.
- No USN Journal or MFT enumeration API is currently exposed by Blood. Treat those as an optional Windows-specific adapter with ordinary `walk` as the supported fallback.

## 0.4 — Full-text knowledge base

- Extract text from plain text, Markdown, PDF, Office documents, and source code.
- Store document/chunk provenance and extraction status.
- Add SQLite FTS5 content search with snippets and source offsets.
- Re-index only changed content and report unsupported or unreadable files.

### Verified Blood building blocks

- `bsqlite` includes an FTS5 implementation with `MATCH`, BM25 ranking, and `unicode61` tokenization.
- `pkg/pdf` supports bounded partial text extraction but has font/encoding limitations and no OCR.
- `pkg/zip` and `pkg/xml` can support Office Open XML extraction; there is no turnkey Office extractor yet.

## 0.5 — Semantic retrieval / RAG

- Add a replaceable embedding-provider interface.
- Support local ONNX embedding models and llama.cpp-compatible embedding endpoints.
- Add a replaceable vector index and hybrid lexical/vector retrieval.
- Add optional reranking and evidence-grounded related-file discovery.
- Keep semantic indexing asynchronous and optional.

### Initial implementation constraint

Blood currently has no ONNX inference runtime, embedding runtime, vector database, ANN/HNSW index, or sqlite-vec integration. Start with a replaceable HTTP embedding provider and exact cosine ranking in the shell; only add ANN after measured scale requires it. A local llama.cpp server can be configured as an OpenAI-compatible provider.

## 0.6 — Agent integration

- Add an agent runtime that consumes shell retrieval and filesystem services.
- Expose MCP tools/resources as an adapter over the same shell API.
- Add read-only default permissions, scoped write approvals, and audit records.
- Add agent session context and retrieval citations.

The Blood MCP core and stdio runner are already available as workspace dependencies. Expose the same shell search/index/preview/approved-mutation services through MCP rather than implementing a second filesystem or retrieval stack.

## 0.7 — BYOK model providers

- Add provider profiles with destination URL, model identifier, authentication method, and capability declarations.
- Support independent chat, embedding, reranking, and vision providers.
- Support OpenAI-compatible endpoints and local llama.cpp servers.
- Store secrets in Windows Credential Manager; never persist API keys in SQLite or plaintext config.
- Validate destinations and explicitly gate local/private network targets.

Windows Credential Manager still needs a narrow Blood adapter; the available `ui.desktop` credential provider is Darwin Keychain-specific. Do not store provider secrets in SQLite or config files.

## 0.8 — Desktop polish

- Native folder picker once the Blood Windows x64 dialog dependency is fixed or replaced by a narrow Blood Win32 adapter.
- Root management, filters, sorting, previews, tabs, and keyboard navigation.
- Shell startup/tray controls and clear service lifecycle reporting.
- Search-result context previews and knowledge/agent workspaces.

## Performance targets (not yet measured)

- Metadata search p95 below 20 ms for 100k indexed entries on the target Windows PC.
- Search remains responsive while indexing and model work run.
- No model runtime or API key is required for browsing and metadata search.
- Incremental changes update only affected records and grams.
