# Product requirements

## Product outcome and users

Enable a user to ask a bounded Earth/space observation question, inspect the supporting data, understand its limits, and reproduce the result. The first useful experience is a regional historical weather/heat and water conversation with a map and evidence, not a dashboard claiming every domain is operational.

Primary users are environmental analysts comparing public observations, researchers assessing data suitability, and students learning to interpret measurements. Educators and public-interest organizations may share reviewed exports. The product is not an emergency decision system, a targeting service, or an autonomous control platform.

## Roles and permissions

| Role | Intended abilities | Restrictions |
| --- | --- | --- |
| Visitor | Read public project documentation and reviewed examples | No tenant records, uploads, or costly model calls by default |
| Viewer | Read permitted organization conversations and approved exports | No source admission, membership changes, or ingestion jobs |
| Analyst | Create conversations; request allowed analyses; manage own drafts | Cannot change source definitions, roles, spend caps, or evidence |
| Organization admin | Manage members, organization retention, and quotas | Cannot access other organizations or approve global scientific sources |
| Organization owner | Admin abilities plus ownership transfer and organization lifecycle | Sensitive changes require reauthentication; not a universal data bypass |
| Platform operator / scientific reviewer | Operational management / source admission respectively | Separate scoped service permissions; no routine unrestricted conversation access |

These are requirements for a later authorization migration. The current database grants none of these runtime permissions. Source approval requires both rights/access review and scientific QA; platform admin status alone is not scientific validation.

## Essential journeys

1. **Regional historical question:** enter a place and date range; resolve ambiguity; choose weather or river variables; confirm interval and unit. Receive a chart and 2D map with observation support, missingness, provisional flags, and citations. Open a citation to inspect original source and transformation version.
2. **Compare periods:** choose two compatible windows and a defined baseline. The system checks coverage and units, reports valid sample count/fraction, and explains whether a comparison is supported. No causal conclusion is inferred from correlation.
3. **Insufficient evidence:** ask about an unsupported location, stale source, or uncalibrated camera measurement. Receive a specific partial result or abstention, the missing requirement, and an available bounded alternative. No invented numbers fill the answer.
4. **Reproduce/export:** request a CSV/JSON evidence manifest and visible chart. The export uses the same authorized dataset version, contains provenance and caveats, and respects data redistribution rights.
5. **Owner administration:** inspect member roles, usage, failed jobs, approved source states, and retention. Cancel a queued job or disable a source with a recorded reason. Secret values are never displayed in the UI.

## MVP functional requirements

Use the [source matrix](DATA_SOURCES.md) for capability scope. First support a bounded lower Colorado River pilot after coverage confirmation, a historical date window, NASA POWER daily weather/precipitation context, and selected USGS river series. NWS observations may supply station context after a separate admission check. Exact pilot region/dates remain a product decision; do not claim full geographic coverage.

Conversation, location, date range, map, chart, and citations share one context. Every numeric result exposes variable definition, unit, time standard, source/version, effective spatial resolution, sample completeness, QA, and method. The user can cancel work and inspect partial results. Search covers accessible conversations and reviewed source definitions, never unauthorized tenant content.

No camera-based measurement, 3D terrain, prediction, fine-tuning, new science-domain adapter, or automated recommendation enters MVP without its own evidence gate. Existing satellite imagery is passive context; ingestion does not authorize collection tasking.

## Acceptance criteria

| Requirement | Observable acceptance |
| --- | --- |
| Reproducible answer | An independent reviewer can regenerate every displayed number from retained inputs and method version |
| Honest geographic support | A coarse grid cell and a station point are labeled differently; zooming does not imply finer measurement |
| Complete citations | Every numerical claim resolves to an exact source asset/version; unresolvable evidence blocks supported status |
| Missing/stale data | Null, partial, stale, provisional, and unavailable states remain visible through chart, answer, and export |
| Authorization | Cross-organization and revoked-member tests deny all protected reads/writes and object downloads |
| Accessibility | Keyboard and screen-reader completion of the primary journey; WCAG 2.2 AA review before pilot |
| Reliability | Cancellation and source failure terminate bounded work without duplicate ingestion or silent fake fallback |
| Cost | Per-answer and daily budgets enforced by gateway/worker; operator can see spend and rejection reason |

The [evaluation plan](EVALUATION.md) defines measurable scientific gates. Targets are not achieved results. Product readiness requires all critical gates, not just attractive visuals or fluent responses.

## Decisions and exclusions

Open decisions: pilot polygon/dates/stations, software license, provider privacy terms, inference budget, retention approval, and source-specific redistribution rights. These block their dependent release steps but not documentation and local validation. Scope excludes impact prediction, targeting, medical interpretation, biological experimentation, private crew data, and legacy-project integration. Space Life Science is equipment telemetry only and remains blocked until an appropriate licensed source is found.
