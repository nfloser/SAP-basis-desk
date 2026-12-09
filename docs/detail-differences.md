# Stored role-detail differences

Open exactly two roles in P_TREE and use Differences. First opened = LEFT, second = RIGHT. Both role identities, scopes and key dates remain visible. Each stored detail row has comparison side and MATCH, DIFFERENT, LEFT_ONLY or RIGHT_ONLY. Role summary compares kind, not name. Membership rows compare category and related role name, then recorded diagnostic status. Assignments compare user name, origin and exact inclusive dates, then validity status. An interval or origin change is represented as two one-sided rows, not merged into a guessed correspondence. Matching user names across systems are textual matches only, not verified identity. MATCH never means the same authorization content or effective access. All data synthetic.

The separate ZCL_BD_DETAIL_COMPARE service consumes the atomic detail pair. Missing, ambiguous or duplicate data rejects the result. Plain Inspect two roles remains available. No writes, live access or portable changes.

## Acceptance

- Compare DEV/100 DEMO_READER against DEV/200 DEMO_READER: matching kind, left-only membership, distinct assignment intervals.
- Compare DEV/100 and QAS/100 DEMO_READER: matching DEMO_USER01 record, different parent role names.
- Compare DEMO_TEAM and DEMO_READER: differing kind. Open a third role, button disabled. Back/re-entry and parent navigation clear detail state; open roles remain until closed.
- Run ABAP Unit for difference service; sandbox runtime acceptance #7.
