# Agent and provider API foundations

This document describes the shell contracts introduced for future MCP and BYOK
integration. These are library foundations only. The running shell does not yet
mount an MCP transport, dispatch these tools, persist provider profiles, or call
model endpoints.

## MCP tool catalog

`explorer_shell.agent_tool_catalog()` returns the stable MCP tool definitions.
It uses the Blood 0.0.26 `mcp` package's validated `mcp.Tool` and `mcp.Schema`
types. The catalog currently contains:

| Tool | Input | Intended result |
|---|---|---|
| `roots_list` | Empty object | Explicitly registered roots and their scan state |
| `status_get` | Empty object | Shell health and root indexing status |
| `search` | `query`, optional `limit` | Filename and path matches |
| `content_search` | `query`, optional `limit` | FTS content snippets with source ranges |
| `content_read` | `path`, optional `start_byte` and `max_bytes` | A bounded text range from an admitted file |

All five definitions carry read-only annotations. The input schemas reject
unknown fields and bound result limits and content reads. The catalog does not
implement handlers: an MCP adapter must map each call to the existing shell
service functions and return structured results using the same contracts as the
HTTP API. Every path read must pass through the shell's root containment and
permission checks before filesystem access.

## MCP session wiring

The shell package already depends on `mcp` and `mcp.stdio`. A future stdio entry
point can construct `mcp.Catalog.new(tools: agent_tool_catalog()?)`, create an
`mcp.Session` with the server name/version, and drive it with
`mcp.stdio.Runner`. Handle `mcp.Event.CallTool` by decoding the named tool's
typed input, dispatching to the same shell service used by HTTP, then replying
with `Session.reply_tool`. Keep protocol framing and negotiation in `mcp.Session`
and `mcp.stdio.Runner`; do not implement a second JSON-RPC parser.

Before exposing this adapter to other processes, add API authentication,
per-agent scopes, root containment checks, request audit records, and explicit
read/write policy enforcement. The present tool catalog is read-only, and the
future adapter must preserve that boundary.

## OpenAI-compatible provider contract

`Provider.Profile.new(name, base_url, model)` validates a provider profile and
`Provider.Profile.chat_url()` resolves its `/chat/completions` endpoint. A profile
contains only non-secret metadata. HTTPS is required for remote endpoints;
cleartext HTTP is accepted only for `localhost`, `127.0.0.1`, or `::1`, which
covers a local llama.cpp server. Base URLs cannot contain query strings or
fragments.

`Provider.ChatMessage` is the shared role/content message shape.
`Provider.chat_request(profile, key, messages)` constructs a JSON POST request
with the configured model and applies the supplied `Provider.ApiKey` as a bearer
header. The API key type has a private field and deliberately has no `Show`,
`Json`, or `Eq` implementation. The key is wiped from the temporary key value
after request construction. The returned HTTP request necessarily carries the
Authorization header until it is consumed by the HTTP client, so callers must
send it directly and must never log or serialize request headers.

Use the Blood HTTP client's `http.Client.execute` with `http.ClientFetch` for
the transport. `ClientFetchConfig` fails closed by default: HTTPS is allowed,
cleartext HTTP is disabled, and private IPs are blocked. Enabling local llama.cpp
requires an explicit, narrowly scoped transport configuration for HTTP and
loopback/private addresses. Do not enable those flags for arbitrary remote
destinations. Remote profile URL validation alone does not replace outbound
destination validation at the transport boundary.

Credential retrieval is intentionally an integration seam. The app must obtain
the key from Windows Credential Manager (or another approved OS credential
store) and pass it in memory to `Provider.ApiKey.new`. Do not add secrets to
SQLite, config files, profile structs, diagnostic output, or MCP responses.
Windows Credential Manager access, secret rotation, model response decoding,
streaming, retries, and provider health checks remain future work.

## HTTP API relationship

The current HTTP API exposes `/api/v1/health`, `/api/v1/list`, `/api/v1/search`,
and `/api/v1/index`. The MCP catalog names the broader target operations; root
listing/status and content search/read still need explicit shell service
functions and versioned HTTP routes. MCP handlers should call those shared
functions directly rather than make loopback HTTP calls back into the same
process.
