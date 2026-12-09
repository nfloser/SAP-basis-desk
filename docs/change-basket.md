# Session change basket (synthetic only)

P_TREE has a fourth pane with the continuously recomputed basket preview. Right-click a single role, select Stage demo migration, enter an exact fictional target role (up to 30 characters), confirm; cancel leaves state unchanged. Remove from change basket uses the exact source SID/client/role. The existing scoped migration planner performs all checks, preserving validity dates and manual CTS gates. Item ID and local step number identify each row. Duplicate identical requests are idempotent; competing targets, chains and cycles in one scope are refused. Different scopes are independent. If any item fails preflight, the entire basket shows only BLOCKED and HELD diagnostics. No approval or execution is implied. Limit 50 staged items; session reset on exit. No persistence or actual SAP data. Popup uses SVAL-VALUE metadata, not role table selection or F4 against real role data. Actual popup/ALV compatibility requires sandbox verification.

## Acceptance

- Stage DEV/100 DEMO_READER -> DEMO_NEW and DEV/200 DEMO_READER -> DEMO_NEW; verify two item IDs and expired history on DEV/200.
- Stage QAS/100 DEMO_READER -> DEMO_REVIEW; all others HELD, target collision BLOCKED. Remove QAS item, verify proposals return.
- Duplicate staging, conflicting new role, invalid target, cancel, composite source, parent navigation, re-entry and empty basket; no state corruption.
- Run ABAP Unit for basket; actual frontend and runtime validation #7. The portable report excludes GUI modules. No drag/drop or real writes.
