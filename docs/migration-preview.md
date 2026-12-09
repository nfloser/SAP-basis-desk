# Migration preview (synthetic only)

The first change-set slice is a deterministic single-role migration preview for one explicitly selected system/client. No changes are executed or persisted. It does not evaluate actual authorization contents, profile generation, transport status or permissions. It never certifies readiness.

Input: P_PLAN, P_SYS, P_CLNT, P_ROLE (old), P_NEW (new), P_DATE (key date). Clear P_USER and comparison target fields. Use synthetic names only.

Preflight blocks the entire proposal for an absent/non-single/ambiguous source, an existing target, identical names, invalid key date, dangling target references, missing composite parent, unexpected parent references or malformed assignment data. Blocked previews contain only diagnostics; no proposed steps.

For an eligible demo input, plan rows distinguish PREVIEW (proposed), REVIEW (requires investigation), and MANUAL_GATE (never satisfied automatically). Direct active/future assignments retain original intervals; expired direct assignments are recorded for review, not reactivated. Composite-derived records are reviewed and never copied as direct assignments. The proposal does not infer a specific composite origin. Approval and verification must be external. CTS creation and deletion checks are separate gates, and deletion transport preparation precedes any deletion. Exact transport routing and local user-assignment process are deliberately not inferred from synthetic inventory. Old links and role retirement remain manual gates, not executable instructions.

Every row includes system, client, old/new role, key date, ordered step number and status. Export the ALV if a record of the preview is needed. This is not a persistent or tamper-resistant audit log; no approver identity or transport identifier is captured in this slice. Later issue work will cover audit lifecycle and approvals without bypassing SAP authorizations.

## Sandbox acceptance

- DEV/100 DEMO_READER -> DEMO_NEW, 2026-01-01: 11 ordered rows, including DEMO_TEAM membership, DEMO_USER01 direct assignment with original dates, DEMO_USER02 inherited review. Verify new access before CTS deletion gate; deletion remains manual.
- DEV/200 same role pair: expired direct assignment review, no ADD_DIRECT.
- DEV/100 DEMO_READER -> DEMO_TEAM: only BLOCKED diagnostics.
- QAS/100 DEMO_TEAM -> DEMO_NEW: source missing; blocked.
- Repeat identical query; rows identical. No changes to any SAP object. Run ABAP Unit and inspect portable and full report output.
