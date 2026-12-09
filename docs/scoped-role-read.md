# Scoped role read boundary

Issue #26 introduces a narrow exact-role read contract, separate from the synthetic bulk inventory interface. A request carries explicit SID, three-character client (including 000), and exact role name. No patterns, default client or implicit cross-client read. The response echoes the requested identity and has exactly one status:

| Status | Meaning |
| --- | --- |
| FOUND | Exactly one consistent role row |
| EMPTY | Authorized, successful lookup with no matching row (synthetic in current implementation) |
| DENIED | Access refused; role existence unknown |
| UNAVAILABLE | Target unavailable or not configured; role existence unknown |
| INVALID | Invalid request |
| ERROR | Adapter failure or inconsistent response; role existence unknown |

Only FOUND may carry data. The service validates echoed scope, exact role name, row count and role kind. An unexpected status, inconsistent row or class-based exception is converted to ERROR without returned data. No automatic fallback to another scope or bulk inventory on failures. The reader contract must report access denial or transport failure distinctly; it must not convert those to EMPTY. The service cannot independently certify an adapter's authorization checks.

The demo adapter recognizes only the three existing fictional scopes. It returns EMPTY for a missing role in a known scope and UNAVAILABLE for an unknown scope. It does not simulate real permissions; DENIED and inconsistent responses are exercised using a test double. Explicit SID/client/role queries in P_LIST (and optional tree mode) pass through the scoped boundary; broader synthetic searches still use the existing inventory provider. All migration, transport and audit modes remain synthetic.

## Next live step

No SAP table, RFC or authorization function is called by this implementation. A current-client reader would be a separate class using only approved local interfaces, with explicit target-side access checks and a sandbox-verified data contract. Never assume SE16N or PFCG access automatically authorizes a custom report. Do not select another client using cross-client SQL. RFC destinations must be approved and allowlisted separately (#8). Real adapter work is gated by SAP release and authorization verification (#7); no live mode is enabled here.

## Sandbox checks

P_LIST with DEV/100/DEMO_READER: one row. DEV/200/DEMO_TEAM: successful empty lookup. DEV/999/DEMO_READER: unavailable, no fallback. DEV/100/DEMO*: invalid. Clear system/client for a broader demo inventory search. Run ABAP Unit for the scoped service and demo adapter; all inputs are fictitious.

## Current-client candidate

The isolated branch for #30 adds a candidate local reader and pure policy; see [local SAP reader](local-sap-reader.md). It is not wired into the explorer or portable report and requires SAP approval and runtime validation before use.
