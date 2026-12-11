# Canonical SAP object installation order

Use only an approved development/sandbox package and namespace. Do not overwrite pre-existing SAP objects. Import the package with abapGit only if it is already approved and available. Otherwise create the global interfaces and classes in SE24/SE80 using the source-code editor if the installed release supports it, then create the executable report in SE38. The source and XML are abapGit repository representations; do not paste XML into an ABAP editor. The generated portable report is a separate, optional one-object smoke test, not the canonical installation.

The following order covers production-source dependencies. Test includes can reference later objects; add/activate those after all production objects exist. If a global class cannot be created or activated, record the exact message and stop; do not bypass authorization. No additional DDIC objects, custom dynpro, database or external tool are required for the synthetic package. Actual activation remains unverified.

1. `ZIF_BD_TYPES` — Shared role, membership, assignment and transport types. [Source](../src/zif_bd_types.intf.abap)
2. `ZIF_BD_INVENTORY` — Synthetic bulk inventory contract. [Source](../src/zif_bd_inventory.intf.abap)
3. `ZIF_BD_ROLE_READER` — Exact scoped role read contract. [Source](../src/zif_bd_role_reader.intf.abap)
4. `ZCL_BD_DEMO_PROVIDER` — Fictitious inventory implementation. [Source](../src/zcl_bd_demo_provider.clas.abap)
5. `ZCL_BD_ROLE_SEARCH` — Exact role search. [Source](../src/zcl_bd_role_search.clas.abap)
6. `ZCL_BD_MEMBERSHIPS` — Stored relationship analysis. [Source](../src/zcl_bd_memberships.clas.abap)
7. `ZCL_BD_ASSIGNMENTS` — Date and assignment analysis. [Source](../src/zcl_bd_assignments.clas.abap)
8. `ZCL_BD_ROLE_COMPARE` — Inventory difference analysis. [Source](../src/zcl_bd_role_compare.clas.abap)
9. `ZCL_BD_TRANSPORT` — Transport evidence model. [Source](../src/zcl_bd_transport.clas.abap)
10. `ZCL_BD_SCOPED_READ` — Fail-closed scoped read service. [Source](../src/zcl_bd_scoped_read.clas.abap)
11. `ZCL_BD_DEMO_ROLE_READER` — Synthetic exact-role adapter. [Source](../src/zcl_bd_demo_role_reader.clas.abap)
12. `ZCL_BD_MIGRATION` — Single-scope migration preview. [Source](../src/zcl_bd_migration.clas.abap)
13. `ZCL_BD_BATCH_MIGRATION` — Batch migration preview. [Source](../src/zcl_bd_batch_migration.clas.abap)
14. `ZCL_BD_DEMO_AUDIT` — Single-preview simulated review. [Source](../src/zcl_bd_demo_audit.clas.abap)
15. `ZCL_BD_ALV` — Shared flat SALV view. [Source](../src/zcl_bd_alv.clas.abap)
16. `ZCL_BD_SELECTION` — Typed selection and validation. [Source](../src/zcl_bd_selection.clas.abap)
17. `ZCL_BD_UI_INVENTORY` — Inventory presentation controller. [Source](../src/zcl_bd_ui_inventory.clas.abap)
18. `ZCL_BD_UI_MIGRATION` — Migration presentation controller. [Source](../src/zcl_bd_ui_migration.clas.abap)
19. `ZCL_BD_UI_TRANSPORT` — Transport presentation controller. [Source](../src/zcl_bd_ui_transport.clas.abap)
20. `ZCL_BD_LANDSCAPE` — Pure tree node identity and scope. [Source](../src/zcl_bd_landscape.clas.abap)
21. `ZCL_BD_ROLE_DETAIL` — Scoped role details. [Source](../src/zcl_bd_role_detail.clas.abap)
22. `ZCL_BD_ROLE_WORKSPACE` — Open role session state. [Source](../src/zcl_bd_role_workspace.clas.abap)
23. `ZCL_BD_DETAIL_COMPARE` — Stored detail difference analysis. [Source](../src/zcl_bd_detail_compare.clas.abap)
24. `ZCL_BD_NAVIGATION` — History and favorites. [Source](../src/zcl_bd_navigation.clas.abap)
25. `ZCL_BD_CHANGE_BASKET` — Session change basket. [Source](../src/zcl_bd_change_basket.clas.abap)
26. `ZCL_BD_BASKET_REVIEW` — Whole-basket simulated revision review. [Source](../src/zcl_bd_basket_review.clas.abap)
27. `ZCL_BD_REVISION_CTS` — Archived revision transport evidence. [Source](../src/zcl_bd_revision_cts.clas.abap)
28. `ZCL_BD_GUI_BASKET` — Basket and review presentation. [Source](../src/zcl_bd_gui_basket.clas.abap)
29. `ZCL_BD_DROP_SELECTION` — Validated pending drop selection. [Source](../src/zcl_bd_drop_selection.clas.abap)
30. `ZCL_BD_DRAG_PAYLOAD` — Typed session drag payload. [Source](../src/zcl_bd_drag_payload.clas.abap)
31. `ZCL_BD_GUI_DRAG` — Native drag/drop event adapter. [Source](../src/zcl_bd_gui_drag.clas.abap)
32. `ZCL_BD_GUI_EXPLORER` — Native explorer lifecycle and routing. [Source](../src/zcl_bd_gui_explorer.clas.abap)
33. `ZIF_BD_REMOTE_TRANSPORT` — Unconnected remote transport port. [Source](../src/zif_bd_remote_transport.intf.abap)
34. `ZCL_BD_REMOTE_ROUTER` — Tested scope allowlist and reply validation. [Source](../src/zcl_bd_remote_router.clas.abap)
35. `ZIF_BD_REVIEW_GATEWAY` — Unconnected review storage/identity contract. [Source](../src/zif_bd_review_gateway.intf.abap)
36. `ZCL_BD_REVIEW_TRANSITION` — Versioned review decision service. [Source](../src/zcl_bd_review_transition.clas.abap)
37. `ZCL_BD_EXECUTION_CURSOR` — Unconnected structural journal inspection. [Source](../src/zcl_bd_execution_cursor.clas.abap)

CI checks the order against project object references in canonical production files. This is a structural dependency check, not an SAP activation or semantic type check. Test classes are stored in the corresponding .clas.testclasses.abap files; use the class test include and run ABAP Unit after installing all objects. The optional GUI classes are part of the full package, not the standalone report.

After the [acceptance matrix](acceptance.md) succeeds, an authorized developer may create the report transaction ZBASISDESK using SE93 in accordance with local transport and naming rules. The transaction is not currently delivered or verified. The actual live adapter candidates remain outside main.

## Local readers and entry reports for the sandbox branch

The local readers are draft candidates for approved sandbox acceptance. Use the synthetic main branch or portable report for a demo-only installation. On this branch, activate the local report before the Explorer.

38. `ZIF_BD_MEMBERSHIP_READER` — Stored membership contract. [Source](../src/zif_bd_membership_reader.intf.abap)
39. `ZIF_BD_ASSIGNMENT_READER` — Exact assignment contract. [Source](../src/zif_bd_assignment_reader.intf.abap)
40. `ZCL_BD_LOCAL_ROLE_POLICY` — Pure scope and role mapping. [Source](../src/zcl_bd_local_role_policy.clas.abap)
41. `ZCL_BD_LOCAL_MEMBER_POLICY` — Pure membership mapping. [Source](../src/zcl_bd_local_member_policy.clas.abap)
42. `ZCL_BD_LOCAL_ASSIGN_POLICY` — Pure assignment mapping. [Source](../src/zcl_bd_local_assign_policy.clas.abap)
43. `ZCL_BD_LOCAL_ROLE_READER` — Native role read candidate. [Source](../src/zcl_bd_local_role_reader.clas.abap)
44. `ZCL_BD_LOCAL_MEMBER_READER` — Native membership read candidate. [Source](../src/zcl_bd_local_member_reader.clas.abap)
45. `ZCL_BD_LOCAL_ASSIGN_READER` — Native assignment read candidate. [Source](../src/zcl_bd_local_assign_reader.clas.abap)
46. `ZBD_LOCAL_CHECK` — Read-only local sandbox diagnostics. [Source](../src/zbd_local_check.prog.abap)
47. `ZBD_EXPLORER` — Explorer entry point and explicit local diagnostics launcher. [Source](../src/zbd_explorer.prog.abap)
