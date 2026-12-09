# Modular ABAP architecture

Canonical source consists of independently activatable global ABAP objects in src. The report is a thin composition root: selection screen, mode dispatch and provider choice. The three flat UI controllers and optional native explorer orchestrate domain services. The standalone report is generated for a restricted sandbox, never maintained independently. One SAP package is retained for deployment simplicity.

| Layer | Objects | Responsibility |
| --- | --- | --- |
| Contracts | ZIF_BD_TYPES, ZIF_BD_INVENTORY, ZIF_BD_ROLE_READER, ZIF_BD_REMOTE_TRANSPORT | Shared types and explicit inventory/read boundaries |
| Synthetic adapters | ZCL_BD_DEMO_PROVIDER, ZCL_BD_DEMO_ROLE_READER | Fictitious data only |
| Read service | ZCL_BD_SCOPED_READ, ZCL_BD_REMOTE_ROUTER | Query validation, unconnected scope routing, fail-closed response states |
| Analysis | ZCL_BD_ROLE_SEARCH, ZCL_BD_MEMBERSHIPS, ZCL_BD_ASSIGNMENTS, ZCL_BD_ROLE_COMPARE, ZCL_BD_TRANSPORT | Role, relationship, assignment and stored transport analysis |
| Details | ZCL_BD_ROLE_DETAIL, ZCL_BD_DETAIL_COMPARE, ZCL_BD_REVISION_CTS | Scoped role inspection and stored record difference markers |
| Simulation | ZCL_BD_MIGRATION, ZCL_BD_BATCH_MIGRATION, ZCL_BD_DEMO_AUDIT, ZCL_BD_CHANGE_BASKET, ZCL_BD_BASKET_REVIEW | Previews, all-held conflict handling, fictional decision history |
| Session models | ZCL_BD_LANDSCAPE, ZCL_BD_ROLE_WORKSPACE, ZCL_BD_NAVIGATION, ZCL_BD_DROP_SELECTION, ZCL_BD_DRAG_PAYLOAD | Open identities, history, favorites, typed pending selection |
| Presentation | ZCL_BD_SELECTION, ZCL_BD_ALV, ZCL_BD_UI_INVENTORY, ZCL_BD_UI_MIGRATION, ZCL_BD_UI_TRANSPORT | Typed input, validation, flat SALV |
| Native GUI | ZCL_BD_GUI_EXPLORER, ZCL_BD_GUI_BASKET, ZCL_BD_GUI_DRAG | Native tree mapping, control lifecycle, context and toolbar routing, basket view, drag/drop |
| Composition | ZBD_EXPLORER | Selection and dispatch |

The full package contains 32 classes, five interfaces and one executable report. ABAP Unit scenarios reside in the associated class test includes. Actual SAP activation and test execution are not claimed. Optional native features and their tests are excluded from the generated standalone version. The default report instantiates only synthetic adapters. Live candidate PRs #31/#33/#35 are separate from main and must not be deployed without approved local validation.

## Installation

Follow the complete [dependency-ordered object catalog](install-order.md), then the [acceptance matrix](acceptance.md). Create production objects before test includes; test-only dependencies may reference later objects. Prefer approved abapGit if available, otherwise SE24/SE80 with source-code editor as supported by the installed release. No overwrite of existing objects, configuration changes or authorization workarounds. The portable report is optional and can be copied into SE38 without installing additional objects.

## Developer workflow

Change canonical objects only. Register every new class in tools/modules.json and the install order, with object metadata and appropriate test includes. Run tools/check_modules.py, tools/check_dependencies.py, tools/export_portable.py and tools/export_portable.py --check with Python 3 on the developer/CI side. CI tests the dependency helper, checks object graph and portable closure, metadata and ABAP parsing for provisional 7.40 SP08. These checks do not establish SAP semantic compatibility, security or runtime behavior. Actual release acceptance is tracked in #7. No live access, database persistence, actual approval or execution is part of the synthetic package.

Landscape identity and scope logic are pure ABAP. The GUI controller maps the model into MTREESNODE using the standard child relationship constant at its boundary. Off-stack tests include all landscape scenarios; actual frontend control behavior remains a native acceptance check.

The unconnected ZIF_BD_REVIEW_GATEWAY and ZCL_BD_REVIEW_TRANSITION prepare atomic review decisions without accessing a database or the demo UI. Actual identity, locking, authorization and persistence remain #64.

ZCL_BD_EXECUTION_CURSOR checks exact approved-plan journal prefixes without granting authority or executing a step. Native command reservation, operation adapters and recovery remain #65.
