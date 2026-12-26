# CORTEXX Earth & Space Intelligence

A proposed conversational workspace for asking reproducible questions about Earth and space observations. A question, map, time range, scientific calculation, and supporting evidence should stay together in one conversation.

**Status: foundations, local tooling, and empty schema only.** No application, deployed service, trained model, ingested observations, or validated scientific capability exists in this repository yet. Official MCP metadata connections have been tested; no custom MCP server exists. The source catalog records documentation review, not successful data ingestion.

This is an independent project. It is **not affiliated with, endorsed by, or operated by NASA, NOAA, ESA, USGS, or their partners**. Agency names identify data sources, not sponsorship. Agency insignia are not project branding.

## Problem and audience

Students, researchers, environmental analysts, and public-interest teams must currently reconcile different spatial grids, units, observation times, quality flags, and source licenses before they can compare datasets. A fluent chatbot alone does not solve that problem: it can confidently combine incompatible measurements.

CORTEXX will connect a provider-neutral language model to a small, auditable scientific software stack. Deterministic tools retrieve and calculate; the model helps interpret questions and explain results with traceable citations. Missing evidence must produce an explicit limitation or abstention.

## Scope

Twenty capabilities share one source registry, geospatial model, tool protocol, evaluation process, and conversational interface. See the [capability matrix](docs/DATA_SOURCES.md) and [machine-readable catalog](catalog/sources.json). They are not twenty separate products.

The first prototype concerns a bounded US region: historical regional weather and heat, precipitation context, river observations, and passive satellite context when validated data are available. The proposed pilot is the lower Colorado River region; final boundaries and dates require a recorded product decision. NASA POWER is a gridded contextual source, not a street-level thermometer or a substitute for a station.

Scope excludes targeting, impact prediction, emergency dispatch, autonomous spacecraft or equipment control, and individualized medical decisions. Space Life Science is restricted to benign equipment telemetry, such as temperature, power, and uptime; no human biological data or biological experimentation. Observation of existing public data does not imply sensor tasking.

## Architecture in brief

- React/TypeScript web interface, accessible 2D maps first; evidence-backed 3D terrain later.
- Python API and scientific worker, typed requests, source allowlists, bounded tool execution, and versioned algorithms.
- PostgreSQL/PostGIS for relational metadata and spatial references; immutable object assets for larger files. A future isolated Supabase project may supply managed Postgres/Auth/Storage, but is not required for local schema work.
- Provider-neutral model adapter; retrieval over reviewed documentation; scientific answers grounded in tool output, never model memory alone.

These application components are design choices, not installed application dependencies. Foundation tooling has pinned versions and lockfiles in the [development environment](docs/DEVELOPMENT_ENVIRONMENT.md). See [architecture](docs/ARCHITECTURE.md), [database](docs/DATABASE.md), [model strategy](docs/MODEL_STRATEGY.md), and [security](docs/SECURITY.md).

## Local setup and review

Python 3.11 or later runs the dependency-free repository checks:

```powershell
python scripts/validate_repo.py
```

For schema validation, follow [the disposable local procedure](docs/DATABASE.md#disposable-local-validation). It requires a local Docker engine and a reviewed PostGIS image. It must never use a remote connection string or a legacy project. There is no production migration command in this repository.

`.env.example` contains empty configuration names only. Copy it to an ignored `.env` only when implementing the application; no values are needed to review these documents. Do not copy credentials, private source, datasets, or configuration from CORTEX NASA 20X. Its folders, branches, databases, and deployed services remain separate.

The intended public repository is [cortexx-nasa-intellingence-](https://github.com/nasanasaaltron-a11y/cortexx-nasa-intellingence-). Local folder spelling intentionally differs from the supplied repository spelling. Nothing should be pushed until these documents and a public-content review are approved. No code license has been selected; public visibility alone does not grant a software license. Data licenses are evaluated separately per product.

## Phased delivery

1. Review these foundations, source evidence, and local schema checks.
2. Validate a bounded POWER and USGS ingestion slice with immutable provenance.
3. Deliver one regional conversation workflow with 2D map, chart, units, quality, and citations.
4. Pass scientific, privacy, authorization, reliability, and cost gates before a limited pilot.
5. Add domains and true elevation-backed 3D only after individual evidence gates; consider fine-tuning only after baseline evaluation.

Detailed deliverables and gates are in [ROADMAP](docs/ROADMAP.md); actionable ownership is in [TASKS](TASKS.md). [VALIDATION](docs/VALIDATION.md) distinguishes checks actually executed from work still pending.

## Document map

The sixteen core documents comprise this README, TASKS, and fourteen dedicated specifications. Start with [product requirements](docs/PRODUCT_REQUIREMENTS.md), then [frontend](docs/FRONTEND.md), [backend](docs/BACKEND.md), [API contracts](docs/API_CONTRACTS.md), [evaluation](docs/EVALUATION.md), [deployment/operations](docs/DEPLOYMENT_OPERATIONS.md), [development environment](docs/DEVELOPMENT_ENVIRONMENT.md), and [official MCP integrations](docs/MCP_INTEGRATIONS.md), alongside the architecture, source, database, model, security and roadmap documents linked above. VALIDATION is an additional execution report.
