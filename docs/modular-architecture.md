# Modular ABAP architecture

The project uses separately activatable global ABAP classes and interfaces, not report-local domain classes or include-based pseudo-modularity. All files under src are canonical SAP repository object sources in abapGit format. The report is a thin selection-screen and dispatch entry point; three presentation controllers coordinate services, and a shared SALV class handles flat displays. The inventory contract is injected from the report instead of constructed by each controller. Domain calculations remain in services. The portable report is generated for a restricted sandbox and is not the maintained project architecture.

| Object | Responsibility | Main production-code dependencies |
| --- | --- | --- |
| ZIF_BD_TYPES | Shared data structures | None |
| ZIF_BD_INVENTORY | Read-only inventory contract | Types |
| ZCL_BD_DEMO_PROVIDER | Synthetic records | Inventory, types |
| ZCL_BD_ROLE_SEARCH | Role filtering | Inventory, types |
| ZCL_BD_MEMBERSHIPS | Composite relationships | Types |
| ZCL_BD_ASSIGNMENTS | Assignment validity and scope | Types |
| ZCL_BD_ROLE_COMPARE | Inventory differences | Types |
| ZCL_BD_MIGRATION | Single-scope preview | Types, assignments |
| ZCL_BD_BATCH_MIGRATION | Batch preview | Types, migration |
| ZCL_BD_DEMO_AUDIT | Demo decision lifecycle | Types, migration, assignments |
| ZCL_BD_TRANSPORT | Synthetic CTS evidence | Types |
| ZCL_BD_LANDSCAPE | Tree node model | Types, standard GUI node types |
| ZCL_BD_GUI_EXPLORER | Native tree/control lifecycle | Landscape, types, standard GUI/SALV |
| ZCL_BD_SELECTION | Typed UI selection and cross-mode validation | Shared types, batch and audit types |
| ZCL_BD_ALV | Shared flat SALV presentation | Standard SALV |
| ZCL_BD_UI_INVENTORY | Role, assignment, comparison and membership UI | Inventory contract, analysis services, selection, ALV |
| ZCL_BD_UI_MIGRATION | Single/batch preview and demo audit UI | Inventory contract, migration, batch, audit, selection, ALV |
| ZCL_BD_UI_TRANSPORT | Transport UI | Inventory contract, transport service, selection, ALV |
| ZBD_EXPLORER | Selection screen and mode dispatch | Provider, selection, UI controllers, optional GUI explorer |

ABAP Unit tests are in the owning global class's .clas.testclasses.abap source. Cross-module tests reside with the demo provider. All 84 existing scenarios are preserved and six selection-validation tests are added (90 total; 86 in the generated non-tree demo). Test-only dependencies may reference other modules; activate the complete package before running the suite.

## Installation in an approved SAP development sandbox

Prefer importing the package using abapGit if already approved and available. Otherwise create separate global interfaces/classes using SE24 or SE80 and the source-code editor if the installed SAP release supports it. Use a permitted namespace/package; do not overwrite existing objects. Create ZIF_BD_TYPES first, then ZIF_BD_INVENTORY, then the demo provider and the independent services, then migration, batch, audit, landscape and GUI explorer, then selection and ALV, then the three UI controllers, and finally ZBD_EXPLORER in SE38. Add test classes through the class test include and activate after all dependencies exist. Follow local transport and development rules. Exact editor availability, metadata import and activation are not verified; consult the local developer process if source-based creation is unavailable. The generated portable report remains the easiest optional standalone sandbox test and requires no extra objects.

## Developer workflow

Change canonical objects only. New services require an explicit module manifest entry, metadata and associated tests. Run python3 tools/check_modules.py, python3 tools/export_portable.py, and python3 tools/export_portable.py --check on the developer/CI side. CI parses the modular objects and standalone report separately. The user does not need Python or npm in SAP.

The single SAP package currently preserves existing deployment simplicity. Separate SAP subpackages can follow if useful; do not confuse physical repository objects with independent deployable services. No real SAP reads, authorization bypass, writes or RFC have been introduced. Live adapter work (#26/#8) follows this refactor.
