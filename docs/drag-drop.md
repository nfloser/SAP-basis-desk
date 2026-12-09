# Native drag-and-drop staging shortcut

The optional P_TREE frontend supports COPY drag/drop of single-role leaves to a dedicated BASKET node under ALL. The drag handler uses standard CL_DRAGDROP and Simple Tree ON_DRAG/ON_DROP events; no set_registered_events registration is needed for these events. A typed payload includes the exact role identity and an owner reference unique to the handler instance. The pure selection model revalidates the filtered source mapping, single-role kind, duplicate identities and exact target. Wrong type, owner, source or target aborts. Nothing is added to the basket during a drop and the role is never moved in the tree.

A successful drop stores one pending source (a later successful drop replaces it). Right-click BASKET and select the explicitly named Stage action, then enter and confirm the target role in the existing synthetic popup. Cancel dropped role consumes the pending selection without staging. Canceling the target dialog also consumes the pending selection without changing the basket. Normal role context menu remains available. A failed drag configuration leaves the original tree untouched; if controls fail at display time use P_LIST fallback. No new custom dynpro, real role change or persistence.

## References

- [SAP Help – Defining Drag and Drop Events in the SAP Tree](https://help.sap.com/saphelp_snc70/helpdata/EN/23/c57794cfd211d2bda2080009b4534c/content.htm?no_cache=true)
- [SAP Help – Drag and Drop Events](https://help.sap.com/saphelp_em92/helpdata/en/4d/70c684a9e24cb2e10000000a42189c/content.htm?no_cache=true)

## Acceptance

Use approved classic GUI sandbox, P_TREE and synthetic data. Drag DEV/100 DEMO_READER onto BASKET, confirm no staged row before target entry, right-click BASKET and stage DEMO_NEW. Repeat with DEV/200 same role; exact scope remains distinct. Composite and system nodes cannot be dragged, role leaves are not drop targets. Cancel pending selection, replace pending with another valid role, cancel popup, and verify no mutation on invalid drops. Normal context menu remains available. Back/re-entry clears pending state. Confirm actual drag event signatures, frontend behavior and ABAP Unit via #7; static parser checks do not prove working GUI.
