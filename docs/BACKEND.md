# Backend service design

## Runtime boundary

The backend is a Python API plus a scientific worker, with PostgreSQL/PostGIS and object storage. The newly provisioned **CORTEX NASA Intelligence** Supabase project in Mumbai is reported by the project owner as ACTIVE_HEALTHY; that is infrastructure context, not verification of schema, adapters, policies, or deployment in this task. It is separate from the paused 20X project. No hosted connection, migration, or deployment is part of this foundation work.

Supabase is intended to provide managed PostgreSQL, Auth, and Storage. It does not host arbitrary long-running Python workers. Start the scientific API/worker locally; choose an isolated container host and budget before hosted backend deployment. Vercel is reserved for the frontend later. Do not hide an unresolved Python-hosting decision inside an Edge Function.

## Service responsibilities

- API verifies identity, resolves organization membership, validates typed input, enforces quotas, persists conversation/job intent, and returns bounded progress events.
- Worker fetches official products, validates metadata/QA, stores immutable assets, normalizes observations, runs scientific methods, and emits evidence bundles.
- PostgreSQL records authoritative state and lineage. Object storage holds raw/derived assets with matching access controls.
- Supabase Edge Functions, if adopted, handle short authenticated webhooks or lightweight orchestration only. Scientific raster processing and long inference calls stay in workers.
- Model and source adapters isolate provider-specific requests and errors behind the contracts in [API_CONTRACTS](API_CONTRACTS.md).

Use direct server database access through a dedicated least-privilege role and suitable connection pooling. Do not use a Supabase secret/service key for routine user requests. Auth identity and database role are separate. The initial migration deliberately has no runtime grants/policies; a tested authorization migration is required before enabling any app endpoint.

## Ingestion and jobs

Register source/product version, permitted regions/variables, rights, quotas, and validation state before fetching. Canonicalize source parameters and hash them with adapter/version context to form an idempotency key. Persist job state and acquire a lease atomically. One worker owns a lease at a time; heartbeat and lease expiry permit recovery. Retried jobs reuse existing verified assets rather than duplicating them.

Initial job state machine: queued → running → succeeded/partial/failed/cancelled. Retryable failures include bounded transient network errors and rate limits. Permanent failures include unsupported unit, rights restriction, invalid product version, malformed schema, and rejected QA. Respect Retry-After and exponential backoff with jitter; apply the stricter provider or application limit. Poisoned responses go to quarantine with minimized diagnostic metadata. The current schema includes ingestion runs but not a full queue implementation; lease and scheduler tables belong to the implementation phase.

Cancellation prevents new fetches and analyses, marks intent durably, and acknowledges completed work separately. Source APIs are read-only: cancellation cannot undo an already completed request. Stale workers must verify lease ownership before committing outputs.

## Provider adapters and cache

Source adapters expose metadata discovery, bounded retrieval, decode, QA, and normalization. They never silently switch products or source versions. Retain returned units and support intervals before normalization. Reject unexpected field names, changed fill values, invalid CRS/datum, impossible coordinate bounds, and unresolved license state. Domain-specific plausibility checks supplement, not replace, source flags.

Cache keys include product/version, canonical query, time standard, variable definitions, QA rules, transformation version, and tenant scope for private outputs. Raw assets are immutable; a changing source generates a new asset/version. Invalidate derived results when input or method changes. Cache a missing result only with a short explicit policy, not forever. Retrieval documents use text/version hashes and cannot contaminate numerical caches.

Staleness is source-specific, based on expected publication and observed timestamp; it is not merely time since API fetch. Return `partial` when coverage is incomplete and `unavailable` when no admissible evidence exists. Null values retain reasons and never become zero. A response from cache is labeled with source and retrieval ages.

## Operational and security requirements

Outbound network is restricted to reviewed source/provider destinations with bounded redirects and SSRF controls. SQL is parameterized. Tools are capability-scoped and cannot execute shell or arbitrary query text. Tenant checks apply before retrieval and after joins; no organization ID supplied by the model is trusted.

Expose future `/health/live` for process liveness and `/health/ready` for required local dependencies/schema compatibility, without secrets. Source freshness is a separate readiness panel; an upstream outage must not trigger endless process restarts. Collect job latency, queue age, retries, source/QA failures, missingness, cache efficiency, database saturation, model usage, and cost. Redact private content.

Test adapters against licensed, versioned small fixtures and separately recorded opt-in live requests. Test schema constraints/RLS in a disposable database before any hosted migration. Then validate the actual API entry point, authentication, worker recovery, backup restore, and source output. See [deployment sequence](DEPLOYMENT_OPERATIONS.md) and [evaluation](EVALUATION.md).
