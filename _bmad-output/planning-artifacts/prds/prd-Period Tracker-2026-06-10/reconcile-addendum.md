# Reconciliation: brief/addendum.md

## Gaps (content in source, missing or weak in PRD)

- **Build-flavour requirement not explicit.** The addendum states a *distinct F-Droid build flavour* must exist as a named artefact in the build system, with all Google services stripped. NFR-009 captures the content constraint (no Firebase/FCM/Play Services) but does not state that a separate build flavour/variant is *required at the build-system level*. This is an architectural/NFR gap: if the team ships one build and strips Google APIs at runtime, they will violate F-Droid's reproducible-build and FOSS policies. A dedicated NFR (or note on NFR-009) should mandate a separate build variant as a hard requirement.

- **Device-change / backup pain point has no matching FR.** The addendum identifies "loss of data when changing devices — no backup path" as a top community pain point in existing privacy-first trackers. The PRD lists data export/import as V2 out-of-scope but provides no bridging requirement — not even a deferred FR, open question, or V1 placeholder. Given that this is the single most-cited practical complaint against the privacy-first alternatives the app is positioning against, the gap should at minimum be surfaced as a tracked V2 item with an explicit note on why V1 defers it, or as an open question about whether a device-local encrypted export belongs in V1.

- **No FR covering the "panic mode / decoy screen" consideration.** The addendum cites Euki's panic mode (decoy screen) as a notable feature in the competitive landscape. The PRD has no FR, open question, or explicit out-of-scope entry addressing this. For users in high-risk legal environments (the post-Dobbs context the addendum documents), the absence of a panic mode is a real gap relative to the stated privacy mission. This should at minimum be an open question or a documented V2 backlog item.

- **Post-Dobbs legal risk has no corresponding NFR or user-facing requirement.** The addendum presents a detailed legal-risk rationale for local-only architecture (subpoena exposure, data broker resale chains, the 2025 BMC Women's Health study statistic). The PRD reproduces this context in section 2 (The Problem) but does not translate it into a specific NFR or user-facing guarantee. Specifically missing: a requirement that the app produce *no persistent logs of sensitive data accessible outside the app sandbox*, and a requirement that the first-launch screen and Info view explicitly name the post-Dobbs legal context as part of the privacy explanation (not just a general "no internet" disclosure). FR-035 and FR-038 are too generic on this point.

- **Shallow symptom logging / chronic condition UX is deferred but under-scoped.** The addendum lists "shallow symptom logging (insufficient for PMDD, PCOS, endometriosis)" as a community pain point and a gap in existing privacy-first apps. The PRD defers deeper condition tracking to V2, which is reasonable, but the V1 symptom set (FR-006 through FR-011) is not evaluated against whether it is *sufficient* for users with these conditions to get baseline value, or whether V1 actively sets up V2 extensibility. There is no open question or assumption flagging this, and the V2 entry is a single bullet with no further definition. At minimum an open question should ask whether the V1 symptom set is viable for PMDD/PCOS users as a minimum viable log.

- **UI quality as a competitive differentiator has no NFR.** The addendum identifies "UI quality significantly below mainstream apps" as a pain point in existing privacy-first trackers and implicitly positions polished UX as a differentiator. The PRD has no NFR capturing a UX quality bar (e.g., design system requirement, minimum usability standard, visual parity aspiration with Flo/Clue as a subjective target). Without this, the requirement is unverifiable and the competitive insight from the addendum is lost.

## Well-covered (brief confirmation that key points landed)

- **No-internet-permission constraint** is correctly elevated to a hard architectural constraint in NFR-001, with the post-Dobbs rationale summarised in section 2.
- **SQLCipher encryption + Android Keystore / iOS keychain** are fully represented in NFR-005 and NFR-006.
- **Biometric lock with PIN/password fallback** maps cleanly to FR-031 and FR-032.
- **Local-only notifications / no FCM in F-Droid build** is captured in FR-027 and NFR-010.
- **Moving-average predictions algorithm (no external API)** is correctly scoped in F3 with FR-014 through FR-018 and confirmed in the F3 preamble.
- **Competitive landscape context** (Flo FTC settlement, Clue GDPR positioning, Drip/Euki/Periodical/Bluemoon comparison) is accurately summarised in section 2 and informs the target-user definition in section 3.
- **De-Googled Android sub-segment** is explicitly called out as a critical user segment in section 3.
- **Health disclaimer / not-a-contraception-method** is covered in NFR-017 and referenced in FR-035.
- **No account, no personal data collection** is captured in FR-037 and NFR-002.
- **F-Droid distribution at V1** is confirmed in NFR-008 and the success metrics table.
