---
title: "Reconciliation: brief.md vs prd.md"
created: 2026-06-10
---

# Reconciliation: brief.md

## Gaps (content in source, missing or weak in PRD)

- **Post-Dobbs / legal subpoena framing is partially dropped.** The brief names the specific legal threat — period data subpoenaed in abortion-related prosecutions — as a core motivation that justifies local-only architecture as a *structural protection, not a policy preference.* The PRD mentions this (Section 2) but frames it more abstractly. Neither FR nor NFR explicitly requires that this rationale be surfaced to users in the Info view or first-launch screen. FR-038/FR-039 cover privacy commitments and the developer manifesto generically; no requirement specifies that the legal risk angle (post-Dobbs relevance) must be explained to users anywhere in the app.

- **"Verifiable via Exodus Privacy" is absent from functional requirements.** The brief calls out Exodus Privacy by name as the specific community tool users can use to verify the no-internet-permission claim. The PRD mentions Exodus Privacy once in the Success Metrics table (Section 4) but there is no FR or NFR requiring the app to pass Exodus Privacy scanning or that the Info view reference it. This was a concrete differentiator in the brief and should either be an NFR or an explicit note in FR-038.

- **F-Droid as a first-class, named design priority is underrepresented.** The brief says F-Droid distribution is a *"first-class F-Droid build"* and names it as a key differentiator because F-Droid today has only three period trackers — all significantly limited. The PRD covers the F-Droid build in NFR-008 through NFR-010 but frames it as a distribution channel, not a design-driving priority. There is no requirement that F-Droid be tested independently, that the F-Droid listing metadata explicitly communicates the no-Google-services guarantee, or that F-Droid users be considered a distinct QA target.

- **Competitive positioning / "why this is different" has no traceability.** The brief's "What Makes This Different" section identifies six distinct differentiators: no internet permission (verifiable), permanently free, open source, F-Droid native, calendar-based predictions (no BBT), and cross-platform parity. Several of these do map to requirements, but two are entirely absent from the PRD as explicit requirements or constraints: (a) **no BBT required** — the brief explicitly frames calendar-based predictions (start/end dates only) as a deliberate design choice and UX differentiator; the PRD's F3 section defines how predictions work but never states the constraint that BBT input must not be required or offered, leaving room for scope creep; (b) **permanently free / no monetisation** — the brief explicitly names "no ads, no premium tier, no subscription" as a design constraint the developer accepts as a cost, not a trade-off; the PRD has no NFR or constraint capturing this.

- **Vision / long-horizon community aspiration is absent from the PRD.** The brief ends with a 2–3 year vision: Privacy Guides recommendation, digital rights organisation citations, active open-source community, community translators. The PRD's Success Metrics capture the near-term version (listed on Privacy Guides, positive community discussion) but drops the community-maintainer aspiration and the framing that the project should demonstrate something — "evidence that an essential health tool can be built and maintained without monetising the people who use it." This is a tone and values gap: the PRD reads as a product spec; the brief reads as a mission statement. The developer manifesto requirement (FR-039) should capture this, but the requirement text is thin ("explanation of why this project exists") and could produce a weak implementation without stronger guidance.

- **Symptom trend correlation is mentioned in the brief but only weakly covered.** The brief includes "visualise trends in... symptom pattern correlations with cycle phase" as a core loop item. FR-022 covers cycle length trends and FR-021 makes symptom entries accessible per day, but no FR explicitly requires a visualisation that overlays symptoms against cycle phase to reveal correlations. The user could see symptoms day-by-day and cycle length over time but never see, for example, that their headaches cluster in the luteal phase. This was named as a distinct visualisation in the brief.

- **Reminder lead times are specified in the brief but the FR has a gap.** The brief lists configurable lead times as "2 h, 6 h, 12 h, 1 day, 3 days before" and says reminders apply to "medications, supplements, or cycle events." FR-026 covers lead times for cycle event alerts (and matches the brief's list exactly) but FR-024 (medication/supplement reminders) specifies only "name and recurrence" — no lead time or advance notice requirement for medication reminders. If a user wants a 1-day-before reminder for a supplement, FR-024 as written does not guarantee that capability.

## Well-covered (brief confirmation that key points landed)

- Core cycle logging (start, end, bleeding intensity, edit/delete) is fully translated into FR-001 through FR-005.
- Symptom set (mood, cramps, headache, acne, appetite, free-form notes) maps exactly to FR-006 through FR-013.
- Predictions (next cycle, fertility window, cycle variation) are covered in F3 with the appropriate caveat that at least one complete cycle is required.
- App lock (PIN, password, biometric, fallback) is well-specified in F6.
- Local encrypted storage and no internet permission are captured as hard constraints in NFR-001 through NFR-006.
- F-Droid no-Google-services requirement is present in NFR-009 and NFR-010.
- English and French at launch is in NFR-013.
- Platform coverage (≥90% of active Android and iOS versions) is captured in NFR-011.
- Feature parity across all three distribution channels is captured in NFR-012.
- Opt-in notifications with permission requested only on first enable is captured in FR-028.
- First-launch privacy screen and no-account requirement are in F7.
- Health disclaimer (not a medical device, not contraception) is in NFR-017.
- V2 deferred items (export/import, chronic condition depth, community translations) match the brief's deferred list exactly.
- Counter-metrics (no engagement measurement, no contraception positioning) appear in Section 4 and match brief intent.
- Open questions table covers the main unresolved design decisions surfaced during brief creation.
