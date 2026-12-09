# Role detail workspace

The optional P_TREE mode remains a native SAP GUI Control Framework workspace. Left: system/client/role tree. Right top: filtered role inventory. Right bottom: selected role detail, stored membership links in either direction and synthetic assignment records at the selected key date. The existing P_LIST and portable report are unchanged.

Role leaf keys are generated from a sorted set of exact system/client/role identities, not from truncated names. Duplicate identities cause the tree to fall back to the flat list. The leaf map is rebuilt on each report execution, not persisted. A role double-click or its native context menu action Role details selects exactly that role and populates the detail pane. Show client inventory restores the filtered inventory for that exact client and clears details. Double-clicking any system/client/root node clears details too. Unknown nodes/functions are ignored. Full provider snapshots support relationship diagnostics even when the visible role list is filtered; the role list itself never expands beyond the original search result. All data is synthetic.

ZCL_BD_LANDSCAPE owns tree node identity; ZCL_BD_ROLE_DETAIL owns scoped detail calculation and reuses membership and assignment services. ZCL_BD_GUI_EXPLORER handles GUI control lifecycle and event routing only. The report passes the provider and date. Details use ROLE, MEMBER, WHERE_USED and ASSIGNMENT row categories, existing relationship/validity statuses and explicit system/client/role columns. No hardcoded column labels or new DDIC objects.

Native event contract: [SAP Help - Events of the Simple Tree](https://help.sap.com/docs/SAP_NETWEAVER_731_BW_ABAP/70396d7dec4c4f19b9ca3b2e47559d12/4d8314ae664314aee10000000a42189c.html?version=7.31.30), [Context Menu](https://help.sap.com/docs/abap_platform_new/70396d7dec4c4f19b9ca3b2e47559d12/4d714c86130f74dbe10000000a42189c.html). Actual SAP GUI compatibility and event dispatch remain unverified.

## Sandbox acceptance

- P_TREE with blank filters and P_DATE=20260101: expand ALL, DEV, client 100; double-click DEMO_READER. Top table contains one role; bottom shows one summary, DEMO_TEAM where-used and two assignment records.
- Choose DEV/200 DEMO_READER: one summary, one expired assignment; no DEV/100 or QAS data. QAS/100 DEMO_READER shows only its QAS relationship and assignment.
- QAS/100 DEMO_REVIEW shows a member relation and no unrelated users. Right-click a leaf and choose Role details / Show client inventory; verify selection and clearing.
- Filter DEMO_READER: only three role leaves, relationships can still identify DEMO_TEAM/DEMO_REVIEW; client navigation never restores roles excluded by the original filter.
- Select root/system/client after a detail view; bottom clears. Test Back, re-entry, empty results, invalid date, splitter resizing and flat fallback. If any control/event is unsupported, use P_LIST and record the precise message. No installation or permissions workaround.
- Run ABAP Unit for landscape and role details. Parser CI is not runtime verification. Live adapters remain separate branches.

A tab-like toolbar switcher and two-role inspection extend this workspace; see [open role workspace](open-role-workspace.md). Native tabstrips and drag-and-drop are not included. No transport execution, live SAP access or new dependencies outside standard classic GUI.

The landscape model uses its own 12-character node keys and 30-character labels; only the native GUI layer maps these to MTREESNODE. Malformed role/scope identities or unsupported role kinds refuse the entire tree. Exact original role identities remain in the leaf map.
