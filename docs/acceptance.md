# Integrated synthetic demo acceptance

**Status: implementation preview on main, runtime not tested.** This is the release gate for the current synthetic feature set, not a claim that SAP integration is complete. Check the exact commit, SAP_BASIS/support package, SAP GUI version and approved package before installation. Use only a permitted development/sandbox client and fictitious data. Do not paste credentials, internal role names or system identifiers into GitHub.

## Execution sequence

| ID | Scenario | Expected result | Actual |
| --- | --- | --- | --- |
| A01 | Portable report: SE38 syntax check, activate | No syntax/activation error | Not run |
| A02 | Portable P_LIST blank / DEMO_READER | 5 roles / 3 roles | Not run |
| A03 | Portable ABAP Unit | All declared portable scenarios executed and pass | Not run |
| A04 | P_USAGE DEMO_READER / P_MEMB DEMO_TEAM | 2 parent relations / 1 member | Not run |
| A05 | P_CMP DEV/100 vs QAS/100 | Reader match; team left only; review right only | Not run |
| A06 | P_ASSIGN DEMO_READER at 20260101 | 4 stored assignments, 1 expired | Not run |
| A07 | P_PLAN DEV/100 DEMO_READER to DEMO_NEW; then DEMO_TEAM | Preview; collision blocked | Not run |
| A08 | P_AUDIT approve, reject, self-review | Fictional decisions and refusal; no execution | Not run |
| A09 | P_BATCH three scopes, then collision | Scoped steps or blocked/held only | Not run |
| A10 | P_CTS/P_CTOBJ/P_CTCHK | Synthetic transport evidence; QAS manual / PRD blocked | Not run |
| A11 | Scoped P_LIST DEV/100 known, DEV/200 missing, DEV/999 unavailable | FOUND, EMPTY, unavailable error, no fallback | Not run |
| A12 | Full modular install by install-order.md; activate all objects | All production objects and test includes activated | Not run |
| A13 | Full package ABAP Unit | All declared full scenarios executed and pass | Not run |
| A14 | P_TREE: system/client/role selection; filter; Back and re-entry | Exact scope, detail cleared on parent, clean controls | Not run |
| A15 | Open roles and switch, close, inspect two, Differences | Distinct same-name identities, correct stored-detail markers | Not run |
| A16 | History and favorites | Back/forward, branch truncation, scoped favorites, reset | Not run |
| A17 | Stage DEV/100 and DEV/200; collision in QAS; remove | Separate item IDs, all-held then restored proposals | Not run |
| A18 | Drag/drop single role to basket, cancel or confirm | Pending source only until explicit target confirmation | Not run |
| A19 | Submit basket, self-review, approve, mutate, submit and reject | Refusal, fictional decision, STALE, new revision, history retained | Not run |
| A20 | SALV export, resizing, unsupported GUI control fallback | Export where supported; no stale data; P_LIST remains available | Not run |
| A21 | Approved SE93 transaction ZBASISDESK | Only after installation approval; opens report | Not run |
| A22 | Inspect revision 1 after submitting revision 2; attempt a decision; return current | Original rows and export revision metadata retained; editing/decisions refused in archive view; current state intact | Not run |

See individual feature documents for exact inputs: [environment](environment.md), [migration](migration-preview.md), [batch](batch-preview.md), [transport](transport-explorer.md), [role details](role-detail-workspace.md), [open roles](open-role-workspace.md), [differences](detail-differences.md), [navigation](navigation.md), [basket](change-basket.md), [drag/drop](drag-drop.md), [basket review](basket-review.md).

| A23 | Inspect CTS evidence for archived DEV/100 and DEV/200 items | QAS MANUAL, PRD BLOCKED; DEV/200 missing evidence; archive unchanged | Not run |

## Evidence to record under #7

- Tested commit, anonymized environment/version, permitted package and installation method.
- Syntax/activation outcome and actual ABAP Unit executed/pass/fail/skipped counts (not declarations).
- Each acceptance scenario outcome, exact error messages with private information redacted, and any reproducible issue.
- Actual GUI event and control signatures, export and cleanup behavior, and transaction approval.
- Any unsupported optional function remains open, not silently reported as passed. If portable fails, fix before expanding; if optional controls fail, retain flat mode and track the fix.

## Outside the synthetic release gate

Approved local read candidates #31/#33/#35 require local DDIC, standard API, authorization and privacy acceptance. RFC provider #8 requires an approved allowlisted destination and target-side enforcement. Persistent audit, real identities, actual approvals and execution/CTS integration require separate approved architecture and operating procedures. Native tabstrip, persistent favorites and arbitrary multi-object drag/drop are not delivered by the toolbar/session prototype. No official release before required runtime acceptance. Never infer authorization or compatibility from green GitHub checks.
