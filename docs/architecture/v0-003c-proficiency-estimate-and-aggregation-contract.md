# V0-003C — Proficiency, Uncertainty and Aggregation Contract

Status: **Approved canonical contract — LLP-DEC-012; implementation remains gated by listed dependencies**
Ticket: V0-003C · Date: 22/12/2026
Related: LLP-DEC-001, LLP-DEC-008, V0-003A/B, V0-004; OQ-005, OQ-006b, OQ-007, OQ-017

## 1. Purpose and boundary

Defines semantic and integrity requirements for deriving learner estimates from evidence. It does not select a statistical model, numerical confidence scale, decay function, scheduler, CEFR mapping, database schema or learner-facing presentation.

## 2. Distinct concepts

**Observed performance** is what a learner demonstrated in one assessment under recorded conditions, preserved by V0-003B.

**Estimated ability** is an inference about current knowledge/ability for a specified construct and scope, based on eligible evidence.

**Estimate uncertainty** expresses limitations in strength/representativeness of the inference. It is not subjective learner confidence, a proficiency dimension or automatically a calibrated probability.

An estimate MUST identify target construct/granularity, language context, derivation policy/version, evidence scope and computation time. It MUST NOT be represented as a raw observation.

## 3. Evidence sufficiency states

| State | Meaning | Required interpretation |
|---|---|---|
| Insufficient | No eligible evidence or evidence below the declared minimum for the intended inference | No proficiency conclusion; never substitute a low score |
| Inconclusive | Evidence exists but is conflicting, low-quality, poorly matched, dependent, stale or otherwise unable to support a stable conclusion | Evidence exists; conclusion remains unresolved/uncertain |
| Estimated | Eligible evidence supports a bounded inference under a named policy | Report with limitations and uncertainty |

Thresholds and transition policy remain Open. Implementations MUST NOT invent thresholds or collapse insufficient/inconclusive into numeric zero.

## 4. Eligibility and aggregation invariants

1. Only evidence eligible under V0-003B, V0-004 and approved applicability rules may contribute.
2. Group evidence by the construct/subskill and scope it actually supports. Unrelated constructs/dimensions MUST NOT be indiscriminately pooled.
3. Recognition, recall and contextual application remain distinguishable; success in one does not automatically establish another.
4. Perception and production remain distinguishable where relevant.
5. Difficulty, evidence quality, assistance, familiarity and validity are not proficiency values.
6. Repeated/dependent attempts MUST NOT be assumed independent; dependence policy is named and versioned.
7. Multi-construct evidence requires documented validity rationale for each mapping.
8. Any later-approved composite MUST preserve access to underlying estimates and MUST NOT hide material weakness or evidence gaps.
9. Streaks, XP, time-on-task and completion alone MUST NOT produce estimates.
10. Each estimate retains traceability to included and excluded evidence IDs and reasons, plus exact content/assessment/scoring versions.

## 5. Freshness and change over time

Distinguish evidence becoming older/less representative, new observations demonstrating changed performance, and inferred possible forgetting without new direct evidence. Time passing alone is not an observation of forgetting. A lower estimate caused by a freshness policy must be labelled as model inference, not demonstrated decline.

Freshness horizons and decay/forgetting models remain Open under OQ-006b/OQ-007. Source observations remain unchanged regardless of estimate freshness.

## 6. Reproducibility and versioning

- Every derivation MUST identify an immutable aggregation-policy version.
- Given the same source evidence, eligibility decisions, mappings and policy version, a deterministic policy MUST reproduce the same estimate/state.
- If stochastic/external inputs are ever approved, record enough exact input/version/seed provenance to explain and reproduce the result; deterministic derivation is preferred.
- Policy changes create new estimate derivations; they do not overwrite historical evidence or silently reinterpret prior results.
- Record which observations were included, excluded or superseded and why.
- Estimates/materialized summaries may be rebuilt; source evidence MUST NOT be reconstructed from estimates.

## 7. Uncertainty communication

- Do not use percentages, probabilities, confidence intervals or calibrated labels until their statistical meaning and calibration are validated.
- Prefer explicit evidence states/limitations to invented numeric confidence.
- Quantity, quality, diversity, recency, task validity and dependence matter, but this contract assigns no weights.
- A point estimate without sufficiency/limitations is incomplete.
- Insufficient evidence must not be labelled beginner, weak or equivalent.

## 8. Synthetic cases

| Case | Required interpretation |
|---|---|
| No observations | Insufficient; no low-ability estimate |
| One correct recognition response | Does not establish recall/application or durable knowledge |
| Conflicting results | Preserve conflict; inconclusive or policy-supported estimate with explicit uncertainty |
| Repeated item after hint | Preserve all observations/conditions; not independent unassisted evidence by default |
| Observation invalidated after key correction | Preserve history, exclude according to policy, rebuild derived state |
| Old evidence without new assessment | Freshness may affect representativeness; do not claim observed forgetting |
| Evidence for unrelated constructs | Keep estimates separate absent validated construct relationship |

## 9. Boundaries

Review scheduling consumes approved learner-state outputs but owns separate policy/operational state (OQ-007); due dates are not evidence. CEFR is external reporting requiring OQ-005 mapping/validation. Neither is approved by this contract.

## 10. Open decisions

Statistical model/calibration/sufficiency thresholds; evidence quality/dependence (V0-004); applicability (V0-011A); freshness/forgetting/scheduling (OQ-006b/OQ-007); CEFR mapping (OQ-005); learner-facing UX (OQ-018 and Lucas); exact storage/API representation.

## 11. Status

Architecture review is recorded in [V0-003A–D independent consistency review](v0-003-contract-consistency-review.md). Approved by Lucas under LLP-DEC-012. Implementation remains blocked by the hard dependencies and owner gates listed in this contract and LLP-ARCH-012. No statistical algorithm, CEFR mapping, scheduling algorithm or UX is selected.
