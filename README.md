# SAP BasisDesk

Native ABAP administration workspace for SAP landscapes. Early development, synthetic read-only demo only.

The initial report `ZBD_EXPLORER` provides a native SALV inventory with optional exact system, client and role filters. It makes no RFC calls and changes no SAP data.

## Try in an approved sandbox

Use abapGit to import into a dedicated Z package, or create executable report ZBD_EXPLORER in SE38 and copy the source. Activate, run in SE38 and leave filters blank to see synthetic inventory. Run ABAP Unit in the development environment. The serialized objects and runtime behavior have not yet been verified in an SAP system. No transaction code is delivered yet.

See [architecture](docs/architecture.md) and [roadmap](docs/roadmap.md).

## Compare two clients

Enable `P_CMP`. Enter the left scope in `P_SYS` and `P_CLNT` and the right scope in `P_RSYS` and `P_RCLNT`. For example, DEV/100 versus QAS/100 shows a matching reader role and a team role found only on the left. Reverse the scopes to verify the right-only result. The comparison uses exact role names and compares their role kinds. Optional `P_ROLE` narrows the comparison to a single name. Unknown demo scopes report an error.
