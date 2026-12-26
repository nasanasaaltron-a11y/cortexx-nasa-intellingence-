# Official MCP integrations and optional NVIDIA guidance

## Scope

Use only the official NASA POWER and Hugging Face services. **No custom CORTEX MCP server or custom tools were created or executed.** The scripts in `scripts/check_*_mcp.py` are bounded verification clients, not servers. They do not expose local files, SQL, shell commands, credentials, or background jobs.

The reviewed [project configuration](../config/mcp-project.toml) contains public URLs and explicit tool allowlists. An identical copy was installed in this project's `.codex/config.toml` after scoped permission escalation. No global configuration or legacy project was edited. A successful SDK handshake proves endpoint connectivity, not that the desktop client has reloaded this project configuration; confirm the client connection after reload.

## NASA POWER

Endpoint: [official POWER MCP](https://power.larc.nasa.gov/mcp/). [Official documentation](https://power.larc.nasa.gov/docs/services/super-intelligence/mcp/) describes public access. No key was supplied in verification. On 2026-12-26, the official SDK completed the handshake and listed 18 tools; the server identified itself as `NASA POWER MCP Server`, version `v1.1.9-beta`. A compact `get_parameter` call for T2M succeeded. This is metadata/protocol verification, not measurement ingestion or scientific validation.

The project allowlist enables eight tools: `get_daily_data`, `get_monthly_data`, `get_climatology_data`, `get_parameter`, `get_parameters`, `get_last_available`, `search_docs`, and `get_doc_summaries`. The observed file-writing helper `write_zarr_access` is explicitly disabled; all other unlisted tools are excluded. Tool annotations were inspected but are hints, not a replacement for authorization review.

Daily retrieval is **single-point**, not regional aggregation. Use explicit historical dates, approved variables, community and units; keep requests small and inspect returned metadata. A point value cannot be relabeled as a regional average. The observed daily schema does not expose a time-standard argument, so do not assume this MCP path satisfies the future application's explicit UTC contract. Verify returned convention and use the separately validated direct adapter when necessary. Missing sentinels must be interpreted from metadata, not treated as observations; freshness depends on source/product availability. No forecast or impact prediction is authorized.

For repeatable metadata-only verification:

```powershell
.\.venv\Scripts\python.exe scripts/check_nasa_mcp.py
```

The client uses a fixed official endpoint, a 20-second read timeout and a 35-second overall deadline. Public tool-list and metadata diagnostics are saved only under ignored `validation-output`. There is no periodic polling, automatic data ingestion, or credential discovery.

## Hugging Face

[Official MCP settings](https://huggingface.co/settings/mcp) provide account-specific client setup; the unauthenticated settings review redirected to login. However, the [official endpoint](https://huggingface.co/mcp) also documents a read-only `files` preset. An anonymous handshake with `bouquet=files&gradio=none` succeeded on 2026-12-26, identifying `co.huggingface/mcp` version `0.5.9`, with `hf_whoami` and `hf_fs` listed. No credentials were supplied.

Only `hf_fs` is allowlisted. The observed input schema permits `ls`, `cat`, `attach`, `stat`, `find`, and `search` over Hub resources; it does not expose write commands. `hf_whoami` is excluded. Community Spaces, Jobs, Sandboxes, repository creation/writes, inference, and training are not enabled. Public model metadata may inform candidate/license evaluation; reading a model card does not grant model weights or dataset training rights.

The bounded public-metadata client is:

```powershell
.\.venv\Scripts\python.exe scripts/check_huggingface_mcp.py
```

It lists the preset and checks public metadata using `hf_fs stat`; it downloads no weights and launches no compute. Account-specific/private or gated access remains unconfigured. If needed later, sign in through the official settings page, choose only required read permissions and client instructions, store authentication in the client's secure credential mechanism, and re-inspect the resulting tool list. Never paste a token into Git, a URL, chat, or logs. Do not request broad permissions to bypass a gated dataset license.

## Client setup and limits

Current [Codex MCP documentation](https://developers.openai.com/codex/mcp/) supports trusted-project `.codex/config.toml`, HTTP endpoints, enabled-tool allowlists, and tool timeouts. The template sets startup/tool timeouts to 30/45 seconds and approval behavior based on read-only annotations. It does not create an application rate limiter or enforce scientific argument bounds. The direct clients make one metadata call per run; future application gateways still need budgets, QA, caching, typed arguments, and provenance.

After project configuration is installed, reload/restart the relevant client and inspect its MCP connection status. Do not declare a desktop connection merely because a TOML file exists. Preserve the allowlist on future server upgrades; recheck tools/schema and reject newly exposed mutations. If a host cannot enforce the allowlist, keep that integration disabled there.

## NVIDIA Skills

The plugin directory inspection reported **NVIDIA Skills already installed and enabled** in this account. No installation or global change was performed. The local host skill list did not expose a dedicated NVIDIA training skill in this turn; directory installation status does not prove a particular skill has been loaded or executed.

The [official NVIDIA skills catalog](https://github.com/NVIDIA/skills) includes NeMo training/evaluation guidance. Use documentation-oriented guidance only when a later baseline evaluation justifies it; review the specific skill, source revision, license, dependencies and actions before use. No CUDA toolkit, GPU runtime, model weights, GPU rental, cloud job, or paid training was provisioned. A bundled plugin may include tools beyond guidance, so installation never authorizes their use. Optional training guidance is separate from read-only data access and from permission to train on data.

Actual verification outcomes and remaining reload/authentication/runtime limits are in [VALIDATION](VALIDATION.md).
