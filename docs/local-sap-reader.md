# Current-client SAP role reader candidate (not enabled)

Status: implementation candidate, pending approved sandbox validation. Do not deploy or invoke this adapter on a real system before local development/security approval. The normal report and generated portable demo do not instantiate or contain it.

## Scope and dependencies

ZCL_BD_LOCAL_ROLE_READER implements ZIF_BD_ROLE_READER. It uses only the runtime's actual SY-SYSID and SY-MANDT, never trusts the requested identity as permission to switch clients. Exact SID/client/role required. ZCL_BD_LOCAL_ROLE_POLICY is a pure scope/return-code/mapping helper. No RFC, dynamic table selection, explicit client override, user data or writes.

Before reading any role metadata, the adapter checks S_USER_AGR (ACTVT=03, ACT_GROUP=the exact requested role), then VIEW_AUTHORITY_CHECK (VIEW_ACTION=S) for AGR_DEFINE and AGR_FLAGS. Any failed check stops the read. The table check's named denial exceptions map to DENIED, other nonzero outcomes to ERROR. A single client-dependent Open SQL left join retrieves the role name, flag value and flag type. An empty successful query yields EMPTY. A stored COLL_AGR row with X means composite, and a stored blank value means single. A missing COLL_AGR row, unexpected flag value or inconsistent role row yields ERROR with zero rows. The comparison stops when a role kind cannot be established. This checks only existence and role kind, not permissions granted by the role, generated profiles, derived-role relationships or user assignments.

No actual SAP access was executed by repository development or tests. The pure policy's synthetic ABAP Unit tests cover scope, client 000, invalid input, return codes, missing roles, flag values and inconsistent rows. They do not prove that the SAP kernel applies authorization checks or client isolation correctly for the installed release.

## References and local verification

- SAP Help, [Authorization checks (NetWeaver 7.40)](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_FOR_SOH_740/c6e6d078ab99452db94ed7b3b7bbcccf/4ca0ac7a68243b9ee10000000a42189b.html?locale=de-DE): recommends VIEW_AUTHORITY_CHECK for custom direct table access.
- [VIEW_AUTHORITY_CHECK interface reference](https://www.sapdatasheet.org/abap/func/view_authority_check.html) (third-party, verify in SE37).
- [V_AGR_COLL DDIC help view reference](https://www.sapdatasheet.org/abap/view/v_agr_coll.html) (third-party, COLL_AGR and X predicate).
- [Strict Open SQL syntax in 7.40 SP05](https://eduardocopat.github.io/abap-docs/7.40/abenopensql_strict_mode_740_sp05/): the constant in the join condition activates strict syntax.
- [AGR_FLAGS metadata](https://www.sapdatasheet.org/abap/tabl/agr_flags.html) (third-party, FLAG_VALUE length 32).
- SAP Help documents S_USER_AGR ACT_GROUP in role administration; inspect SU21 locally and use the display authorization applicable to the installed system.

## Acceptance gate (#30 / #7 / #8)

1. Get approval for this specific custom read path and package. Confirm SAP_BASIS release and ABAP syntax, allowed transactions and development namespace.
2. In SE11 verify AGR_DEFINE and AGR_FLAGS are client-dependent; verify exact field types, keys, join and flag semantics with approved synthetic test roles (including an empty composite and derived role). In SE37 verify VIEW_AUTHORITY_CHECK interface including exception names and display action. In SU21 verify S_USER_AGR fields/activity. If a transaction is unavailable, the responsible Basis/security team performs the check; do not broaden access to work around it.
3. Review authorization design with SAP security, including table-group/name checks, S_TABU_LIN/organizational row criteria where applicable and possible custom policies. Confirm that the fixed table checks and role-level check suffice for this specific read. If row authorization is not demonstrably enforced, keep the adapter disabled; do not treat successful table checks as proof of all application authorization requirements.
4. Activate the two global classes in an approved test package after dependencies; run ABAP Unit of the pure policy and the existing scoped reader.
5. Under authorized and denied test identities, use an approved sandbox-only caller that invokes ZCL_BD_SCOPED_READ=>READ with an instance of ZCL_BD_LOCAL_ROLE_READER. Compare a known single role and an empty/nonempty composite with PFCG display; test an absent role and, if already available in the approved fixture, a role with no COLL_AGR row. Test wrong SID, wrong client, invalid role name, no role display permission and no table display permission (including each table independently). Use STAUTHTRACE/ST01 or responsible security team's trace, and SQL trace where approved, to verify no query happens for denied/foreign/invalid requests. Never change authorizations merely to make a test pass.
6. Record actual results without customer data, credentials or internal system names in the public repository. Keep the candidate unmerged/unwired until all applicable gates pass. Live UI selection and RFC remain separate tasks.

No additional permanent transaction or user authorization is presumed. If approval, signatures or compatibility cannot be established, retain the synthetic demo rather than falling back to an unrestricted reader.

## CI isolation

Repository CI checks that both candidate classes stay outside the demo dependency graph and portable output. A source-order guard detects accidental removal/reordering of the local scope and authorization checks, or introduction of obvious cross-client/remote/write statements. These are structural checks only; authorization traces and sandbox tests are still mandatory.

## Related candidate

The membership reader (#32) extends this isolated branch with a separate relationship contract; see [local membership reader](local-membership-reader.md). No demo integration.
