# Foundation validation record

Review date: 2026-12-26. This report separates executed checks from design targets. No application, model benchmark, production schema migration, or deployment is claimed.

## Executed checks

| Check | Result and evidence |
| --- | --- |
| Workspace identity/empty state | Exact requested directory confirmed; initially no files or ancestor Git repository |
| Write access | Temporary file created, read, and removed successfully |
| Git isolation | Initialized a new `main` repository after scoped permission escalation; exact supplied origin configured; no commit/push |
| Runtime/environment | Git 2.56.0.windows.3, Node 24.22.1, npm 11.19.1, Python 3.11.9 observed; project `.venv` created |
| Pinned dependencies | Local Supabase CLI 3.8.0 and npm lock; MCP client SDK 2.4.1, pglast 8.9 and Python transitive lock; `pip check` reported no broken requirements |
| CLI entry points | Help/version and local-only migration generation executed; no login/link/database command against hosted projects |
| SQL syntax | pglast parsed 64 migration statements and 10 test statements, including three PL/pgSQL bodies in each file; 25 application tables; no seed inserts in migration |
| PowerShell syntax | Disposable database script parsed without PowerShell syntax errors |
| Database entry point | Executed and correctly stopped with `BLOCKED: Docker is unavailable. No database was contacted.` |
| Git ignore | Verified `.env`, `.env.local`, `.venv`, node modules and generated MCP diagnostics are ignored |
| NASA official MCP | SDK handshake, 18-tool listing, server version `v1.1.9-beta`, and compact T2M parameter metadata call succeeded without credentials |
| Hugging Face official MCP | Anonymous files-only preset handshake, two-tool listing, server version `0.5.9`, and public Qwen3-8B metadata stat succeeded; no account/token supplied |
| NVIDIA Skills | Plugin directory reported installed and enabled; no install, training, GPU or cloud action performed |
| Project MCP settings | Installed credential-free `.codex/config.toml` after scoped permission escalation; TOML parsed, matched reviewed template, and retained eight NASA tools plus only `hf_fs` |
| Repository entry point | Passed document/local-link/catalog/environment/SQL checks; sixteen core Markdown documents plus this validation report |

Run the offline repository check from the real entry point:

```powershell
.\.venv\Scripts\python.exe scripts/validate_repo.py --sql
```

It checks sixteen substantial core documents, local Markdown paths/heading links, 19 source entries, 20 capability mappings, empty environment values, basic sensitive-content patterns, no seed inserts, and SQL syntax. It does not claim to execute database policies or verify every external URL. The dependency-free variant is `python scripts/validate_repo.py`.

## Source and external-link review

Official pages were reviewed for POWER, NWS, NOAA CDO, USGS water and earthquake APIs, Sentinel-2, Copernicus DEM, IMERG, SMAP, FIRMS, Sentinel-5P, Sea Ice Index, NOAA solar wind, CDAWeb, PDS, HEASARC, and GISTEMP. Eighteen of the 19 source entries have readable documentation evidence. NASA Ocean Color documentation could not be read through the review tool and remains explicitly blocked/unverified. This is not a finding that the upstream service is down.

The current USGS OGC documentation was used after a prior blog URL failed. Sentinel and solar-wind page redirects were resolved to official destinations. NASA POWER MCP documentation was readable on a later linked retry after an initial direct-open failure. Publisher model cards for Qwen3-8B, Gemma 3 12B IT, and Llama 3.3 70B Instruct were reviewed as candidates; no models were downloaded or benchmarked.

Supabase changelog, PostGIS, RLS and local-development documentation were reviewed. The observed breaking change concerning the `http` extension is not applicable: this schema does not install it. PostGIS uses the dedicated `extensions` schema. Newer platform features are not assumed available on the uninspected hosted project.

Links in the source catalog include discovery roots as well as documentation pages. Not every downstream data route, license page, product handbook, download, or auth flow has been tested. Reading documentation and parameter/model metadata is not measurement ingestion, license clearance, or scientific validation. Source catalog admission flags remain false accordingly.

## Remaining verification gaps

- Docker/Podman and `psql` were not found on PATH. PostgreSQL/PostGIS migration execution, constraint/trigger behavior, RLS runtime tests and restore remain blocked. No image digest was invented and no OS-level container runtime installed.
- Runtime tenant policies and Supabase Auth/Storage integration are intentionally not implemented. The schema denies application access by default.
- The new Mumbai Supabase project's health is owner-reported; it was not connected to or changed. Legacy 20X was not inspected or modified.
- Trusted-project MCP settings require a client reload and connection-status check before claiming desktop-session activation. The SDK connections are verified independently. Account-specific Hugging Face private/gated access is unconfigured.
- Full secret-scanner, license/vulnerability audit, deterministic scientific fixtures, application tests, accessibility review, model evaluations and deployment gates remain future work. Basic regex checks do not replace a secret audit.
- No scientific observation payloads, training datasets, generated terrain, forecasts, impact predictions, or custom MCP server were created.

## Reproducibility artifacts and publication state

The migration and database tests are committed-file candidates under `supabase/migrations` and `tests`; version pins/lockfiles and check scripts are in the project root and `scripts`. Public MCP diagnostics from actual runs remain under ignored `validation-output`. The source planning catalog is under `catalog`. All application data tables remain unseeded in SQL; no database has been provisioned by this local work.

There are 34 reviewable project files excluding Git internals, installed dependencies and ignored generated diagnostics: 17 Markdown files, two SQL files, four validation-client/scripts, one source catalog, two TOML configurations, two package manifests/locks, two Python dependency manifests/locks, two runtime pins, `.env.example`, and `.gitignore`. All remain uncommitted for review.

No public push, deployment, production migration, paid operation, message to third parties, or legacy credential/source copy occurred. Public-content review is still required before staging/commit/push. See [TASKS](../TASKS.md) for human review and subsequent acceptance gates.
