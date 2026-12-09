# Architecture

BasisDesk is a native SAP GUI workspace, not a new SAP client. A provider supplies read-only inventory; the first provider is entirely synthetic. The UI must not access SAP authorization tables directly. Future live providers use approved RFC destinations and target-side authorization checks, distinguish unavailable/denied/empty results, and preserve client boundaries. No arbitrary RFC execution or cross-client SQL. Future mutations require explicit plans, fresh validation, approvals, audit and existing CTS routes.

## First slice

Executable report ZBD_EXPLORER with local interface and demo provider, exact role lookup and optional system/client filters. Native SALV table is the first UI; tree navigation and drag-and-drop are later work. ABAP 7.40 SP08 or newer is a provisional target, subject to runtime verification. No external runtime required for the SAP report.

## Composite membership analysis

The provider exposes synthetic membership links keyed by system, client, composite and member. The exact-name reverse lookup shows every parent composite; forward lookup shows direct members. The UI accepts either an explicit system/client pair or neither for global search. Each endpoint is resolved strictly within its own scope; missing references and incorrect role kinds are visible rather than silently discarded. No recursive expansion, user assignments, live data or mutations are included. Empty results mean no matching demo links, not proof of role existence or of live authorization.

Sandbox acceptance: run the report in P_USAGE mode for DEMO_READER globally (DEV/100 and QAS/100), then in QAS/100 (only DEMO_REVIEW) and DEV/200 (empty). In P_MEMB mode query DEMO_TEAM (DEMO_READER). Verify unknown scope rejection, partial scope rejection, export with system/client columns, and execute all ABAP Unit tests. Reconcile selection-screen modes and demo fixtures with sibling tree/comparison branches before integration.

## User assignment analysis

Synthetic assignment records use system/client/user/role/validity interval/origin as identity. The recorded origin (DIRECT or COMPOSITE) is not inferred from memberships and does not establish a specific parent composite or effective authorization. Lookup is exact and supports user, role or their intersection. The key date is explicit; interval endpoints are inclusive. Gregorian calendar validation and reversed intervals yield invalid status; expired and future assignments remain visible. Missing role references are evaluated only in the same scope. No user creation, assignment changes, profile evaluation or live queries.

Sandbox acceptance: run P_ASSIGN with P_ROLE=DEMO_READER, P_DATE=20260101, scope blank (four rows, one expired and one composite-origin). Restrict to QAS/100 (one row); then query P_USER=DEMO_USER02 and P_ROLE blank (two rows globally). Verify exact user/role intersection, invalid key date, partial and unknown scopes, export, return to other modes, and ABAP Unit. Integrate with sibling UI branches before the first release.

## Integrated demo

One executable report provides mutually exclusive inventory, native tree, composite membership, reverse where-used, comparison and user assignment modes. The tree is optional and reuses the filtered inventory; if creation fails or the report runs in background, use the flat SALV path. Scope identity always includes system and client. Comparison has a separate right-hand scope. The combined fixture adds QAS/100 DEMO_REVIEW; existing tests are reconciled to that inventory. All other fixture data remains synthetic.

Deployment is SE38 copy/paste first. See [environment and sandbox acceptance](environment.md). No transaction registration, package installation, live RFC or privileged setup is required to exercise the report if the approved development environment supports the used standard classes.

## Simulated migration

The provider-backed preview produces ordered, scoped, read-only steps and conflict diagnostics. See [migration preview](migration-preview.md) for the preflight rules, CTS boundary and manual gates. No mutation adapter is introduced.

## Demo approval lifecycle

An in-memory lifecycle stores a private ordered preview snapshot, validates scope/status, compares a freshly generated preview before a fictional review decision, and returns a copy of the event history. It never authenticates the synthetic actors or executes SAP changes. See [demo audit](demo-audit.md).

## Batch migration preview

A deterministic coordinator reuses the scoped migration planner, validates explicit selections and returns either all scoped preview steps or only blocked/held diagnostics. No cross-system atomicity or actual CTS routing is claimed. See [batch preview](batch-preview.md).

## Transport explorer

Synthetic provider records preserve source/request and target identities. Request overview, object list and explicit deletion predecessor checks are separate read-only modes. The checks do not infer actual CTS routes, chronological proof or readiness. See [transport explorer](transport-explorer.md).

## Global repository objects

The canonical implementation is now modular: global type and inventory interfaces, independent domain classes, separate class test includes and a UI-only report. See [modular architecture](modular-architecture.md). The single-report descriptions above are historical development slices; the portable report is a generated optional sandbox artifact.

The report delegates mode-specific presentation to inventory, migration and transport controllers; a shared selection validator and SALV presentation class centralize cross-mode checks and table display. The controllers receive the inventory provider interface from the composition root in the report.

## Scoped reader boundary

The narrow ZIF_BD_ROLE_READER contract and ZCL_BD_SCOPED_READ validation service are separate from bulk synthetic inventory. See [scoped role read](scoped-role-read.md). The demo adapter is selected in the report; no live integration is enabled.
