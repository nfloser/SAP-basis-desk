# SAP BasisDesk delivery plan

BasisDesk is a native SAP GUI explorer for inspecting roles and assignments across systems and clients. The first demo uses synthetic inventory in ABAP Objects. System and client together identify an inventory scope.

| Milestone | Issues | Exit criteria |
| --- | --- | --- |
| M1 · Native explorer | [#1](https://github.com/nfloser/SAP-basis-desk/issues/1), [#3](https://github.com/nfloser/SAP-basis-desk/issues/3), [#7](https://github.com/nfloser/SAP-basis-desk/issues/7) | Import and activate in a sandbox. Verify exact search, system/client tree, return and re-entry, and transaction ZBASISDESK. |
| M2 · Inventory analysis | [#5](https://github.com/nfloser/SAP-basis-desk/issues/5), [#6](https://github.com/nfloser/SAP-basis-desk/issues/6) | Show role differences, composite membership and where-used results with explicit client identities. Verify export through the ALV using synthetic data. |
| M3 · Authorized live reads | [#8](https://github.com/nfloser/SAP-basis-desk/issues/8) | Use approved SM59 destinations and target-side authorization. Distinguish denied, unavailable and empty responses. Verify the behavior in a sandbox. |
| M4 · Simulated operations | [#9](https://github.com/nfloser/SAP-basis-desk/issues/9) | Preview and validate change sets reproducibly. Record decisions and demonstrate approval and audit with synthetic data. |

**Feature freeze (2026-12-09):** M1 native acceptance in [#7](https://github.com/nfloser/SAP-basis-desk/issues/7) blocks further M2–M4 and production feature expansion. Already integrated preview code is retained for review; do not treat it as accepted. Productive operations form a later milestone once the supported interfaces and CTS workflow have been reviewed.

## Development and review

- Write an issue with observable acceptance criteria and explicit dependencies.
- Branch from main or document the prerequisite branch when stacking a PR. Retarget to main after the prerequisite merges.
- Pair behavior changes with ABAP Unit tests. Record SAP GUI scenarios separately for manual testing.
- Record the base commit, scope, verification results and remaining checks in the PR. Keep it draft pending required validation.
- Release the first demo after sandbox activation and acceptance. Record the tested ABAP and SAP GUI versions in the release notes.

## Integration checkpoint

[#14](https://github.com/nfloser/SAP-basis-desk/issues/14) adds user assignments. [#16](https://github.com/nfloser/SAP-basis-desk/issues/16) combines the demo features before sandbox validation [#7](https://github.com/nfloser/SAP-basis-desk/issues/7). See docs/environment.md for the copy/paste-first delivery contract.

## Integrated development preview

The owner explicitly requested publishing the complete synthetic demo on main before SAP runtime acceptance. Preserve the existing history and all feature code. This is not a release or production readiness sign-off. #7 and #8 remain open; the implemented demo scenarios still require activation, ABAP Unit and GUI acceptance. Follow-up features use reviewed PRs from main; live SAP changes remain gated by approved interfaces, authorization and runtime evidence.

## Modular architecture checkpoint

[#27](https://github.com/nfloser/SAP-basis-desk/issues/27) extracts global SE24/SE80 classes and interfaces. The portable report is generated only for optional sandbox testing. [#26](https://github.com/nfloser/SAP-basis-desk/issues/26) and #8 build on the modular provider boundary; #7 remains the runtime gate.

## Integrated demo feature freeze and acceptance

The current synthetic feature set includes workspace (#38), basket (#40), detail differences (#42), navigation/favorites (#44), drag/drop (#46) and whole-basket review (#48). #50 consolidates installation and acceptance. Use [the ordered object catalog](docs/install-order.md) and [the acceptance matrix](docs/acceptance.md) under #7. Prioritize actual SAP activation and defects over additional speculative features. The integrated live-reader draft #59 remains unmerged; component PRs #31/#33/#35 are closed as superseded; RFC (#8), persistent audit, real approval and actual execution are separate gates, not completed by the demo. No official release before required runtime acceptance.

## Next native verification

Use [M1 preflight](docs/m1-preflight.md) to isolate the five-object foundation and SALV before broader acceptance if needed. No SAP results are recorded yet. Remediation and independent review precede further feature work.
