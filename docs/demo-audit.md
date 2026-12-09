# Simulated approval and audit

This is a scripted, single-execution demonstration, not a workflow server. The two actors DEMO_AUTHOR and DEMO_REVIEW are fictional labels; the actual SAP user is not authenticated as either of them. No approval grants authorization, satisfies a manual gate, or executes a change. The preview identifier DEMO-1 is local to this run only, not a globally unique identifier.

With P_PLAN and the normal preview inputs, set P_AUDIT. Leave P_DEC blank for submission only, or enter A (approve) or R (reject) and a synthetic P_REASON. P_SELF switches the decision actor to the submitting demo actor to demonstrate refusal. The input describes a scripted scenario, not an interactive review. After the preview ALV is left using Back, the report shows the separate history ALV. Export either table using standard ALV functions. No history is persisted beyond this run. Do not enter real names, ticket data or sensitive reasons.

The lifecycle stores a private copy of the exact ordered preview rows. It rejects empty, inconsistent, blocked or unknown-status snapshots. Only the distinct fictional reviewer can make a decision, with a nonempty reason, while OPEN. Recomputed preview rows must exactly equal the submitted snapshot; a difference marks it STALE. This detects changes to the preview representation only, not hidden changes to SAP authorizations or unrelated inventory. Successful decisions are terminal; later attempts are recorded as refused. REVIEW and MANUAL_GATE rows remain outstanding even after DEMO_APPROVED.

Events include local preview ID, sequence, UTC timestamp, system/client, old/new role, key date, fictional actor, state, reason and outcome detail. This is an exportable in-memory history, not a durable or tamper-resistant audit trail. The sequence, not timestamp precision, defines order. The returned history is a copy. Real approval, user identity, authorization, transport validation and persistence require a separately approved implementation.

## Sandbox acceptance

- DEV/100 DEMO_READER -> DEMO_NEW, 2026-01-01, P_AUDIT=X, P_DEC=A, P_REASON=Demo review: preview first, then SUBMITTED and DEMO_APPROVAL.
- Repeat with P_SELF=X: REFUSED, state OPEN. With P_DEC=R and P_SELF blank: DEMO_REJECTED.
- Existing target DEMO_TEAM: BLOCKED, attempted approval REFUSED. Blank reason with A: REFUSED.
- P_AUDIT without decision: only SUBMITTED. Clear audit fields when using other modes.
- ABAP Unit covers stale snapshots, repeated decisions, scope mismatches and defensive copies. Stale input is simulated by tests; the fixed demo provider cannot produce changing inventory interactively.
- Verify Back navigation, ALV export, return to selection screen and re-entry. No SAP object changes.
