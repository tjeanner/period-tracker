---
title: "PRD Quality Review — Period Tracker"
created: 2026-06-10
reviewer: PRD Quality Rubric
---

# PRD Quality Review — Period Tracker

## Overall verdict

This PRD is well above the bar for a solo-launch mobile app: the privacy thesis is coherent, requirements are mostly concrete, and the ID system mostly works. The main risks are two mechanical defects (non-sequential IDs FR-019b and FR-022b that will break story traceability), a handful of vague NFRs with no measurable thresholds, and several findings from the reconciliation documents that were not absorbed into the PRD itself — notably the missing lead-time field on FR-024 (medication reminders) and the absence of a symptom-phase overlay FR that was explicitly named in the brief. Fix the ID collision and the FR-024 gap before downstream handoff; the rest can be addressed in the next revision pass.

---

## 1. Decision-readiness — adequate

The PRD is actionable. Trade-offs are surfaced (V1 vs V2, BBT exclusion, no backup path), open questions are real and tagged with resolution conditions, and counter-metrics prevent scope creep into engagement tracking. Two issues prevent a "strong" rating: (a) several NFRs use adjectives instead of thresholds, leaving their done-ness ambiguous; (b) the reconciliation addendum surfaced a build-flavour architectural constraint (F-Droid requires a separate build variant, not runtime stripping) that is not yet in the PRD and would cause a real distribution failure if missed.

### Findings

- **critical** FR-024 missing lead-time field (§F5) — FR-024 specifies "name and recurrence" for medication/supplement reminders but omits the configurable lead-time field. FR-026 correctly specifies lead times for cycle event alerts, but the analogous capability for medication reminders is absent. The brief explicitly lists lead times as applying to both categories. An implementer following only the PRD would ship medication reminders with no advance notice capability. *Fix:* Add to FR-024: "User can set a lead time per medication/supplement reminder: 2 h / 6 h / 12 h / 1 day / 3 days before the scheduled time."

- **high** F-Droid build-flavour constraint not in PRD (§NFR-009) — NFR-009 says the F-Droid build "contains no Google services" but does not mandate a separate build variant at the build-system level. F-Droid's reproducible-build and FOSS policies require a distinct build flavour; runtime API stripping does not satisfy them. This is an architectural constraint that will block F-Droid acceptance if not surfaced to the engineer writing the CI/CD setup. *Fix:* Amend NFR-009: "A dedicated F-Droid build variant (Gradle product flavour or equivalent) is maintained as a named build artefact; it contains no Google services…"

- **high** Symptom-phase overlay FR absent (§F4) — The brief explicitly names "visualise symptom pattern correlations with cycle phase" as a distinct core-loop item. FR-021 makes symptoms accessible per day and FR-022 shows cycle length over time, but no FR requires a view that overlays symptom occurrences against cycle phases. FR-022b was added (see ID collision note below) and does cover this — however FR-022b sits in an ID collision that could be silently dropped during story generation. *Fix:* Renumber FR-022b to FR-028a or a new clean ID (e.g. FR-041) and confirm it is intentionally in V1 scope.

- **medium** Post-Dobbs rationale not translated into user-facing requirement (§FR-035, FR-038) — Section 2 presents a compelling legal-risk rationale (subpoena exposure, abortion-related prosecutions). This context does not propagate into any FR specifying that the first-launch screen or Info view must name this specific legal risk. FR-035 says "summarises the app's data model"; FR-038 says "plain-language statement." A privacy-aware user in a high-risk jurisdiction cannot verify this differentiation from the app. *Fix:* Strengthen FR-035 or FR-038 with a clause: "The privacy explanation explicitly addresses the legal risk of cloud-based period data (subpoena exposure) as a motivation for local-only architecture."

- **low** OQ-2 is partially resolved in the PRD already (§Open Questions) — OQ-2 asks whether symptom option sets are confirmed as drafted, but the PRD body already specifies the sets (FR-003, FR-006, FR-007, FR-010). The open question should either be closed with "confirmed as specified" or the ASSUMPTION tags on those FRs should be the actual blocking item. As written, it creates ambiguity about whether the specs are real. *Fix:* Remove OQ-2 or reframe it as "ASSUMPTION: option sets drafted in FR-003/FR-006/FR-007/FR-010 are not yet UX-validated — confirm before mockups."

---

## 2. Substance over theater — strong

The vision statement is specific and non-generic: it names the structural reason this app exists, cites verifiable legal events (Flo FTC settlement, 2025 California jury verdict, BMC Women's Health study), and quantifies the competitive gap (73% of period apps still share data). The user descriptions in Section 3 are brief but earned — each segment is distinguished by a concrete behavioural or technical attribute (de-Googled Android, TTC need, unease about Flo). Counter-metrics are present and non-obvious. No boilerplate personas, no "delightful user experience" filler.

### Findings

- **medium** NFR-020 and NFR-021 are aspirational, not measurable (§NFR-6) — NFR-020 says UI quality must be "competitive with mainstream period tracking apps" and NFR-021 says navigation follows "platform conventions." These read as quality gates but have no measurable threshold. "Competitive with Flo/Clue" means nothing to a reviewer without a defined evaluation method. *Fix:* Add a design review gate: "UI quality is evaluated against a named checklist before V1 release (e.g., Flo/Clue heuristic comparison on 5 core flows) — acceptance is a documented sign-off, not a subjective judgment." Alternatively, reference the design system artefact that will be produced downstream.

- **low** NFR-015 accessibility claim lacks enforcement mechanism (§NFR-5) — "Meets platform accessibility guidelines (VoiceOver / TalkBack)" is stated but there is no requirement for a named audit tool or audit pass before release. An engineer can ship with zero accessible labels and this NFR is technically unverifiable at story-done time. *Fix:* Add: "Verified via automated accessibility scan (flutter_test semantics assertions or equivalent) before V1 release."

---

## 3. Strategic coherence — strong

The PRD has a clear thesis: local-only architecture as a structural privacy protection, positioned against a named competitive gap. Features map to the thesis — app lock, no-internet NFR, F-Droid distribution, local notifications, and the Info view manifesto all serve the privacy mission rather than being feature additions for their own sake. Success metrics validate the thesis (Exodus Privacy pass, Privacy Guides listing, community trust) rather than measuring engagement. Counter-metrics are present and well-chosen.

One coherence gap: the secondary TTC/TTA user is acknowledged but success metrics contain no measure of whether their baseline needs are met. FR-015 (fertility window prediction) serves them, but there is no quality bar for prediction accuracy or a statement of what "meets baseline needs" means in practice.

### Findings

- **medium** TTC/TTA user has no success metric (§Section 3, Section 4) — The secondary user is named and their needs acknowledged, but the metrics table measures distribution, privacy, and community trust — not whether the fertility window prediction is useful to them. *Fix:* Add a success metric or open question: "Fertility window prediction accuracy is evaluated against a named algorithm baseline (e.g., standard calendar method) before V1 release." Or explicitly state: "Prediction accuracy is a V2 concern; V1 success for TTC users is defined as 'provides a fertility window estimate from logged data.'"

- **low** The "permanently free" constraint is named in the brief's "What Makes This Different" but has no NFR (§Section 5, NFR-7) — NFR-018 correctly captures this, so this is a resolved gap. However the brief frames it as a *differentiator the developer accepts as a cost* — a values statement — while NFR-018 frames it as a product constraint. The distinction matters for the developer manifesto (FR-039). No action required in the PRD, but consider whether FR-039 should reference NFR-018 explicitly to ensure the manifesto explains the free-forever commitment as a feature, not just an absence of monetisation.

---

## 4. Done-ness clarity — adequate

Most FRs are testable as written. The pattern "User can [verb] [object]" is used consistently and cleanly. Several important gaps remain.

### Findings

- **high** FR-023 irregularity flag has an acknowledged uncertain threshold (§F4) — FR-023 states a cycle is flagged as irregular when it deviates by ≥7 days. The ASSUMPTION tag and Deferred Work note acknowledge the threshold is unvalidated. This is honest, but the threshold will be implemented in V1 and hardcoded. If it is wrong, fixing it requires a release. *Fix:* Strengthen the open question or add an NFR: "The ≥7-day threshold is derived from [clinical source or expert judgment]; the source should be documented in code comments. The threshold is configurable via a named constant to facilitate future refinement."

- **high** FR-033 app lock grace period is an unresolved assumption with implementation impact (§F6) — FR-033 tags the grace period as an assumption but it is not in the Open Questions table. OQ-3 covers it, so the cross-reference exists, but the FR itself says "immediate / 1 min / 5 min — confirm before implementation" without stating a default if unresolved. An engineer who does not notice OQ-3 will pick arbitrarily. *Fix:* State a fallback default: "If unresolved before implementation, default to immediate lock." Or close OQ-3 with a decision.

- **medium** FR-005 "displayed as in-progress" has no specified visual treatment (§F1) — "displayed as in-progress" is clear in intent but leaves UX open. A calendar day with no end date could render as an open bar, a question mark, or nothing. This may be intentional (deferred to UX design), but it should be flagged as a downstream UX decision, not left implicit. *Fix:* Add: "The in-progress state is visually distinct from a completed cycle and from a predicted cycle; exact treatment is deferred to UX design."

- **medium** FR-036 "proceeds directly to the main screen with no further setup" — "no further setup" is a scope boundary that prevents onboarding additions, but "main screen" is undefined in the glossary. If the main screen is the calendar, this is clear; if it is an ambiguous home, UX may re-introduce a setup step. *Fix:* Name the destination: "…proceeds directly to the calendar view."

- **low** NFR-011 "≥90% of active Android and iOS versions" — this is a measurable threshold (good), but "at time of release" introduces a moving target. 90% is not defined by a named source (e.g., Android Studio dashboard, App Store analytics). *Fix:* Specify: "…as reported by the Google Play Console and App Store Connect distribution dashboards at the time of V1 submission."

---

## 5. Scope honesty — strong

Out-of-scope items are explicit (Section 7), several with rationale. ASSUMPTION tags are used inline throughout the FRs. The panic-mode / decoy screen is called out as out-of-scope with its rationale. The irregularity threshold gap is named and deferred. The "no backup path" pain point — identified in the reconciliation addendum as the most-cited community complaint against privacy-first trackers — is listed as V2 but has no explicit note explaining why V1 defers it. This is the primary scope-honesty gap.

### Findings

- **medium** "No backup / device change" pain point is deferred without rationale (§Section 7) — "Data export and import (encrypted local backup)" appears in the V2 list without explanation. The reconciliation addendum identifies this as the top community pain point in competing apps and the primary reason users abandon privacy-first alternatives. A solo developer should acknowledge the tension between V1 scope and the user cost of deferral. *Fix:* Add a note to the V2 item: "Deferred from V1 to manage launch scope. Users who switch devices before V2 will lose data; this is an accepted V1 limitation. The absence of backup should be communicated in the Info view."

- **low** Panic mode / decoy screen is out-of-scope but its rationale is thin (§Section 7) — The note says it is "relevant given the privacy framing but out of scope for V1." Given the post-Dobbs threat model in Section 2, a reader could reasonably ask why this is deferred when the entire privacy argument was cited as motivation. *Fix:* Strengthen the rationale: "Deferred because V1 scope is constrained to a solo developer's first release. The structural privacy guarantee (local-only, no internet permission) is the primary protection; panic mode is a secondary layer. Revisit in V2 with user research from high-risk-jurisdiction users."

---

## 6. Downstream usability — adequate

The PRD structure is clean and extractable. Feature sections F1–F8 map directly to epics. FR IDs are used consistently within sections. The glossary is absent (no dedicated glossary section), which means terms like "cycle phase," "fertility window," and "in-progress cycle" are defined implicitly in context but not consolidated. A UX designer or architect sourcing from this PRD will need to infer term definitions from usage.

### Findings

- **critical** ID collision: FR-019 and FR-019b both exist; FR-022 and FR-022b both exist (§F3, §F4) — Two IDs are duplicated with a "b" suffix. FR-019b (no BBT input required) and FR-022b (symptom-phase overlay) are real requirements, not duplicates, but their IDs collide with FR-019 and FR-022. Any story-generation tool, traceability matrix, or downstream reference that sorts or deduplicates by ID will silently lose one of each pair. FR-022b in particular covers the symptom-phase overlay — a requirement cited in the brief as a core differentiator — and is at risk of being dropped. *Fix:* Renumber FR-019b to FR-041 and FR-022b to FR-042 (or the next available IDs). Update any cross-references. Audit for further gaps in the sequence: IDs jump from FR-013 to FR-014 (clean), FR-018 to FR-019/FR-019b (collision), FR-022 to FR-022b (collision), FR-023 to FR-024 (clean). Also note NFR-017 through NFR-021 are non-sequential: NFR-017, NFR-018, NFR-019, NFR-020, NFR-021 — these appear out of narrative order (NFR-8 Health Disclaimer uses NFR-017, placed after NFR-7 Monetisation which uses NFR-018/NFR-019, and NFR-6 UX Quality uses NFR-020/NFR-021). The IDs are unique but the ordering will confuse a reader cross-referencing by ID.

- **high** No glossary section (§ entire document) — Terms with multiple plausible meanings are used without a canonical definition: "fertility window" (number of days? centred on ovulation? which algorithm?), "cycle phase" (four named phases are used but their boundary definitions — e.g., when does follicular end and ovulation window begin? — are unstated), "in-progress cycle" (§FR-005), "irregular cycle" (defined by FR-023 threshold, but not in a consolidated glossary). UX and architecture will independently invent definitions. *Fix:* Add a Glossary section (Section 9) defining: cycle, cycle phase (with phase boundaries), fertility window (days and centering method), in-progress cycle, irregular cycle, and any app-specific terminology.

- **medium** No data model sketch or entity list (§ entire document) — The PRD references several data entities: cycles, symptoms, notifications, app lock settings. No FR specifies relationships (e.g., "a symptom log is associated with a calendar day, not a cycle"). An architect will infer the model correctly, but the absence of even a list of named entities means assumptions about relationships (e.g., "can a symptom be logged on a day before cycle logging begins?") are unresolved and will produce divergent implementations. *Fix:* Add a brief data entities note in Section 5 or as an appendix: list the top-level entities, their key attributes, and one-line relationship constraints.

- **low** FR-040 bug reporting links to "project issue tracker" but GitHub URL format is not specified (§F8) — The ASSUMPTION tag correctly flags this as GitHub Issues via url_launcher. However, the URL is unspecified and the app will ship with a hardcoded URL. If the repo is renamed or moved, this breaks silently. *Fix:* Add: "URL is a named constant in the codebase; the actual URL is confirmed at build time."

---

## 7. Shape fit — strong

This PRD is well-calibrated for a solo-launch consumer mobile app. It avoids enterprise ceremony: no stakeholder matrix, no RACI, no formal sign-off blocks. It correctly uses inline ASSUMPTION tags rather than a separate ADR process. The Open Questions table is a solo-developer-friendly format. The out-of-scope section is appropriately scoped (5 items, not 50). The feature set is cohesive and constrained — 8 features for V1 is credible for a solo developer.

One minor over-formalization: Section 7 (Out of Scope — V2) contains one item ("Panic mode / decoy screen") with a multi-sentence rationale and one ("Irregularity detection threshold refinement") with clinical considerations. These are appropriate given the sensitivity of the domain, but they read slightly heavier than the rest of the document's register. No action required.

### Findings

- **low** Success metrics are not time-bound (§Section 4) — "Available on App Store, Play Store, and F-Droid at V1 launch" implies a launch event, but no launch date or milestone exists. For a solo developer this is intentional (dates are unknowable), but "Community adoption: positive discussion in F-Droid forums" has no timeframe, making it unverifiable. *Fix:* Add a note: "Metrics in rows 3–5 are evaluated at 90 days post-launch."

---

## Mechanical notes

**ID non-sequentiality and collision (critical — fix before story generation):**
- FR-019 (calendar view, §F4) and FR-019b (no BBT, §F3) — both IDs are in use. FR-019b appears to have been added after FR-019 was assigned to the visualisation requirement.
- FR-022 (trend view, §F4) and FR-022b (symptom-phase overlay, §F4) — same pattern.
- FR IDs jump from FR-033 (§F6) to FR-034 (§F7) without gaps, but the non-sequential NFR numbering (NFR-017 appears in NFR-8 which is defined after NFR-7 which uses NFR-018/019 — i.e., health disclaimer is numbered lower than monetisation) will confuse cross-referencing.
- Recommended clean ID assignment for additions: next available ID is FR-042 (after renumbering FR-019b → FR-041 and FR-022b → FR-042, or choosing any two clean IDs above the current maximum FR-041 implied by the sequence).

**ASSUMPTION tag roundtrip:**
- All inline ASSUMPTION tags have a corresponding Open Questions entry: FR-003→OQ-2, FR-006→OQ-2, FR-007→OQ-2, FR-010→OQ-2, FR-022→OQ implicit, FR-023→Deferred Work, FR-033→OQ-3, NFR-014→OQ-4, NFR-015→OQ-5, FR-040→no OQ (GitHub URL — minor gap).
- FR-040's GitHub URL assumption has no Open Questions entry. Add as OQ-6 or resolve inline.

**Glossary drift:**
- "Cycle phase" is used in FR-020, FR-022b, and Section 3 with the assumption that the four phases (menstruation / follicular / ovulation window / luteal) are self-explanatory. Phase boundary definitions (day counts, calculation method) are not stated anywhere. This will produce divergent implementations between UX and architecture.
- "Fertility window" is used in FR-015 and FR-025 without specifying the number of days or centering method (e.g., 6 days ending on estimated ovulation day, per standard calendar method). The algorithm for estimating ovulation is also unstated. Two engineers will implement two different windows.

**Reconciliation addendum absorption:**
- The reconciliation documents (reconcile-brief.md and reconcile-addendum.md) identify gaps not yet absorbed into the PRD. Unresolved gaps at time of this review:
  - FR-024 missing lead-time (from reconcile-brief.md — *critical*, addressed above)
  - F-Droid build-flavour NFR (from reconcile-addendum.md — *high*, addressed above)
  - Symptom-phase overlay FR-022b ID collision risk (partially — *high*, addressed above)
  - Post-Dobbs rationale not in user-facing FRs (from both reconciliation docs — *medium*, addressed above)
  - No backup path explanation (from reconcile-addendum.md — *medium*, addressed above)
- Resolved by PRD (gaps now covered): UI quality NFR-020/NFR-021 (added), panic mode out-of-scope entry (added), symptom-phase overlay FR-022b (added but needs renumbering).
