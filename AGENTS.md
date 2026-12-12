# Development rules

Native classic ABAP first. Use issues, feature branches, tests and reviewed PRs. Never include customer data, credentials or internal system names. No direct writes to SAP standard tables. Keep target system and client explicit. Live adapters must enforce target-side authorization; never treat errors as empty results. Do not merge unverified SAP integration claims. Document runtime limitations.

## Deployment constraints

Primary delivery is a modular ABAP package: separate global classes and interfaces (SE24/SE80), plus an executable report for the selection screen and UI orchestration. The standalone SE38 report is an optional generated demo artifact, not canonical source. Do not require ADT, abapGit, SAPUI5, Web Dynpro, a database, desktop installs, RFC configuration or extra repository objects for the synthetic demo. Standard SALV is the baseline; optional Control Framework UI must be tested separately. The actual SAP release and available class methods are unverified; 7.40 SP08 is a provisional parser target, not a compatibility guarantee. No custom column labels hardcoded into ALV; use metadata for future production DDIC fields. No live integration until the necessary permissions, approved destinations and supported interfaces are confirmed. Keep public data entirely fictitious.

`src/` contains canonical global repository objects and the UI entry point. Keep domain logic outside the report. Register new classes in `tools/modules.json`, with their own ABAP Unit includes. Regenerate `portable/zbd_explorer.prog.abap` with `python3 tools/export_portable.py` after changes; CI verifies exact generation, object metadata and parses both variants. Never edit the generated file as a second implementation.

Main may contain a clearly labeled synthetic development preview at the repository owner's explicit request. This does not waive live integration checks, runtime acceptance for a release, or required authorization. Never report parser checks as executed ABAP Unit tests.

Before adding further optional features, prioritize the actual SAP acceptance gate in #7. Keep docs/install-order.md synchronized with new production objects; CI validates project dependencies, portable closure and the structural synthetic-only guard. Do not confuse the Python helper tests with actual ABAP Unit execution.

## M1 feature freeze (2026-12-09)

Issue #7 is the blocking milestone. Until native M1 acceptance is recorded, do not add product features, live access or speculative integration contracts. Limit work to review, reproducible defect fixes and minimal acceptance tooling. Keep one active remediation PR at a time; require independent human review and relevant CI/native checks before merging behavior changes. The optional [M1 preflight](docs/m1-preflight.md) is not native evidence until executed. Do not count off-stack success as SAP acceptance.
