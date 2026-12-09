# M1 native preflight — 2026-12-10

**NOT RUN in SAP.** This is a diagnostic route for the existing M1 gate (#7), not a new product feature or a replacement for full acceptance. The production objects under src and the generated portable report are unchanged. Baseline product source: 0e6d3932ad8f37016fb562d06c424a72145f37a5. Use the same reviewed revision for all files; do not mix versions.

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

Run ZBD_M1_PROBE in SE38:

| ID | Input | Expected |
| --- | --- | --- |
| P01 | P_ALL | Five synthetic roles, three distinct system/client pairs |
| P02 | P_READ | Three DEMO_READER rows in DEV/100, DEV/200, QAS/100 |
| P03 | P_DEV | Exactly DEV/200 DEMO_READER |
| P04 | P_MISS | Zero rows, no other role shown |
| P05 | Back, rerun P_ALL | Same five rows, no error or stale display |
| P06 | Export P_ALL (if allowed) | Five synthetic rows; no customer data |

The probe compares observed row count to the expected count and uses the canonical ALV class. Still check identity, contents, Back and export manually. An empty ALV may have release-specific behavior; capture it. No actual SAP verification is implied by CI.

## 2. Continue with required M1 acceptance

After the optional preflight (or start directly here if only SE38 access is approved):

1. Run the existing [portable report](../portable/zbd_explorer.prog.abap) and native ABAP Unit, A01–A03. If the exact name is occupied, use a separately approved free report name; do not overwrite objects. The portable report contains later flat analysis modes; passing the small probe does not establish their compatibility.
2. Follow the [canonical object catalog](install-order.md), reusing the five already verified objects at the same revision. The full report references all connected GUI/analysis modules even if P_LIST is selected; do not paste it before those dependencies are activated. Defer the unconnected remote/review/execution contracts (catalog entries 33–37 at the pinned baseline), and the native reader draft #59. Those are not needed for the explorer.
3. Run native activation/ABAP Unit and landscape acceptance (A12–A14). With the five future integration objects excluded, some tests are deferred, not passed. The full-package test count must be recorded only when all required objects/test includes are installed.
4. Verify the approved transaction separately (A21), then later scenarios only after M1 is accepted. An independent reviewer should inspect actual source/API compatibility and native evidence before accepting the milestone. No new features before M1.
5. For any failure: record exact redacted error, class/method or report line, tested revision, component version, reproduction and expected result. One focused correction PR, then re-run the native failed check. Do not rewrite the whole project based on an unverified hypothesis.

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
| P01–P06 | Not run |
| A01–A03 portable | Not run |
| A12–A14 modular and tree | Not run |
| A21 transaction | Not run |
| Independent review evidence | Not recorded |

No official release or live integration is authorized by this preflight. The only extra SAP object is a diagnostic report, optional and separate from the canonical package.
