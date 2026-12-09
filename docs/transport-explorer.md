# Synthetic transport explorer

These are fictional CTS-like records, independent of the synthetic current-role inventory. They are not actual E070/E071 records, STMS data, or proof of a real migration. The provider defines source SID/client/request, release state, purpose, optional predecessor, object intentions and target SID/client with an explicit demo route position and recorded import outcome. The simplified intention (UPSERT/DELETE) is not an assertion that SAP object-list data exposes these semantics. No actual transport route is inferred.

## Report modes

- P_CTS: request overview, including target import evidence. P_REQ is an optional exact request number; P_SYS/P_CLNT are optional as a pair. Blank scope lists all records. NO_RECORD means no target records, not pending or successful. UNKNOWN indicates an unsupported import state.
- P_CTOBJ: object list, optionally filter exact P_REQ and P_ROLE and/or source pair. The rows describe synthetic role/composite intentions, not user assignments or complete SAP transport contents.
- P_CTCHK: explicit P_SYS/P_CLNT, P_REQ (deletion request), P_ROLE (old) and P_NEW (new). Checks distinct creation predecessor in the same scope, recorded release, expected old DELETE and new UPSERT single-role objects, matching contiguous demo route positions, exact target identity, successful recorded creation import at that target and earlier deletion target evidence. BLOCKED means inconsistent/missing evidence. MANUAL means the limited demo evidence matches, never approved or executable. It cannot prove deletion transport capture timing, chronology, actual authorizations, profile generation, replacement access, target state or correct real CTS behavior.

The fixture uses DEVK900001 (creation, DEV/100), DEVK900002 (deletion, DEV/100), DEVK900003 (open, DEV/200, no import record). The creation predecessor has QAS/100 IMPORTED and PRD/100 PENDING. The deletion has both PENDING. The route is illustrative only; actual CTS processes remain governed by approved SAP procedures.

## Sandbox acceptance

1. P_CTS with filters blank: five rows, including DEVK900003 NO_RECORD. Filter DEV/200, then DEVK900001.
2. P_CTOBJ with P_REQ=DEVK900001: DEMO_NEW and DEMO_TEAM. Search DEMO_READER: one DELETE object.
3. P_CTCHK with DEV/100, DEVK900002, DEMO_READER, DEMO_NEW: QAS/100 MANUAL, PRD/100 BLOCKED. Wrong old/new role or source scope blocks. Clear P_REQ and P_NEW before switching back to non-CTS modes.
4. Verify ALV export, return/re-entry and ABAP Unit in both report variants. Simulated failures and route edge cases are unit test fixtures, not configurable SAP connections.

No RFC, new database/DDIC objects, transport release/import, or SAP writes. No permission to use additional SAP transactions is assumed. The real adapter and its authorization checks remain a separate approved task.
