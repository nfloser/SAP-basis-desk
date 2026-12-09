# SAP BasisDesk

Native ABAP administration workspace for SAP landscapes. Early development, synthetic read-only demo only.

The initial report `ZBD_EXPLORER` provides a native SALV inventory with optional exact system, client and role filters. It makes no RFC calls and changes no SAP data.

## Try in an approved sandbox

Use abapGit to import into a dedicated Z package, or create executable report ZBD_EXPLORER in SE38 and copy the source. Activate, run in SE38 and leave filters blank to see synthetic inventory. Run ABAP Unit in the development environment. The serialized objects and runtime behavior have not yet been verified in an SAP system. No transaction code is delivered yet.

See [architecture](docs/architecture.md) and [roadmap](docs/roadmap.md).

## Landscape navigation

Enable `P_TREE` on the selection screen in SAP GUI. Double-click a system or client in the left pane to narrow the results on the right. Double-click **All matching roles** to restore the initial search result. Client `100` under DEV and client `100` under QAS are separate scopes. The flat SALV view is the default.
