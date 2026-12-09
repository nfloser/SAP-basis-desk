# Session-local open role workspace

P_TREE adds a native SAP GUI toolbar above the inventory/detail panes. Double-click or Role details opens a role, or switches to an already open one. Buttons show SID/client and role; an asterisk marks the active role. The full identity remains in the tables. The workspace holds at most five open roles (a prototype usability limit, not a SAP constraint). Closing the active role via the toolbar returns to the filtered root inventory. The leaf context menu Close open role closes that role and returns to its filtered client inventory. Navigation to system/client/root clears the active view and details without closing open roles. No persistence across report executions.

Inspect two roles is enabled only with exactly two open entries. It shows the two exact inventory rows and both sets of scoped details in open order, at the same report key date. The result retains system/client/role and category on every row; this is a combined inspection list, not side-by-side columns or an automatic difference algorithm. No claim about effective permissions. The role-detail service builds both sets atomically: a missing/ambiguous second role or duplicate selection returns no combined rows. Invalid detail generation leaves the previous view intact. Unknown toolbar codes are ignored; the session model rejects duplicate identities, key collisions and over-limit opens without changing prior state.

The workspace class has no GUI references. The GUI controller creates and frees the toolbar and dispatches events; the model owns the session state. Standard CL_GUI_TOOLBAR button switcher is used rather than a new dynpro/Tabstrip; no custom screen, DDIC or new runtime tool is required. This is a tab-like switcher, not native tabs. Classic GUI API reference: [SAP toolbar events](https://help.sap.com/docs/ABAP_PLATFORM_NEW/70396d7dec4c4f19b9ca3b2e47559d12/4d803c7f095114afe10000000a42189c.html). Actual frontend availability and behavior must be tested.

## Sandbox acceptance

- Open DEV/100 DEMO_READER and DEV/200 DEMO_READER. Switch buttons; different scopes and assignment intervals must stay separate. Reopen one role; no duplicate.
- Inspect two roles: both selected inventory rows and both scoped detail sets. Open a third role; inspect disabled. Close via context menu and inspect again.
- Navigate to a parent: details clear but open buttons remain. Close active from toolbar; filtered root restored. Switch via toolbar after navigating root.
- Open all five demo roles. The pure model tests the sixth-entry refusal (fixture contains only five). Back/re-entry resets workspace. Try filtered and empty inventory, resizing and control failure; use P_LIST fallback.
- Run ABAP Unit for workspace model; no SAP data or control calls in those tests. Runtime and UI verification remain #7.

No live SAP reader is wired in, no drag-and-drop, change basket or execution. Portable report excludes the optional GUI and workspace class/tests and remains unchanged.
