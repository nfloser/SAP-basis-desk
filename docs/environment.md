# Environment and compatibility contract

## Supported delivery goal

Classic SAP GUI, including remotely hosted GUI sessions. Canonical project: global ABAP classes and interfaces with a report entry point and standard ALV. The generated standalone report is an optional quick test without extra repository objects. No custom DDIC objects, screen painter, database tables, installed external software, frontend framework, extra server or RFC configuration required for the synthetic demo. abapGit is optional, not assumed to be installed. The optional Control Framework tree requires standard GUI controls and must be tested in the actual GUI. Flat SALV is the default.

## What is not verified

The exact SAP_BASIS support package, frontend version, availability of individual class methods, developer authorizations, namespace and package policy are not known. The ABAP parser target is provisionally 7.40 SP08; it does not verify installed SAP APIs or GUI runtime behavior. Never use a production system for initial activation or synthetic tests. No real data, local credentials, internal role names or system identifiers belong in the repository. No direct writes to authorization tables. Real cross-client access requires approved target-side authorizations and basis-maintained RFC destinations; do not assume permissions to configure these. Creation of a permanent Z transaction, transports, and live changes remain separate approval gates.

## Selection-screen labels

The modular report ships selection texts in the repository master language (English) in its abapGit program metadata. For changes to canonical selection-screen fields, update their matching `S` entries in the report XML. CI checks the field keys and rejects missing, stale, duplicate or empty labels. If you paste only the portable ABAP source, maintain those separately in SE80 under **Goto → Text Elements → Selection Texts**. Use the KEY and ENTRY pairs from the [report metadata](../src/zbd_explorer.prog.xml), skip P_TREE for the portable report, then save and activate the text elements. Enter the source system/client in P_SYS and P_CLNT. Use P_RSYS and P_RCLNT for the right side of a comparison, and P_NEW for a simulated role change. Clear the right-side and target fields when switching to a mode that does not use them.

## Native local reader scope check

On the sandbox candidate, switch from **Preview multiple clients** to **Read local SAP data** with an entry still present in **System/client (SID/NNN)** (`S_SCOPE`). Leave `P_SYS`, `P_CLNT`, `P_RSYS` and `P_RCLNT` blank. Execute and verify that the Explorer asks you to clear the scope filters without opening `ZBD_LOCAL_CHECK`. Clear the multiple-selection list, execute again and verify that the local report opens for the signed-in system and client. Repeat with a saved variant containing an entry in the multiple-selection list.

## Manual installation and test checklist

1. In an approved development/sandbox client, open SE38, create an executable report named ZBD_EXPLORER using the allowed package (local $TMP if permitted). Use the full source from portable/zbd_explorer.prog.abap first. Do not overwrite an existing report; if the name is occupied, use an approved free name and adjust REPORT accordingly. For the optional tree and modular package test, install the global classes/interfaces and report according to [object installation order](install-order.md). The canonical report alone no longer contains its dependencies. Save, syntax check, activate. If blocked, record the exact message and SAP_BASIS release; do not alter system configuration or bypass permissions.
2. Execute P_LIST with all scope filters blank. Five demo roles in three scopes. Search DEMO_READER (three roles). Check export and Back.
3. Optional full-source test: execute P_TREE with blank filters. Double-click DEV/100 (two), DEV/200 (one), QAS/100 (two), ALL (five). Repeat after filtering DEMO_TEAM and with zero matches. Verify Back and re-entry. If tree is unavailable, use P_LIST; record the error rather than installing software.
4. Execute P_USAGE for DEMO_READER globally (two memberships), QAS/100 (one), DEV/200 (zero). Execute P_MEMB for DEMO_TEAM (one).
5. Execute P_CMP, DEV/100 vs QAS/100: DEMO_READER MATCH, DEMO_TEAM LEFT ONLY, DEMO_REVIEW RIGHT ONLY. Reverse scopes. Clear comparison target fields before changing mode.
6. Execute P_ASSIGN for DEMO_READER at 2026-01-01 (four records, one expired, one composite origin). Query DEMO_USER02 (two). Clear user filter before leaving assignment mode. Verify scope and date validation.
7. Run ABAP Unit using the development environment's supported menu. Record actual results. Run GUI smoke scenarios and export without real data. Only then consider a permanent transaction through the responsible developers.

The portable source is generated from the canonical global repository objects and report, omitting the optional native GUI/workspace/basket modules and associated tests. The flat selection-screen analysis, simulation and transport modes and their tests are retained. The developer-side Python exporter and GitHub CI are not SAP runtime requirements. Use the already generated file without installing anything. If the portable report itself does not activate, record the exact syntax or authorization error rather than assuming compatibility.

8. Test P_PLAN in both variants using the [migration preview scenarios](migration-preview.md). Clear P_NEW before switching back to other modes. No additional authorization or SAP configuration is needed beyond the existing report sandbox prerequisites.

9. Test scripted P_AUDIT scenarios in both reports using [demo audit](demo-audit.md). No database, additional authorization or installation is required beyond report sandbox prerequisites.

10. Test P_BATCH using the standard multiple-selection dialog and [batch preview](batch-preview.md). No additional SAP configuration is required beyond report sandbox prerequisites.

11. Test P_CTS, P_CTOBJ and P_CTCHK using [transport explorer](transport-explorer.md); no extra configuration or transactions are required for synthetic data.

12. Test the optional native [role detail workspace](role-detail-workspace.md), including exact scoped role selection, right-click menu, stale-detail clearing, resizing and Back/re-entry. The portable report does not include these GUI features.

13. Test the [open-role workspace](open-role-workspace.md), toolbar selection, close, two-role inspection and reset. Actual native toolbar behavior is unverified.

14. Verify [change basket](change-basket.md) staging, cancellation, collision handling and removal in the approved GUI sandbox.

15. Test [drag-and-drop staging](drag-drop.md) and fallback on the installed GUI; no actual change is executed.

16. Verify [whole-basket simulated review](basket-review.md), mutation invalidation, refusal, history and export in the approved sandbox.

17. Use the consolidated [acceptance matrix](acceptance.md) to record actual outcomes, including Differences and navigation/favorites. Do not mark an unexecuted check passed.
