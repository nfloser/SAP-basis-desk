# Architecture

BasisDesk is a native SAP GUI workspace, not a new SAP client. A provider supplies read-only inventory; the first provider is entirely synthetic. The UI must not access SAP authorization tables directly. Future live providers use approved RFC destinations and target-side authorization checks, distinguish unavailable/denied/empty results, and preserve client boundaries. No arbitrary RFC execution or cross-client SQL. Future mutations require explicit plans, fresh validation, approvals, audit and existing CTS routes.

## First slice

Executable report ZBD_EXPLORER with local interface and demo provider, exact role lookup and optional system/client filters. Native SALV table is the first UI; tree navigation and drag-and-drop are later work. ABAP 7.40 SP08 or newer is a provisional target, subject to runtime verification. No external runtime required for the SAP report.

## Native tree

The optional tree groups the already filtered inventory by system and client. A double-click filters the retained search result and refreshes the same SALV table. Node keys encode both system and client for client-level nodes. The selection screen releases controls on return to allow a fresh invocation.

Sandbox acceptance: activate and run ABAP Unit, execute with and without `P_TREE`, switch between DEV/100 and QAS/100, select a system and reset to all results. Repeat with an exact role filter and with zero matches. Verify Back and re-execution twice and confirm flat/background behavior.
