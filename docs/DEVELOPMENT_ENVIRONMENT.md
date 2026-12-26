# Development environment and implementation gate

## Verified workstation baseline

Checks were performed on 2026-12-26 in the new project directory. The directory was initially empty, a create/read/delete probe succeeded, and no ancestor Git repository or applicable local AGENTS.md was found. Git initialization and origin configuration required scoped permission escalation because `.git` is protected; both succeeded. There is no push or commit.

| Prerequisite | Observed version/state | Gate |
| --- | --- | --- |
| Git | 2.56.0.windows.3 | Pass: local repository and exact requested origin |
| Node.js | 24.22.1 | Pass: pinned in `.node-version` and package engines |
| npm | 11.19.1 | Pass: package-manager pin and generated lockfile |
| Python | 3.11.9 | Pass: `.python-version`; project `.venv` created and executed |
| Supabase CLI | 3.8.0 | Pass: pinned local npm dependency; version/help and migration-file generation executed |
| MCP Python SDK | 2.4.1 | Pass: local official client SDK; no custom server implementation |
| pglast | 8.9 | Pass: local SQL syntax parser, not database runtime |
| Docker / Podman | Not found on PATH | Blocked: disposable PostgreSQL execution |
| PostgreSQL `psql` | Not found on PATH | No native alternative verified |
| GPU / CUDA runtime | Not provisioned or required for foundations | Not a gate; no GPU purchase or training |

These are exact observed development pins, not claims to be the newest recommended runtime releases. `requirements-dev.lock` records installed transitive packages on Windows/Python 3.11.9, including platform-specific `pywin32`; use a separately reviewed platform lock on Linux/macOS. Dependencies are development-only. pglast's license must be considered before redistributing a bundled parser; it is not part of the planned product runtime. No application/frontend/model-training dependencies are installed.

## Reproducible setup

From the repository root on the recorded Windows runtime:

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements-dev.lock
.\.venv\Scripts\python.exe -m pip check
npm ci --ignore-scripts --no-audit --no-fund
$env:SUPABASE_TELEMETRY_DISABLED = '1'
npm run supabase:version
.\.venv\Scripts\python.exe scripts/validate_repo.py --sql
```

Network/package installation needs normal scoped authorization. Never use a global install or copy legacy credentials to resolve it. The original sandbox npm registry lookup failed DNS; an explicitly authorized network retry succeeded. npm lifecycle scripts were disabled. Supabase CLI may try to maintain telemetry state; set the shown process-local opt-out variable for subsequent use. No CLI login or project link is needed for these steps.

The lockfiles provide version reproducibility, not a completed supply-chain audit. Before application dependencies are selected, review package publisher, license and vulnerabilities and retain immutable installation hashes where supported. Do not blindly update the lock to fix unrelated warnings.

## Local database and Supabase separation

The [disposable database entry point](DATABASE.md#disposable-local-validation) requires a local Docker engine and an explicitly reviewed PostGIS image digest already present locally. Docker was not installed as part of this work because it is an OS-level prerequisite. No concrete image digest is claimed without resolving and inspecting it. Until the runtime gate passes, application schema behavior remains unverified beyond syntax and review.

The new hosted Supabase project in Mumbai is documented only as owner-reported infrastructure. Store its connection details in ignored local configuration or a secret manager when an authorized deployment needs them. Do not put an actual hosted reference, URL with credentials, or owner information into `.env.example`. No production or old 20X connection is configured. Generic PostgreSQL compatibility does not prove Supabase Auth/Storage policy correctness.

## Configuration and exclusions

`.env.example` has empty values. `.gitignore` covers `.env` variants, `.venv`, node modules, caches, local source assets, generated validation output, database dumps, and common key files. Verify ignored paths before staging. The committed MCP template contains only official public endpoints and scoped tools; the actual trusted-project configuration is handled separately in [MCP_INTEGRATIONS](MCP_INTEGRATIONS.md).

The chosen architecture requires Python scientific processing and a later TypeScript UI. Node is currently needed only for the pinned Supabase CLI. There is no reason to install GPU frameworks, a full frontend, multiple package managers, paid hosted dependencies, or global services during this gate. NVIDIA Skills is optional guidance, not a runtime prerequisite.

## Gate outcome

Documentation, local runtime pins, virtual environment, CLI and SQL syntax checks can be completed now. Database execution, hosted schema compatibility, tenant authorization, application entry points, model benchmarks, and deployments remain pending. [VALIDATION](VALIDATION.md) records actual commands/results and the official MCP status; do not label these downstream gates passed based on installed tooling alone.
