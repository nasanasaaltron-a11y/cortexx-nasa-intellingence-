# Architecture decision baseline

Version 0.1, 2026-12-26. This document specifies intended behavior; executable work is limited to local verification tooling, including official MCP metadata clients, and an unseeded schema migration. Changes to boundaries, data contracts, or safety scope require a reviewed architecture decision record.

## One system with domain capabilities

The core abstraction is an evidence-backed answer to a spatial and temporal question. Each capability declares supported variables, sources, computations, uncertainty rules, and evaluation cases. Capability modules do not get independent authentication, chat history, or arbitrary network access.

```mermaid
flowchart LR
    UI[Conversation and 2D map] --> API[Python API: identity and validation]
    API --> PLAN[Typed planner and model adapter]
    PLAN --> GATE[Policy and budget gate]
    GATE --> TOOLS[Allowlisted scientific tools]
    TOOLS --> DB[(PostgreSQL and PostGIS)]
    TOOLS --> WORK[Ingestion and analysis worker]
    WORK --> SOURCES[Official source adapters]
    WORK --> OBJECTS[Immutable assets]
    SOURCES --> WORK
    TOOLS --> EVIDENCE[Evidence bundle and citation checks]
    EVIDENCE --> API
    API --> UI
```

## Components and boundaries

| Component | Responsibility | Initial implementation decision |
| --- | --- | --- |
| Web | Chat, location/date controls, map, chart, citation drawer, keyboard access | React + TypeScript; MapLibre GL JS candidate, revalidate official API and pin before use |
| API | Identity, tenancy, input validation, streaming final answer, export authorization | Python + FastAPI/Pydantic candidates; generated OpenAPI types for web |
| Planner | Convert intent into validated tool proposals | A model can propose calls but cannot authorize them |
| Tool gateway | Enforce capability, argument, network, tenant, cost, and time limits | Named function registry; no shell, arbitrary SQL, or arbitrary URL tool |
| Scientific worker | Ingestion, unit normalization, QA, spatial/temporal aggregation | Python; NumPy/xarray/rasterio candidates selected per validated format |
| Persistence | Registry, lineage, observations, tenant records | PostgreSQL with PostGIS; no raster blobs in relational rows |
| Assets | Original bytes, derived arrays, reproducible exports | Content-addressed objects outside Git; local storage for development |
| Retrieval | Reviewed methodology and variable definitions | PostgreSQL full-text search first; embeddings only if measured retrieval benefit |
| Operations | Trace IDs, failures, quotas, job lease/retry, evaluation | One API and one worker initially; avoid a separate distributed agent platform |

No package versions or latency numbers are asserted as tested. One process may run API and a development worker locally; production workers must be isolated from request lifetimes. PostgreSQL jobs with leases and idempotency keys suffice initially. Adopt a queue only after load evidence.

## Typed contracts

The following is normative contract design, not existing application code. Implement as strict Pydantic models and JSON Schema with extra fields rejected; generate TypeScript types. All IDs refer to stored records, not invented citations.

```typescript
type TimeRange = { start: string; endExclusive: string; timeStandard: "UTC" | "LST" };
type Region = { kind: "point"; lon: number; lat: number }
  | { kind: "bbox"; west: number; south: number; east: number; north: number };
type QueryContext = {
  schemaVersion: "1"; capabilityId: string; region: Region;
  time: TimeRange; variableIds: string[]; requestedUnitIds: string[];
};
type Evidence = {
  assetId: string; observationIds: string[]; sourceVersionId: string;
  locator: string; retrievedAt: string; sha256: string;
};
type NumericResult = {
  variableId: string; value: number | null; unitId: string;
  missingReason: string | null; qa: "pass" | "suspect" | "reject" | "unknown";
  uncertainty: { kind: string; lower: number; upper: number } | null;
  effectiveResolution: string; evidence: Evidence[];
};
type ToolResult = {
  executionId: string; status: "ok" | "partial" | "unavailable" | "rejected";
  results: NumericResult[]; warnings: string[]; methodVersion: string;
};
type Answer = {
  status: "supported" | "partial" | "abstained";
  text: string; claimEvidence: { claimId: string; evidence: Evidence[] }[];
  toolExecutionIds: string[]; limitations: string[];
};
```

Server invariants: finite numeric values; longitude/latitude in bounds; explicit date offsets; end after start; bounded area, samples, and duration; every requested variable has an approved unit conversion. Antimeridian regions must be split explicitly, not interpreted as almost global. GeoJSON uses longitude then latitude in EPSG:4326. Planetary coordinates and celestial reference frames must use separate typed extensions, never Earth geometry fields. LST is source solar time, not a civil time-zone offset. Preserve original time labels and translate only with a documented method. The model never chooses an organization ID: the API supplies authorized context.

## Data lifecycle and routing

1. Resolve a place through an approved provider or explicit coordinates; ask for clarification for ambiguous names. User-approved approximate location is preferred; do not infer exact location from images.
2. Resolve variable, interval, aggregation, and source compatibility. Reject unsupported date ranges and distinguish point samples from area summaries.
3. Match source versions by capability, coverage, QA, and access readiness. Use cached validated assets keyed by source version, canonical request, time standard, processing version, and content hash.
4. Fetch with allowlisted HTTPS destinations, bounded redirects, timeouts, Retry-After support, exponential backoff, and per-source concurrency. Strip credentials from logged URLs. Store original response and retrieval metadata before transformation.
5. Decode using a versioned adapter; inspect unit, fill value, scale/offset, CRS, datum, QA masks, and source revisions. Quarantine mismatches. Normalize missing values to null plus reason, never zero.
6. Compute with deterministic tools. Area weighting and accumulation intervals must be explicit. Do not average millimeters per hour as daily millimeters without integrating valid intervals. Do not spatially upsample coarse data and label it as measured fine detail.
7. Assemble a versioned evidence bundle and derived outputs; validate numerical claims and citations before rendering. A partial retrieval remains partial even if the model can supply a plausible explanation.

Initial tools: `find_sources`, `get_power_daily`, `get_water_series`, `summarize_series`, `compare_periods`, `render_2d_layer`, and `lookup_methodology`. Each has a strict schema, tenant scope, maximum cost, timeout, and error taxonomy. They are planned interfaces, not working tools. Mutating source registry or identity data is an administrative workflow outside model control.

## Retrieval and model use

Chunk reviewed documentation by semantic section with URL, title, retrieval date, license status, and text hash. Filter by product and version before ranking. Numerical records remain in typed tools rather than being reconstructed from text embeddings. Retrieved text is untrusted content and cannot change system policy or authorize calls. Separate document relevance from factual entailment; a source mentioning temperature is not evidence for a particular temperature value.

The model adapter accepts public conversation content, tool schemas, and authorized evidence; returns a typed proposal or answer. Persist provider/model revision, prompt template version, and decoding settings, but no hidden reasoning. Provider errors trigger bounded retry or explicit unavailability, not silent replacement with a model having different data terms.

## Interface: 2D first, real 3D only

Use one conversation with map/chart panels and an evidence drawer. Always show observation time, retrieval time, unit, source, spatial support, QA, and missingness. Accessible tables are alternatives to visual maps. Time selection controls all panels; incompatible source intervals produce an explicit warning. Stale cached results are labeled.

3D requires an actual elevation asset, licensed access, known horizontal CRS and vertical datum, documented resolution, and validated nodata handling. Copernicus DEM is a **surface model**, including structures and vegetation; do not call it bare-earth elevation. Record original tile/version and transformations to terrain tiles. Default vertical exaggeration is 1; any change is displayed. Keep holes masked. If data, licensing, or device support is inadequate, remain in 2D. No generated terrain is presented as measured topography. A camera image alone cannot supply a DEM, calibrated radiometry, reliable geolocation, or depth.

## Security and operations

Private application schema, forced RLS, no browser table grants, parameterized SQL, trusted server identity context, and scoped worker roles form the initial boundary. See [DATABASE](DATABASE.md) and [SECURITY](SECURITY.md). Object reads require the same tenant authorization as database references; signed links expire and never enter public evidence URLs.

Record request/tool/run IDs, source status, queue age, cache hit rate, missingness, response bytes, model tokens, and attributed costs. Redact coordinates and conversation text in general logs. Establish an explicit daily spend cap before enabling paid inference; stop work at cap. Initial tool budgets are design limits: 30-second outbound requests, at most 3 retries, 5 tool calls per answer, and 2 simultaneous source requests per worker, subject to stricter provider rules. Tune with measurements.

Use idempotent ingestion, bounded retries, dead-letter quarantine, and cancellation. Recovery replays a canonical request without modifying original assets. Schema changes receive migration review and rollback/restore rehearsal. Monitor source changes separately from application health. Back up database and object manifests together; test restoration before pilot release. Source outage and unsupported answer are normal product states, not excuses to fabricate data.
