# Task ledger and responsibilities

Checked items require on-disk or executed evidence. Current results are recorded in [VALIDATION](docs/VALIDATION.md); this ledger does not claim the application is built.

## Completed locally

- [x] Wrote sixteen core documents and a separate validation report, cross-linked and checked through the repository entry point.
- [x] Wrote the 19-source/20-capability catalog and unseeded 25-table schema; parsed SQL and procedural bodies.
- [x] Created the local Python environment, pinned tooling and lockfiles, and verified dependency consistency.
- [x] Verified official NASA/Hugging Face MCP handshakes, tool lists and metadata calls; installed project-scoped read-only allowlists.
- [x] Exercised the disposable database entry point and recorded the missing-Docker blocker without contacting a hosted database.

## Foundation review

- [ ] Product owner: review sixteen core documents and choose pilot polygon/dates, software license, retention, and inference budget.
- [ ] Engineering lead: reconcile architecture, API, database, frontend/backend boundaries and environment pins; attach validation report.
- [ ] Scientific reviewer: approve source-admission procedure and variable/unit/QA definitions; do not enable sources on documentation review alone.
- [ ] Security reviewer: review public content, secrets, least privilege, immutable provenance, retention, and no-legacy boundary before any push.
- [ ] Operations engineer: resolve missing local database runtime and execute the disposable validation entry point; record exact versions/results.
- [ ] Integration owner: verify official MCP handshake/tool lists, restrict read-only tools, and document pending Hugging Face authorization and NVIDIA skill status.

## First data slice

- [ ] Data engineer: select exact POWER products/variables and USGS station/time-series IDs from actual metadata; record version/rights pins.
- [ ] Data engineer: implement bounded adapters with canonical request, raw bytes/hash, retries, null reasons, QA and stale-state handling.
- [ ] Scientific reviewer: independently verify a licensed sample packet; quantify coverage and support mismatch; approve golden reference cases.
- [ ] Evaluation lead: freeze spatial/temporal groups and test set before prompt/model tuning.

## Application and backend

- [ ] Backend engineer: implement strict contracts, job state/cancellation/idempotency, scientific tools, model adapter, and evidence validation.
- [ ] Security/backend engineers: implement tenant-role policies in a separate reviewed migration; test anonymous, revoked, cross-tenant, indirect-join and object access.
- [ ] Frontend engineer: implement accessible conversation/2D map/chart/evidence journeys against the real API, including errors and partial results.
- [ ] Operations engineer: select Python API/worker hosting separately from Supabase; propose budget and isolated staging deployment plan.
- [ ] Operations/security reviewers: after local validation, obtain concrete hosted-change approval; deploy/test backend in the new isolated project only.
- [ ] Frontend/operations engineers: only after backend gates, prepare Vercel preview and run deployed end-to-end checks.

## Evaluation and expansion

- [ ] Evaluation lead: run baseline model/tool/retrieval/abstention suite with denominators and per-capability failures; attach source and environment manifests.
- [ ] Operations engineer: demonstrate backup restore, source outage recovery, cancellation, spend limits, and retention deletion.
- [ ] Scientific reviewer: admit additional sources individually; keep Ocean Color and equipment telemetry blocked until evidence is adequate.
- [ ] Frontend/data engineers: add 3D only after actual licensed elevation tiles, datum/resolution/nodata validation and accessibility fallback.
- [ ] ML engineer: consider fine-tuning only with documented baseline failure, licensed/consented versioned data, and held-out regression evidence.

No role is authorized to push, operate the legacy project, start paid training, or enable broad remote tools merely by appearing in this ledger. Roles may be fulfilled by humans or explicitly assigned agents; no multi-agent execution is implied.
