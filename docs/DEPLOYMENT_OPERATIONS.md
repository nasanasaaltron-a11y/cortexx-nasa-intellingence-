# Deployment and operations

## Current boundary and environments

This repository contains foundations and local tooling only. No application/backend deployment, production migration, Vercel setup, or public push is authorized now. The project owner reports the new Supabase project CORTEX NASA Intelligence in Mumbai is ACTIVE_HEALTHY; this report is not an independently executed backend health test. The paused legacy 20X project must remain untouched.

| Environment | Purpose | Data and credentials |
| --- | --- | --- |
| Local | Documentation checks, disposable schema testing, later adapter/application development | No production credentials; tiny licensed public fixtures; isolated local storage |
| Staging | Future integrated Auth/Storage/API/worker and acceptance testing | Explicit isolated target; test identities; separate secrets/budgets; no legacy data |
| Production | Future approved service after all gates | Separate approved credentials, policies, monitoring, backup and retention |

Do not assume the newly created hosted project is safe to mutate merely because it is new. Assign its staging/production role and inspect its exact settings only in the later approved deployment step. Configure region/data residency, plan costs and access roles explicitly. Runtime version compatibility with the local schema must be measured.

## Deployment sequence

1. Review foundations; complete the [environment gate](DEVELOPMENT_ENVIRONMENT.md) and local database execution.
2. Implement and test a bounded data slice and actual backend API/worker entry point. Add runtime grants/RLS and Auth/Storage policies in reviewed migrations.
3. Select Python API/worker hosting with resource limits and an approved cost estimate. Supabase supplies managed backend services; long-running Python science jobs require a separate runtime.
4. Produce a concrete hosted migration/deployment plan with target, diff, tested artifact versions, backup/restore plan, secrets inventory, and rollback. Obtain approval before applying it.
5. Deploy backend staging; test health/readiness, schema, Auth, object authorization, jobs, citations, cancellation, and failures through the real API. Run Supabase advisors with the current documented CLI or tool interface.
6. Only after backend gates, implement/configure Vercel frontend preview and test actual integration, accessibility and secret exposure. Production launch is a separate release gate.

No deploy command is included here that can accidentally operate on a linked legacy project. Discover current CLI commands with `--help`; do not copy historical command syntax into production automation.

## Configuration and secrets

Use `.env.example` names and a local ignored `.env` only when required. Hosted secrets belong in the selected provider's secret manager with minimal scope. Browser-exposed variables are explicitly allowlisted; never expose database passwords, model API keys, Supabase secret/service credentials, or dataset access tokens. A publishable key is not authorization by itself: RLS and membership rules must still hold.

Track configuration schema/version and non-sensitive deployment manifest, not secret values. Separate model-provider credentials from source credentials and application identity. Rotate by staged overlap where supported; prove revoked credentials no longer work. Do not log environment dumps or credential-bearing source URLs.

## CI and release evidence

Planned CI: repository/catalog/link checks, pinned dependency installation, SQL parser, disposable PostgreSQL/PostGIS migration tests, typed application/unit tests, fixture-based adapter tests, secret/dependency/license scan, security/RLS tests, and affected evaluation regressions. Live external-source checks are scheduled/opt-in and bounded; they do not run with broad tokens on untrusted pull requests.

A release manifest records commit, build hash, schema migration set, runtime/library pins, source/product versions, model/prompt versions, evaluation suite/results, artifact digests, operator and approval. Build once and promote the same artifact. Never claim passing tests from a source-only inspection. No CI workflow is installed until executable application checks and the image pin are selected.

## Health, telemetry, and admin

Liveness answers whether a process runs; readiness checks required schema/dependencies. Source freshness/availability is reported separately, with last good observation/retrieval times and QA rejection counts. Watch queue age, lease expiry, failure/retry rates, latency, database/pool saturation, storage growth, object authorization failures, provider quotas, model tokens, and cost per supported answer.

Owner/admin screens expose authorized organization usage, jobs, roles and retention. Platform operations can disable a source/provider and enforce spend caps. Scientific source admission remains a reviewer workflow. Log IDs and coarse statuses, not private messages, exact locations or credentials. Alert thresholds and on-call ownership must be chosen before production; no alert channel is configured here.

## Rollback, backup, and retention

Use expand/contract migrations when changing live contracts. A destructive reverse migration is not a reliable rollback. Revert application artifacts when schema is backward compatible; otherwise restore a tested backup to an isolated target, reconcile object manifests, verify integrity, and approve cutover. Keep the previous model/prompt/source-adapter versions available for regression diagnosis. Quarantine erroneous analyses and label previously published results rather than silently changing evidence.

Before pilot, prove restore of database plus referenced objects, test user/session revocation and deletion propagation, and measure restore time/data loss. Proposed pilot targets are a 24-hour recovery point and 4-hour recovery time, subject to budget and demonstrated restore tests; they are not promises or measured results. Backup features/retention depend on the selected Supabase plan and must be verified before relying on them.

## Cost control

Begin with local development, bounded date/area/variable queries, small fixture assets, caching, and one API/worker. Set hard per-request/time/byte/model-token budgets and daily spend caps before paid services. Track storage, egress, database compute, hosting, inference and observability separately. Reject work at cap rather than silently switching a provider. No GPU purchase, training job, paid model experiment, or scale-out is authorized by this roadmap.
