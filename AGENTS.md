# Development rules

Native classic ABAP first. Use issues, feature branches, tests and reviewed PRs. Never include customer data, credentials or internal system names. No direct writes to SAP standard tables. Keep target system and client explicit. Live adapters must enforce target-side authorization; never treat errors as empty results. Do not merge unverified SAP integration claims. Document runtime limitations.

## Deployment constraints

Primary delivery is one self-contained executable ABAP report, pasteable into SE38/SE80 in an approved local development package. Do not require ADT, abapGit, SAPUI5, Web Dynpro, a database, desktop installs, RFC configuration or extra repository objects for the synthetic demo. Standard SALV is the baseline; optional Control Framework UI must be tested separately. The actual SAP release and available class methods are unverified; 7.40 SP08 is a provisional parser target, not a compatibility guarantee. No custom column labels hardcoded into ALV; use metadata for future production DDIC fields. No live integration until the necessary permissions, approved destinations and supported interfaces are confirmed. Keep public data entirely fictitious.

`src/zbd_explorer.prog.abap` is canonical. Regenerate `portable/zbd_explorer.prog.abap` with `python3 tools/export_portable.py` after changes; CI verifies exact generation and parses both versions. End users copy the portable file directly.

Main may contain a clearly labeled synthetic development preview at the repository owner's explicit request. This does not waive live integration checks, runtime acceptance for a release, or required authorization. Never report parser checks as executed ABAP Unit tests.
