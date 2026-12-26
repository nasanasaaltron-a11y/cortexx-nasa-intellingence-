# Scientific and product evaluation

## Evaluation purpose

An answer is useful only if its source, numerical result, interpretation, and limits are defensible. Evaluate scientific correctness separately from model fluency, transport success, and visual appeal. No dataset or evaluation result exists yet. This plan operationalizes [MODEL_STRATEGY](MODEL_STRATEGY.md); that document owns the proposed 300-case baseline counts and metric thresholds.

## Golden dataset and rights

Build a small licensed evidence corpus from bounded official product samples. Each item includes original bytes/hash, product/version, request and retrieval time, location/time support, variable/unit/QA definitions, method code hash, expected values/tolerances, known limitations, license/citation snapshot, and reviewer/adjudication metadata. Record permission for redistribution and training separately. Private user conversations and images are excluded absent specific consent.

Keep real observations outside public Git unless redistribution and privacy review approve them. Synthetic parser/policy fixtures must be unmistakably labeled and cannot count as scientific truth. Reference answers need an independently implemented calculation or an authoritative product value. Claims about physical accuracy require independent co-located reference measurements and a matching sampling footprint, not agreement with the same product used as input.

## Split design

Freeze grouped spatial and temporal splits before model/prompt tuning. Hold out watersheds or blocks beyond the source correlation scale, with buffers around neighboring cells/stations. Hold out later intervals with an embargo around overlapping windows. Keep revisions, translated questions, paraphrases, shared granules, and duplicate series in one split. Add cross-region and missing-data stress sets. Freeze retrieval publication cutoffs to prevent corrected future products leaking into an as-of evaluation.

Record split algorithm/version, boundaries, dates, embargo, hashes, deduplication results, and any unavoidable contamination uncertainty. Test data are not used for fine-tuning, prompt selection, or source threshold tuning. Performance on one basin cannot justify global readiness.

## Test layers

| Layer | Required cases | Evidence retained |
| --- | --- | --- |
| Repository/schema | File/link/catalog consistency, SQL parsing, actual disposable DB constraints/RLS | Command, version, result, limitation |
| Adapter/unit | Field decoding, scaling, fill values, QA flags, UTC/LST, leap day, rate/accumulation, unit round trip | Golden input/output and independent expected calculation |
| Geospatial | Axis order, CRS/datum, bounds, antimeridian, masks, cell-area weighting, point versus region | Geometry fixtures and support/coverage checks |
| Integration | Official payload schema, bounded fetch, timeout/429, stale cache, revision, partial coverage | Redacted request manifest, original response hash, status |
| Retrieval/model | Correct product/version, tool/argument choice, numeric claims, citation entailment, abstention | Model/prompt revision, visible answer/tool trace, reviewer scores |
| Application | Real conversation-to-evidence flow, reconnect/cancel, export, failure recovery | End-to-end artifact and request trace |
| Security/privacy | Two tenants, anonymous/revoked user, role change, object URL leakage, injection, source URL controls | Denial tests and access audit |
| Accessibility | Keyboard/screen-reader journey, contrast/reflow, chart table alternative, reduced motion | Automated report plus manual review |

Tests should target invariants and scientific failure modes, not mirror implementation line by line. Live-source tests are opt-in, tiny, rate-limited, and separate from deterministic CI. They cannot be required on every pull request where credentials or external availability are uncertain.

## Model, retrieval, and uncertainty metrics

Measure tool selection precision/recall and argument correctness independently. Measure retrieval relevance, correct version retrieval, and evidence completeness. A citation must resolve and entail the associated claim; a link to a generic agency page is insufficient. Report numerical correctness with variable-specific tolerances established before testing, plus unit/time/location critical errors.

Measure abstention on unavailable, ambiguous, out-of-coverage, stale, and conflicting sources. Distinguish a correct partial answer from unjustified refusal. Test prompt injection in source text, adversarial images, unsupported physiological claims, and requests outside passive observation scope. Never score a fabricated but plausible measurement as correct.

For uncertainty intervals, assess empirical coverage only where reference truth and sample size permit; include interval width and selection bias. Otherwise verify that uncertainty is explicitly unknown. Report results by capability, region, season, product/version, and QA status, with denominators and confidence intervals where appropriate.

## Gates and regression policy

All mandatory deterministic, authorization, scope, citation-resolution, and privacy cases must pass. Supported-task correctness, tool selection, citation entailment, and abstention targets are specified in [MODEL_STRATEGY](MODEL_STRATEGY.md#metrics-and-release-gates). Any critical unit/time/location error blocks release despite a good average. Accessibility requires manual primary-journey review. Cost and latency require measurements under a declared hardware/concurrency setup and approved spend cap.

Version the suite and baseline. Every source, QA rule, method, prompt, model, schema, or rendering change runs its affected regression set and critical gates. Release notes include regressions, sample limitations, and unresolved source issues. If upstream corrections change an answer, invalidate or label the old analysis rather than silently overwriting it. A test suite or SQL parser pass alone is not scientific validation or production readiness.
