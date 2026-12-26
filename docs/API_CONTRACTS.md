# API and tool contracts

## Status and versioning

This is a contract specification, not a running API or custom MCP server. No custom MCP server will be built. Official integrations are described separately in [MCP_INTEGRATIONS](MCP_INTEGRATIONS.md). The eventual application API uses `/v1`, strict JSON validation, generated OpenAPI, and an explicit schema version in persisted evidence. Breaking field/meaning changes require a new major contract and migration; additive optional fields still require compatibility tests.

## Shared types and invariants

Use the [architecture type definitions](ARCHITECTURE.md#typed-contracts) as the baseline. UUIDs identify stored records. Times are RFC 3339 with offset and normalized UTC; date-only source intervals retain their time standard separately. Interval convention is start-inclusive, end-exclusive. Do not convert source local solar time into civil local time. Geographic coordinates use longitude then latitude, EPSG:4326; boxes crossing the antimeridian are split into explicit parts. Units reference controlled unit records and variable definitions; unitless values still specify dimensionless semantics.

Requests require finite coordinates, valid ordered intervals, approved variable IDs, source coverage, bounded output size, and an allowed aggregation. Unknown fields, invalid enum values, NaN/Infinity, unsupported units, and arbitrary URLs are rejected. Scientific uncertainty is nullable with an explicit reason; do not substitute model confidence.

## Intended endpoints

| Method/path | Input / result | Authorization and semantics |
| --- | --- | --- |
| `GET /v1/capabilities` | Reviewed capability metadata and readiness | Public metadata only; no credentials or private configuration |
| `GET /v1/sources` | Filtered product definitions, coverage and validation states | Public registry subset; no credential-bearing URLs |
| `POST /v1/conversations` | Title and initial context → ID | Authenticated member with analyst capability |
| `POST /v1/conversations/{id}/messages` | User text and validated query context → job/request ID | Organization membership, ownership rules and budget checked |
| `GET /v1/requests/{id}/events` | Ordered progress/answer events | Authorized SSE stream; resume with event cursor |
| `POST /v1/requests/{id}/cancel` | Cancellation intent → current state | Request owner or authorized organization admin; idempotent |
| `GET /v1/analyses/{id}` | Versioned result/evidence | Tenant-scoped read; never raw secret-bearing tool arguments |
| `POST /v1/analyses/{id}/exports` | Allowed format → expiring authorized export | Rights checked; bounded file size and lifetime |
| `GET /health/live`, `GET /health/ready` | Minimal health status | No configuration/secret disclosure; readiness checks schema version |

These routes are proposed interfaces. Unit/provenance checks are enforced on API output as well as input. A successful HTTP response may contain a scientifically partial result; transport success is not evidence completeness.

## Evidence and error envelopes

An evidence record contains asset ID/hash, source/product version, observation IDs or precise selector, canonical public source URL, retrieval UTC, observation interval, unit/QA definitions, and transformation version. Each answer claim references evidence IDs. Private object URLs are issued separately after authorization and never stored as public citations. Unknown source publication time stays null.

Errors have `code`, safe `message`, `request_id`, `retryable`, and optional field-level validation details. Stable codes include `invalid_request`, `unauthorized`, `forbidden`, `not_found`, `unsupported_coverage`, `source_unavailable`, `source_rate_limited`, `source_schema_changed`, `qa_rejected`, `budget_exceeded`, `cancelled`, and `internal_error`. Use HTTP 400/422 for invalid input, 401/403 for identity/permission, 404 without leaking other-tenant existence, 409 for idempotency conflict, 429 for quota, and 503 for unavailable dependencies. No raw provider bodies, stack traces, tokens, or SQL in user errors.

Stream events have `request_id`, monotonically increasing `sequence`, `event_type`, timestamp, and typed payload. Types include accepted, progress, evidence, answer_delta, completed, cancelled, and failed. Completion includes final supported/partial/abstained status. Duplicate/resumed events cannot trigger duplicate tools. A disconnect does not automatically cancel a job; explicit cancellation does.

## Tool contracts

Tools are internal application functions, not custom MCP tools. `get_power_daily` accepts one validated point, historical interval, approved variables/community and explicit UTC. It returns original metadata and typed daily records, including null/missing reasons. Regional aggregation requires a separate validated method; a point API call cannot represent an entire region. `get_water_series` accepts admitted station/time-series IDs and a bounded interval. `summarize_series` accepts existing observation IDs and a named versioned method, never arbitrary code. `lookup_methodology` returns reviewed text sections with versions.

Each tool declares input/output JSON Schema, allowed capabilities, identity context, network destinations, maximum time/bytes/cost, cache semantics, failure codes, and whether a result can be partial. The gateway supplies organization identity; client/model arguments cannot override it. An LLM tool proposal is not an authorized execution. Tool execution records reference the conversation and immutable result provenance.

## Idempotency and concurrency

Mutation requests accept an idempotency key scoped to actor, organization, endpoint, and canonical request hash. Reuse with a different body returns conflict. Retain key/result mapping for a documented window; proposed initial window is 24 hours. Retry and stream reconnection do not create duplicate ingestion or billing. Database constraints back uniqueness; a cache alone is insufficient. Source fetch keys additionally include version, units/time conventions, and method/adapter version.

Membership changes and cancellation race conditions are tested at commit time. Use optimistic version checks for mutable administrative records. Never make clients responsible for maintaining tenant isolation.
