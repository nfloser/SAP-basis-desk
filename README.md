# SAP BasisDesk

Native ABAP administration workspace for SAP landscapes.

**DRAFT CANDIDATE BRANCH — not a deployment package.** This branch integrates the local reader candidates with tested main. Use main for the synthetic demo. Do not install or invoke these native readers until local SAP, authorization and privacy acceptance. See [candidate integration](docs/local-reader-integration.md).

**Development preview — synthetic data only.** The default branch contains the integrated demo source, not a released or SAP-runtime-validated product. No live SAP data is accessed and no changes are executed. Repository CI checks metadata, parses ABAP and runs GUI-independent unit scenarios through an off-stack transpiler. This is not native ABAP Unit execution and does not activate the report. Sandbox verification is tracked in [#7](https://github.com/nfloser/SAP-basis-desk/issues/7).

The executable report `ZBD_EXPLORER` is the thin selection/dispatch entry point for 32 global ABAP classes and five interfaces. Separate inventory, migration and transport UI controllers receive the provider interface; a shared SALV class handles flat displays. It makes no RFC calls and changes no SAP data. See [modular architecture](docs/modular-architecture.md) and [object installation order](docs/install-order.md).

## Delivery status

The integrated synthetic feature set is on main. The release gate is [SAP sandbox acceptance](docs/acceptance.md). The integrated live local-reader candidate remains in draft PR #59 (component reviews #31/#33/#35) and is not installed with this demo. The tested remote routing contract is available without a connected transport. Approved RFC, persistent audit, real change execution and an actual transaction code remain separate deliverables.

## Native acceptance first

**Feature freeze:** [M1 / #7](https://github.com/nfloser/SAP-basis-desk/issues/7) blocks further product expansion. For staged native verification, the [minimal preflight](docs/m1-preflight.md) reuses five canonical global objects and a separate diagnostic report; it is optional, not a release or a substitute for the complete acceptance matrix. No native results are recorded.

## Try in an approved sandbox

Import the modular package via abapGit if approved, or create the individual classes/interfaces in SE24/SE80 following the [installation order](docs/install-order.md). For an optional quick standalone test, paste the generated portable report into SE38. Activate, run in SE38 and leave filters blank to see synthetic inventory. Run ABAP Unit in the development environment. The serialized objects and runtime behavior have not yet been verified in an SAP system. No transaction code is delivered yet.

See [architecture](docs/architecture.md) and [roadmap](docs/roadmap.md).

## Membership analysis (synthetic)

Select P_USAGE for reverse lookup or P_MEMB for composite members; enter an exact P_ROLE. Leave both P_SYS and P_CLNT blank for a global query or specify both for a single scope. DEMO_READER has one parent each in DEV/100 and QAS/100; DEV/200 has none. P_LIST preserves the inventory display. Status columns flag missing endpoints and wrong role kinds. This does not read AGR_AGRS or any live SAP data. Native activation and ABAP Unit execution remain pending.

## User assignments (synthetic)

Select P_ASSIGN and specify P_ROLE, P_USER or both. Leave both P_SYS and P_CLNT blank for a global lookup, or enter an explicit pair. P_DATE defaults to the current date and classifies records as ACTIVE, EXPIRED, FUTURE or INVALID; the original dates and recorded origin remain visible. At 2026-01-01 DEMO_READER has four assignment records globally (one expired). These are synthetic assignment records, not effective authorizations. Export via SALV. No user or role changes are performed.

## Integrated candidate

The default P_LIST mode is flat SALV. P_TREE is optional native tree navigation, P_CMP compares two scopes (P_RSYS/P_RCLNT), P_USAGE and P_MEMB show membership, and P_ASSIGN shows user assignments. Only one mode is active at a time. Clear unused comparison/user fields when switching modes. The optional generated standalone report can be pasted into SE38 without abapGit; the canonical modular version uses separate global repository objects. See [environment and sandbox acceptance](docs/environment.md). Actual SAP release, permissions and GUI compatibility are not yet confirmed.

**Recommended first test:** copy [the generated SALV-only report](portable/zbd_explorer.prog.abap) into SE38. It retains all read-only analysis modes except P_TREE and requires no Control Framework tree classes. Install the complete modular package under src to test the full native workspace. No local Python or npm installation is required.

## Simulated role migration

P_PLAN previews a single-role migration for one explicit demo system/client. Supply P_ROLE, P_NEW and P_DATE. Existing targets and inconsistent references block the entire preview. All CTS, approval and deletion steps remain manual gates. See [migration preview](docs/migration-preview.md). No SAP changes are performed.

## Simulated approval history

Enable P_AUDIT in P_PLAN to display an in-memory scripted approval scenario. P_DEC=A/R, P_REASON and optional P_SELF demonstrate reviewer decisions and self-approval refusal. See [demo audit](docs/demo-audit.md). No real approval or persistent logging.

## Batch migration preview

P_BATCH and the standard S_SCOPE multiple-selection dialog accept explicit SID/NNN pairs. Any blocked scope holds the entire batch. See [batch preview](docs/batch-preview.md). No execution; whole-basket simulated review is available separately in P_TREE.

## Synthetic transport explorer

P_CTS lists request/import evidence; P_CTOBJ lists objects; P_CTCHK checks limited simulated deletion import prerequisites. See [transport explorer](docs/transport-explorer.md). No real CTS access, release or import.

## Scoped exact role reads

Explicit system/client/role queries distinguish missing roles from unavailable scopes and invalid/error responses. See [scoped role read](docs/scoped-role-read.md). The reader is synthetic only; no live SAP access is enabled.

## Role detail workspace

P_TREE supports role leaves, native read-only context menu and a scoped detail pane with membership/assignment records. See [role detail workspace](docs/role-detail-workspace.md). SAP GUI runtime acceptance is still required; P_LIST and portable demo remain available.

## Open-role workspace

P_TREE offers a session-local toolbar role switcher (up to five) and combined inspection of exactly two open roles. See [open role workspace](docs/open-role-workspace.md). No native tabstrip; use Differences for stored-record comparison.

## Change basket

Stage multiple scoped synthetic single-role migrations in P_TREE via the context menu. The separate basket ALV shows all proposals or blocked/held diagnostics. See [change basket](docs/change-basket.md). No execution.

## Stored role-detail differences

Open exactly two roles and select Differences to mark matching and one-sided stored details. See [detail differences](docs/detail-differences.md). No effective authorization comparison.

## Navigation

Back/Forward and session-local favorites extend P_TREE. See [navigation](docs/navigation.md). No persistent settings.

## Drag-and-drop shortcut

P_TREE supports dropping a single-role leaf onto a dedicated demo basket node, then explicitly entering the target role. See [drag and drop](docs/drag-drop.md). Actual frontend validation remains pending.

## Whole-basket simulated review

Submit and review an immutable basket revision through the ALL context menu; see [basket review](docs/basket-review.md). History is session-local and approvals have no operational effect.

## Developer-only off-stack tests

See [off-stack testing](docs/offstack-tests.md). No Node.js or external software is required for the SAP installation.

## Remote routing boundary

An unconnected, allowlisted scope router validates remote identity and results using a synthetic transport double. See [remote boundary](docs/remote-boundary.md). No actual RFC connection is implemented or enabled.

Historical basket revisions can be inspected and exported within the current synthetic session. The archive never implies persistent audit; see [basket review](docs/basket-review.md).

Archived basket revisions can be correlated with the current synthetic transport evidence from the explorer. See [transport explorer](docs/transport-explorer.md). No correlation result is an execution approval.

An unconnected [versioned review boundary](docs/durable-review.md) prepares the approved durable workflow (#64). It is not a storage adapter or actual authorization.

An unconnected [execution cursor](docs/execution-boundary.md) checks journal ordering and stop conditions. It is not a SAP execution adapter.
