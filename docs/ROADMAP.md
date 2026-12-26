# Delivery roadmap

Dates are deliberately not promised before staffing, data access, budget, and acceptance gates are known. Phase progression is evidence-driven. Responsibilities are roles, not a claim that agents or services are running.

| Phase | Deliverables | Exit gate | Lead role |
| --- | --- | --- | --- |
| 0: Foundations/environment | Sixteen core Markdown documents, catalog, empty schema, local tooling, official integration status | Files reviewed; reproducible checks; explicit unresolved blockers; no public push | Engineering lead + product owner |
| 1: Data slice | Bounded POWER daily and USGS river adapters, provenance assets, units/QA, licensed golden samples | Source admission and independent calculations pass; no invented data; regional boundaries/dates approved | Data engineer + scientific reviewer |
| 2: Vertical prototype | Python API/worker, isolated database authorization, one conversation, 2D map/chart/evidence | Real end-to-end entry point passes supported/partial/failed/cancelled cases; cross-tenant tests pass | Backend + frontend engineers |
| 3: Backend staging and pilot | Validated schema in an explicitly approved isolated target, Auth/Storage policies, worker host, backup/restore, budget controls | Backend health and scientific/security/regression gates pass; actual deployment evidence | Operations + security reviewer |
| 4: Frontend deployment | Vercel frontend connected to validated staging backend, accessible journeys | Preview review, privacy/secret checks, end-to-end deployment tests; separate release approval | Frontend + operations |
| 5: Domain expansion | Admit sources/capabilities independently; evidence-backed 3D elevation | Each domain has licensed truth, QA, evaluation and operator budget; terrain datum/license/device gates | Scientific reviewer + data engineer |
| 6: Model optimization | Measured model comparison; possibly consented/versioned supervised fine-tuning | Baseline error analysis justifies training; held-out improvement without safety regressions | ML engineer + evaluation lead |

## First prototype definition

Propose the lower Colorado River region and a historical interval, subject to actual station/product coverage. Start with temperature/humidity/precipitation context and observed river discharge/stage. POWER provides grid context; USGS provides site observations. NWS station context and satellite metadata are optional only after admission. Surface-water quality, live alerts, predictive hazards, regional downscaling, camera measurements, and 3D are not prototype completion requirements.

The demonstration question should be answerable using retained evidence: compare a defined period's weather and river observations with another compatible period, show missingness and uncertainty, and explain that co-occurrence is not causality. If necessary source coverage is absent, the correct demonstration is a partial answer with traceable limitations.

## Non-negotiable sequencing

Documents first, environment gate before application implementation, local schema execution before hosted schema approval, backend deployment and real tests before Vercel frontend work. Infrastructure health does not satisfy scientific or authorization gates. No custom MCP server is planned; only scoped official NASA POWER and Hugging Face integrations may be configured after verification. NVIDIA skills are optional guidance, not permission to train or rent GPUs.

The legacy CORTEX NASA 20X project is outside every phase. No migration, deployment, branch edit, private-source copy, or credential reuse is authorized for it. Public push is deferred for document/security review. New hosted resources or paid inference/training require a concrete budget and explicit authorization.

## Scope changes

Record any new capability, provider, role, data contract, retention policy, or deployment target as a reviewed change with affected evaluations. Do not expand a phase by silently enabling all available connector tools. A roadmap capability remains unimplemented until its acceptance evidence is linked in the task ledger.
