# M1 native preflight — 2026-12-10

**NOT RUN in SAP.** This is a diagnostic route for the existing M1 gate (#7), not a new product feature or a replacement for full acceptance. The production objects under src and the generated portable report are unchanged. Baseline product source: 0e6d3932ad8f37016fb562d06c424a72145f37a5. Use the same reviewed revision for all files; do not mix versions.

## Download one revision

In [Repository checks](https://github.com/nfloser/SAP-basis-desk/actions/workflows/repository-checks.yml), open a passing run for `main` and download **basisdesk-m1-preflight** from its artifacts. Start with `INSTALL.md` in the archive. It names the exact source revision and gives the activation order and role-search test include. Keep that revision in the evidence record.

## 0. Environment check (no changes)

- Confirm approved sandbox/development client, permitted package, namespace, and developer access for SE24/SE80, SE38 and ABAP Unit. Do not use production or overwrite existing objects. If Z names already exist, ask the owner before changing names; global objects are referenced by their exact names.
- In SAP GUI use System > Status, inspect installed component versions and record SAP_BASIS release and support package. Record GUI release/patch from the available About dialog if accessible. Do not copy system IDs, real users, credentials or other internal information to the public repository.
- In SE24 display (do not change) CL_SALV_TABLE and verify that FACTORY and DISPLAY exist; inspect GET_DISPLAY_SETTINGS, GET_FUNCTIONS, GET_COLUMNS and their returned classes' used methods. Verify LVC_TITLE in SE11 if available. The production source [ALV class](../src/zcl_bd_alv.clas.abap) is the authoritative list of actual calls.
- Stop and record a permission, missing API or syntax error. Do not request elevated permissions merely to make the test pass.

## 1. Five global objects, then one small report

Optional staged diagnosis before the full portable report; useful if the latter fails. Create the production objects in the order below with the source-code editor of SE24/SE80 if available. XML metadata is for abapGit, not pasteable ABAP. No external tools, database or extra DDIC objects.

| Order | Object | Source | Expected |
| --- | --- | --- | --- |
| 1 | ZIF_BD_TYPES | [ABAP](../src/zif_bd_types.intf.abap) | Syntax check and activation |
| 2 | ZIF_BD_INVENTORY | [ABAP](../src/zif_bd_inventory.intf.abap) | Syntax check and activation |
| 3 | ZCL_BD_DEMO_PROVIDER | [ABAP](../src/zcl_bd_demo_provider.clas.abap) | Syntax check and activation |
| 4 | ZCL_BD_ROLE_SEARCH | [ABAP](../src/zcl_bd_role_search.clas.abap) | Syntax check and activation |
| 5 | ZCL_BD_ALV | [ABAP](../src/zcl_bd_alv.clas.abap) | Syntax check and activation |
| 6 | ZBD_M1_PROBE (diagnostic, not product) | [ABAP](../verification/zbd_m1_probe.prog.abap) | SE38 syntax check and activation |

Do not import the full provider test include at this stage: it also references membership, assignment and comparison classes. Add the [role-search test include](../src/zcl_bd_role_search.clas.testclasses.abap) to the class test include of ZCL_BD_ROLE_SEARCH and run ABAP Unit (four methods). The expected count is four passed, zero failed/skipped. Use the menu/action supported by the installed SAP release; record actual results. Do not remove tests from the final package. Add the provider integration tests only after their additional dependencies exist.

For a manual install, maintain the selection texts from INSTALL.md or the [probe text pool](../verification/zbd_m1_probe.prog.xml). Run ZBD_M1_PROBE in SE38:

| ID | Input | Expected |
| --- | --- | --- |
| P01 | P_ALL | Five synthetic roles, three distinct system/client pairs |
| P02 | P_READ | Three DEMO_READER rows in DEV/100, DEV/200, QAS/100 |
| P03 | P_DEV | Exactly DEV/200 DEMO_READER |
| P04 | P_MISS | Zero rows, no other role shown |
| P05 | Back, rerun P_ALL | Same five rows, no error or stale display |
| P06 | Export P_ALL (if allowed) | Five synthetic rows; no customer data |
| P07 | P_ZERO | Zero rows for explicit DEV/000; must not behave like an omitted client filter |
| P08 | P_SUITE (Run all search checks) | Five PASS lines with row counts 5, 3, 1, 0, 0 and a total of 5 of 5 checks passed |

The probe compares the complete ordered result with explicit expected fixture rows, including system, client, role and kind, before calling the canonical ALV class. P_ZERO protects against interpreting numeric-text client 000 as an omitted parameter. The expected rows are a test oracle, not another implementation of search. P08 runs the five search cases in a single list. Use P01 and P05 separately to check SALV display, Back and re-entry. Check export with P06 if approved. An empty ALV may have release-specific behavior; capture it. No actual SAP verification is implied by CI.

## 2. Continue with required M1 acceptance

After the optional preflight (or start directly here if only SE38 access is approved):

1. Run the existing [portable report](../portable/zbd_explorer.prog.abap) and native ABAP Unit, A01–A03. If the exact name is occupied, use a separately approved free report name; do not overwrite objects. The portable report contains later flat analysis modes; passing the small probe does not establish their compatibility.
2. Follow the [canonical object catalog](install-order.md), reusing the five already verified objects at the same revision. The full report references all connected GUI/analysis modules even if P_LIST is selected; do not paste it before those dependencies are activated. Defer the unconnected remote/review/execution contracts (catalog entries 33–37 at the pinned baseline), and the native reader draft #59. Those are not needed for the explorer.
3. Run native activation/ABAP Unit and landscape acceptance (A12–A14). At the pinned baseline, 33 connected production objects remain after excluding the five unconnected integration objects. The full report still requires all 32 connected global dependencies. Record each activation result separately. Use the actual declared test counts below; omitted tests are deferred, not passed. The full-package count applies only when all required objects/test includes are installed.
4. Verify the approved transaction separately (A21), then later scenarios only after M1 is accepted. An independent reviewer should inspect actual source/API compatibility and native evidence before accepting the milestone. No new features before M1.
5. For any failure: record exact redacted error, class/method or report line, tested revision, component version, reproduction and expected result. One focused correction PR, then re-run the native failed check. Do not rewrite the whole project based on an unverified hypothesis.

## Native test counts at the pinned baseline

| Scope | Declared methods | Native execution status |
| --- | ---: | --- |
| Minimal role search class | 4 | Not run |
| Standalone portable report | 104 | Not run |
| Connected modular demo (33 production objects) | 217 | Not run |
| Complete canonical repository (38 production objects) | 291 | Not run |

These are separate suites/overlapping scopes, not additive. The 74 deferred methods belong to the unconnected remote router (23), review transition (26) and execution cursor (25). The full off-stack suite has executed 291 methods, but that is not native evidence. For staged testing, don't paste the test includes of the deferred modules and don't record them as passed. Verify actual counts in SAP; investigate missing/skipped methods.

## Native GUI API compatibility checklist

Source inspection identified the following high-risk standard dependencies that CI cannot execute. Check the signatures in SE24/SE37 and DDIC in SE11 only in the approved sandbox. A documented method name alone does not establish compatibility of parameters or behavior in the installed release. Do not change standard SAP objects. Check the SALV baseline first, and the remaining groups only before activating their dependent modules.

| Source | Inspect locally | Runtime evidence |
| --- | --- | --- |
| [Shared SALV](../src/zcl_bd_alv.clas.abap) | CL_SALV_TABLE factory/display, display settings/functions/columns; LVC_TITLE | P01–P07 |
| [Native explorer](../src/zcl_bd_gui_explorer.clas.abap) | CL_GUI_SIMPLE_TREE constructor, ADD_NODES, SET_REGISTERED_EVENTS and node double-click/context-menu events; MTREESNODE and CNTL_SIMPLE_EVENTS | A14 tree filtering and lifecycle |
| [Native explorer](../src/zcl_bd_gui_explorer.clas.abap) | CL_GUI_TOOLBAR ADD_BUTTON, DELETE_ALL_BUTTONS, FUNCTION_SELECTED event; UI_FUNC, ICONQUICK; splitter container row/column sizing and CL_GUI_CFW FLUSH | A15/A16, resize, return and re-entry |
| [Drag adapter](../src/zcl_bd_gui_drag.clas.abap) | CL_DRAGDROP ADD and GET_HANDLE, ON_DRAG/ON_DROP event payload and MTREESNODE-DRAGDROPID | A18, later acceptance |
| [Basket view](../src/zcl_bd_gui_basket.clas.abap) | CL_CTMENU ADD_FUNCTION, POPUP_GET_VALUES with SVAL, CL_SALV_TABLE SET_SCREEN_POPUP and REFRESH | A17/A19/A22/A23, later acceptance |

All signatures and runtime checks are currently unconfirmed. Keep an actual error attached to a specific remediation issue; don't remove controls or broaden permissions merely to get a green result. Verify the flat fallback independently if the native UI is unsupported.

## Public API documentation cross-check (not installed-release evidence)

The public SAP Help documents the Simple Tree double-click/context-menu event family, `ADD_NODES` with its parent/relationship and drag/drop fields, and the Toolbar `FUNCTION_SELECTED` event and `ADD_BUTTON` method. These are useful references for the local signature checks above, not proof of the installed API or actual GUI behavior:

- [SAP Help — Events of the Simple Tree (7.31)](https://help.sap.com/docs/SAP_NETWEAVER_731_BW_ABAP/70396d7dec4c4f19b9ca3b2e47559d12/4d8314ae664314aee10000000a42189c.html?version=7.31.30)
- [SAP Help — add_nodes (7.01)](https://help.sap.com/docs/SAP_NETWEAVER_701/6f42a41b6c4b10149b75a7da3b0b1ff5/4d8095967c702c5ce10000000a42189c.html?locale=en-US&state=PRODUCTION&version=7.01.26)
- [SAP Help — Toolbar events](https://help.sap.com/docs/ABAP_PLATFORM_NEW/70396d7dec4c4f19b9ca3b2e47559d12/4d803c7f095114afe10000000a42189c.html)
- [SAP Help — add_button](https://help.sap.com/saphelp_gbt10/helpdata/en/4d/7c45b819a00f88e10000000a42189b/content.htm?no_cache=true)

Review priority: initial control construction and cleanup after partial initialization; event registration and callback signatures; empty table behavior and return/re-entry. The error branch immediately after the outer splitter constructor in the current explorer returns before explicit cleanup. Whether a failed constructor leaves frontend resources in this environment needs native testing. Record the exact behavior if reproducible; do not mark it as a confirmed runtime defect. The flat SALV preflight does not exercise any of these GUI paths.

## Evidence template

Copy into a private work note or sanitized #7 comment. **Do not post customer-specific details or screenshots to the public repository.**

| Field | Actual |
| --- | --- |
| Tested source revision | Not recorded |
| SAP_BASIS release / support package | Not recorded |
| SAP GUI release / patch | Not recorded |
| Sandbox/package approval confirmed | Not recorded |
| SE24/SE80/SE38 and ABAP Unit available | Not recorded |
| Object activation (each object, exact redacted error) | Not run |
| Native role search tests (executed / passed / failed / skipped) | Not run |
| P01–P08 | Not run |
| A01–A03 portable | Not run |
| A12–A14 modular and tree | Not run |
| A21 transaction | Not run |
| Independent review evidence | Not recorded |

No official release or live integration is authorized by this preflight. The only extra SAP object is a diagnostic report, optional and separate from the canonical package.
