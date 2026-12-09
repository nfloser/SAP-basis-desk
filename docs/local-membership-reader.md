# Current-client membership reader candidate (not enabled)

Depends on #30 / PR #31. The default report and portable demo are unchanged. Do not deploy or call this candidate until local SAP/security approval and acceptance.

ZIF_BD_MEMBERSHIP_READER defines an explicit anchor (SID/client/exact role), direction M (members of composite) or U (where-used of member), and result with shared status vocabulary. ZCL_BD_LOCAL_MEMBER_POLICY validates direction, row shape, scope, duplicate links, self links and result identity. ZCL_BD_LOCAL_MEMBER_READER performs a fixed current-client lookup of AGR_AGRS-AGR_NAME / CHILD_AGR. There is no RFC, client override, arbitrary table or write.

The reader checks the anchor role's S_USER_AGR display authorization and VIEW_AUTHORITY_CHECK for AGR_AGRS before SQL. It checks display authorization on BOTH endpoints of every validated link before publishing any rows. If even one endpoint is denied, the entire result is DENIED with no data; never silently filter it. The limit is 1,000 relations: fetching 1,001 detects overflow and returns ERROR with no partial output. This is a conservative prototype limit, not a SAP constraint. Rows are sorted by the shared membership key.

EMPTY means no matching stored relation after the applicable checks, not proof that the anchor exists or has no effective authorizations. Results are raw stored relationship pairs, not proof of role types, endpoint existence, active assignment state, user access, or complete PFCG semantics. In particular AGR_AGRS-ATTRIBUTES semantics must be checked locally before interpreting any relationship as active. No actual SAP data is used in unit tests.

## References

- SAP Help: [Authorization Checks](https://help.sap.com/saphelp_em92/helpdata/en/4c/a0ac7a68243b9ee10000000a42189b/content.htm?no_cache=true).
- SAP Help: [Authorization Objects Checked in Role Administration](https://help.sap.com/saphelp_em92/helpdata/en/ce/17533e5ff4d064e10000000a114084/content.htm?no_cache=true).
- Third-party DDIC reference: [AGR_AGRS](https://www.sapdatasheet.org/abap/tabl/agr_agrs.html). Verify the actual fields, keys and client dependency in SE11.

## Acceptance

1. Complete local role-reader security and runtime gate. Confirm authorization object, FM signature, applicable row-level restrictions and approved custom read path for AGR_AGRS separately. If row authorization is not demonstrably enforced, keep disabled.
2. Activate membership interface, policy and reader in the approved sandbox only. Run pure policy ABAP Unit tests; no test invokes real SAP SQL.
3. Compare authorized forward/reverse results against approved synthetic roles in PFCG/SE16N. Check empty result, client 000 behavior where permitted, mismatched SID/client, denied anchor/table and a denied related endpoint. Verify no partial or foreign data is returned and no SQL is issued for invalid or pre-read denied requests. Use authorization and SQL traces through the approved team.
4. Confirm the semantics of ATTRIBUTES, empty/nonexistent roles, endpoint types and consistency. Record findings without real role names, user data or internal system identifiers. No live UI wiring or merge before validation.

CI guards against candidate dependencies in default demo code, obvious remote/cross-client/write operations and accidental reordering of the authorization sequence. These structural checks are not proof of the actual SAP permission model.
