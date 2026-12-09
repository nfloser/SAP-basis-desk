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
| ZCL_BD_ROLE_DETAIL | Scoped role relationship and assignment detail | Types, memberships, assignments |
| ZCL_BD_ROLE_WORKSPACE | Session-local open roles and active identity | Types |
| ZCL_BD_GUI_EXPLORER | Native tree/control lifecycle and context menu | Landscape, role detail, role workspace, inventory, standard GUI/SALV |
| ZCL_BD_SELECTION | Typed UI selection and cross-mode validation | Shared types, batch and audit types |
| ZCL_BD_ALV | Shared flat SALV presentation | Standard SALV |
| ZIF_BD_ROLE_READER | Exact scoped role read contract | Shared types |
| ZCL_BD_SCOPED_READ | Validate query and response | Role reader contract |
| ZCL_BD_DEMO_ROLE_READER | Synthetic scoped reader | Inventory, role search, scoped validation |
| ZCL_BD_UI_INVENTORY | Role, assignment, comparison and membership UI | Inventory contract, analysis services, selection, ALV |
| ZCL_BD_UI_MIGRATION | Single/batch preview and demo audit UI | Inventory contract, migration, batch, audit, selection, ALV |
| ZCL_BD_UI_TRANSPORT | Transport UI | Inventory contract, transport service, selection, ALV |
| ZBD_EXPLORER | Selection screen and mode dispatch | Provider, selection, UI controllers, optional GUI explorer |

ABAP Unit tests are in the owning global class's .clas.testclasses.abap source. Cross-module tests reside with the demo provider. All 90 previous test scenarios are preserved; 18 scoped-read scenarios are added (108 before workspace; 135 total after open-role workspace; 104 in the generated non-tree demo). Test-only dependencies may reference other modules; activate the complete package before running the suite.

## Installation in an approved SAP development sandbox

Prefer importing the package using abapGit if already approved and available. Otherwise create separate global interfaces/classes using SE24 or SE80 and the source-code editor if the installed SAP release supports it. Use a permitted namespace/package; do not overwrite existing objects. Create ZIF_BD_TYPES first, then ZIF_BD_INVENTORY, then the demo provider and the independent services, then migration, batch, audit, landscape, role detail, role workspace and GUI explorer, then selection and ALV, then ZIF_BD_ROLE_READER, ZCL_BD_SCOPED_READ and ZCL_BD_DEMO_ROLE_READER, then the three UI controllers, and finally ZBD_EXPLORER in SE38. Add test classes through the class test include and activate after all dependencies exist. Follow local transport and development rules. Exact editor availability, metadata import and activation are not verified; consult the local developer process if source-based creation is unavailable. The generated portable report remains the easiest optional standalone sandbox test and requires no extra objects.

## Developer workflow

Change canonical objects only. New services require an explicit module manifest entry, metadata and associated tests. Run python3 tools/check_modules.py, python3 tools/export_portable.py, and python3 tools/export_portable.py --check on the developer/CI side. CI parses the modular objects and standalone report separately. The user does not need Python or npm in SAP.

The single SAP package currently preserves existing deployment simplicity. Separate SAP subpackages can follow if useful; do not confuse physical repository objects with independent deployable services. No real SAP reads, authorization bypass, writes or RFC have been introduced. The scoped read boundary (#26) is implemented; approved live adapter work (#8) remains gated.

ZCL_BD_CHANGE_BASKET owns session-local staging and aggregate preview; ZCL_BD_GUI_BASKET owns the target popup and basket ALV. Activate the basket after migration, then the GUI basket after the basket, then the GUI explorer. Both are excluded from the standalone report.

ZCL_BD_DETAIL_COMPARE compares the stored detail sets; activate after role detail and before GUI explorer. GUI orchestrates only.

ZCL_BD_NAVIGATION owns bounded history and favorites; activate after role workspace and before GUI explorer. No frontend or persistence dependencies in the model.

ZCL_BD_DROP_SELECTION is a pure pending-selection model; ZCL_BD_DRAG_PAYLOAD carries typed session identity; ZCL_BD_GUI_DRAG binds native events. Activate after role workspace/landscape and before GUI explorer. No drag event directly stages or executes a change.

ZCL_BD_BASKET_REVIEW owns whole-basket snapshots and simulated review history; activate after basket and demo audit, before GUI basket. The GUI basket exposes the root menu actions and history ALV.
