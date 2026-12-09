# Architecture

BasisDesk is a native SAP GUI workspace, not a new SAP client. A provider supplies read-only inventory; the first provider is entirely synthetic. The UI must not access SAP authorization tables directly. Future live providers use approved RFC destinations and target-side authorization checks, distinguish unavailable/denied/empty results, and preserve client boundaries. No arbitrary RFC execution or cross-client SQL. Future mutations require explicit plans, fresh validation, approvals, audit and existing CTS routes.

## First slice

Executable report ZBD_EXPLORER with local interface and demo provider, exact role lookup and optional system/client filters. Native SALV table is the first UI; tree navigation and drag-and-drop are later work. ABAP 7.40 SP08 or newer is a provisional target, subject to runtime verification. No external runtime required for the SAP report.
