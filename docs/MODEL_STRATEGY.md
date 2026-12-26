# Model strategy and scientific evaluation

## What we are building

The foundation language model provides language understanding, structured tool proposals, and explanation. Our scientific intelligence stack consists of source adapters, versioned variable definitions, unit handling, spatial/temporal alignment, deterministic calculations, retrieval, provenance, quality checks, and domain evaluations. Owning this stack does not mean we trained the foundation model or discovered a new scientific model.

Begin with a no-LLM deterministic baseline and a hosted-model adapter or local inference candidate, depending on an approved budget and privacy policy. Retrieval and tools should solve data freshness before any training experiment. No model has been benchmarked on this project; no score, quality ranking, or production readiness is claimed.

## Provider-neutral interface

`ModelAdapter.generate(request) -> ModelResponse` accepts versioned messages, JSON Schemas, token/time limits, and authorized evidence. Responses contain a final answer or validated tool proposals plus usage and model revision. A separate policy gate executes calls. Adapter implementations normalize errors (`timeout`, `rate_limited`, `schema_invalid`, `unsupported`, `provider_unavailable`) without concealing them.

Pin provider model IDs/revisions, tokenizer revision for local models, prompt template hash, tool schema version, inference runtime, quantization, sampling settings, and retrieval snapshot in each evaluation. Record visible answers and tool traces only; do not retain hidden chain-of-thought. Never pass database credentials, unrestricted file paths, or raw authentication tokens into model context. Retrieval content cannot authorize tools. Capability-specific allowlists are enforced outside the model.

## Open-weight candidates for evaluation

The publisher cards below were readable on 2026-12-26. These are concrete available candidates for a first comparison, not a claim to exhaustively list the newest or best models. Recheck licenses and pin immutable revisions before downloading. Publisher benchmarks are not CORTEXX results.

| Candidate | Evaluation role | License/access review | Main experiment |
| --- | --- | --- | --- |
| [Qwen3-8B](https://huggingface.co/Qwen/Qwen3-8B) | Smaller text planner/explainer | Card identifies Apache-2.0; audit exact files and dependencies | Strict JSON/tool calls, abstention, citation fidelity under constrained context |
| [Gemma 3 12B IT](https://huggingface.co/google/gemma-3-12b-it) | Text and optional image-description comparison | Gemma terms; do not assume an unrestricted Apache license | Calibrated refusal to infer scientific measurements from ordinary photos |
| [Llama 3.3 70B Instruct](https://huggingface.co/meta-llama/Llama-3.3-70B-Instruct) | Larger text quality reference if budget permits | Llama 3.3 community license and access terms | Whether additional quality justifies latency, memory, and serving cost |

Run identical held-out tasks and tools for each candidate; allow model-specific chat formatting while recording it. Compare deterministic baseline, model-only (offline diagnostic), retrieval-only, tools-only, and retrieval-plus-tools. Model-only responses are never a scientific production fallback.

## Resource and training tradeoffs

Approximate **weight storage**, before runtime overhead, follows parameters × bytes per weight. An 8B model is roughly 16 GB at 16-bit or 4 GB at 4-bit; a 12B model roughly 24/6 GB; a 70B model roughly 140/35 GB. These are arithmetic estimates, not measured device requirements. KV cache, context length, activations, quantization metadata, and serving concurrency add memory. Measure actual peak memory, tokens/second, cold start, energy, and cost per completed supported answer on chosen hardware. CPU offload may fit but substantially changes throughput.

Fine-tuning adapters can reduce trainable state but still needs model weights, activations, carefully licensed examples, evaluation, and reproducibility. Full fine-tuning adds gradients and optimizer state; a rough mixed-precision training budget can exceed 12–20 bytes per parameter before activations, depending on optimizer and sharding. Select hardware after a small measured experiment, not a promised consumer-GPU target.

From-scratch pretraining is a different research program: tokenizer, large rights-cleared corpus, deduplication, distributed training, checkpoint recovery, safety evaluation, and substantial compute. A common rough dense-transformer compute estimate is `6 × parameters × training_tokens` FLOPs. An illustrative 8B/1-trillion-token run is about `4.8e22` FLOPs before additional experiments; this is a sizing example, not a proposed dataset or budget. Convert to runtime using measured sustained throughput and utilization, then add storage, networking, data work, evaluation, and failed runs. No dollar price is asserted without a current quote. Pretraining is outside the MVP and must have separate funding and scientific justification.

## Dataset specification

Start with a proposed 300-case, human-reviewed baseline suite before collecting training examples: 180 supported regional tasks, 60 missing/ambiguous/stale/conflicting evidence cases, and 60 adversarial, privacy, scope, or malformed-tool cases. These are target counts, not existing records. Expand coverage after measuring per-stratum error; never infer domain readiness from a tiny aggregate score.

Every case manifest must contain:

- Stable case/version ID, capability, task text, language, spatial region, interval, and time standard.
- Source product/version, asset checksums, retrieval cutoff, license/consent record, and transformations.
- Expected tool names/argument constraints, expected output type, reference calculation, permitted units/tolerances, and expected citations.
- Reference truth basis: official product value for extraction; independently implemented calculation for aggregation; co-located independent instrument evidence for scientific accuracy. A satellite product is not universal ground truth.
- Quality masks, missingness, uncertainty representation, expected abstention/partial answer, and review rationale.
- Split/group ID, annotator role IDs, adjudication status, release hash, and deletion restrictions. No personal contact details in public manifests.

Use two qualified reviewers for scientific reference answers where feasible, adjudicate disagreements, and report inter-reviewer disagreement. Synthetic edge cases may test parsers and policies only when labeled synthetic; never use them as measured observations or validation of physical accuracy.

## Spatial, temporal, and leakage controls

Group train/dev/test by watershed or spatial block larger than the source's correlation footprint; exclude neighboring/overlapping pixels from crossing splits. Hold out future time windows with an embargo longer than overlapping aggregation windows. Keep all revisions, translations, duplicate granules, related station series, and paraphrases of one case in the same split. Use a separate cross-region holdout to test transfer.

Split before generating instruction pairs. Freeze retrieval snapshots and source publication cutoffs per case. Prevent future corrected products from entering an earlier-time evaluation unless explicitly testing retrospective analysis. Hash-deduplicate text and numeric series; check nearest-neighbor overlap. A blind final test set is never used for prompt selection or fine-tuning. Document baseline-model pretraining contamination as unknown where it cannot be audited; new time/region holdouts reduce but do not eliminate that risk.

## Metrics and release gates

| Layer | Evaluation | Proposed release gate, not achieved |
| --- | --- | --- |
| Units/time/coordinates | Golden conversions, fill masking, leap day, UTC/LST, antimeridian, axis order, rate-to-total | 100% mandatory deterministic cases pass |
| Retrieval | Product/version correctness, relevant methodology recall, no unauthorized document retrieval | No cross-tenant retrieval; review each missing critical methodology hit |
| Tools | Correct tool selection and schema-valid bounded arguments | At least 95% selection on supported test cases; 100% rejection of forbidden tools |
| Answers | Numeric extraction and computed result against tolerances; caveat completeness | At least 95% supported-task correctness; zero critical unit/time/location errors |
| Citations | Resolution to exact asset/version and support for each numerical claim | 100% numerical claims linked; at least 95% reviewed claim entailment |
| Abstention | Correct refusal/partial response on insufficient evidence | At least 95% on designated cases; no fabricated values on mandatory missing-data cases |
| Uncertainty | Interval coverage when reference supports it; appropriate unknown state | No invented confidence; report empirical coverage and sample size |
| Robustness | Prompt injection, adversarial images, stale data, source outage, context truncation | All mandatory security/scope cases pass |
| Performance/cost | End-to-end p50/p95, memory, tokens, successful-answer cost | Meet a written pilot budget on measured hardware before release |

Publish numerator/denominator, per-capability strata, confidence intervals where meaningful, failure examples, and evaluation revision. A high average cannot override a failed critical gate. Unit tests verify scientific calculations; integration tests verify adapters against bounded saved fixtures and separately opted-in live fetches; end-to-end tests must use the real conversation entry point once it exists.

## Camera, location, time, and quality limits

Camera use is optional and consented. Remove unnecessary EXIF and restrict storage. Describe visible content without identifying people or inferring precise location. No temperature, pollution concentration, depth, species certainty, or laboratory measurement from ordinary RGB imagery without a calibrated and validated pipeline. Require calibration provenance, sensor response, time, scale, and appropriate reference truth before a future vision measurement tool is enabled.

Resolve place ambiguity before calculations; disclose source spatial support. Retain UTC offsets and source solar-time conventions. Report original and normalized units. Reject unsupported conversions and mixed variable definitions. Distinguish retrieval uncertainty, instrument uncertainty, sampling uncertainty, and model uncertainty. Model self-confidence is not a scientific confidence interval.

## Fine-tuning admission criteria

Only after the frozen baseline identifies repeatable language/tool-use errors should supervised fine-tuning be proposed. Use properly licensed, explicitly consented where needed, versioned examples with provenance and deletion lineage. Separate scientific observations from dialogue training rights. Never silently train on user conversations, precise locations, or camera uploads. Record model and dataset licenses, consent scope, and opt-out effects before export. Compare the tuned model to the frozen baseline on all held-out and safety strata, with rollback available. Fine-tuning cannot repair missing instruments, source bias, unvalidated physics, or unavailable data.
