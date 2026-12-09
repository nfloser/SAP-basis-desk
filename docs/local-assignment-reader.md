# Current-client assignment reader candidate (not enabled)

Depends on #30/#32. Default report and portable demo unchanged. Do not deploy or invoke on a real system before local development, data protection and security approval. First slice is deliberately an exact user AND role lookup, not a bulk user list or generic user search.

The separate contract uses explicit SID/client/role, exact user and key date. The adapter checks runtime SID/client, S_USER_AGR display, then VIEW_AUTHORITY_CHECK for AGR_USERS and USR02. It retrieves only the exact user's administrative group (USR02-CLASS), never logon credentials or profile data. Missing user, blank administrative group or a group containing pattern characters returns DENIED, not EMPTY; S_USER_GRP display for the actual group must succeed before the exact AGR_USERS lookup. These checks are a candidate design, not proof of sufficient authorization. Existing PFCG/SE16N access does not imply USR02 table access. Do not request broader permissions solely to run this prototype. If the approved local environment does not permit the group lookup, an approved standard authorization API or other approved path is required instead.

AGR_USERS fields: AGR_NAME, UNAME, FROM_DAT, TO_DAT, COL_FLAG, ORG_FLAG, EXCLUDE. Preserve raw flags including unfamiliar values. Do not infer direct access from blank COL_FLAG or effective access from any flag. Dates are inclusive; IN_INTERVAL means only the date matches, not that access is effective. FUTURE, EXPIRED and INVALID intervals remain visible for analysis. No user master attributes returned, no logging or export of real data, no role changes, no RFC or explicit client override. Duplicate keys, identity mismatch and over 1000 rows return ERROR with no partial result. EMPTY means no matching stored assignment after checks, not proof that the user or role lacks effective access.

## Sources and local acceptance

- [AGR_USERS DDIC reference](https://www.sapdatasheet.org/abap/tabl/agr_users.html) (third-party).
- [SAP authorization objects in role administration](https://help.sap.com/docs/SAP_NETWEAVER_AS_ABAP_752/c6e6d078ab99452db94ed7b3b7bbcccf/ce17533e5ff4d064e10000000a114084.html).
- [SAP authorization checks](https://help.sap.com/saphelp_gbt10/helpdata/en/4c/a0ac7a68243b9ee10000000a42189b/content.htm?no_cache=true).

Verify all fields/keys and client dependency in SE11, authorization/FM signatures and local group semantics with authorized staff. Specifically review whether a direct USR02 group lookup is acceptable, additional row-level constraints, privacy, and group membership changes during the lookup. If not demonstrably appropriate, keep candidate disabled. Activate only in approved sandbox after predecessor acceptance. Pure policy ABAP Unit uses fictitious data and no SQL. Compare approved synthetic user/role pairs with PFCG/SUIM; test denied role, each denied table, missing/blank-group user, denied user group, wrong SID/client, invalid input, absent assignment, inclusive dates and raw flags. Trace authorized/denied requests to verify AGR_USERS is not read after any precondition failure. No real data in GitHub or external test logs.

No integration or merge before these gates pass. CI checks isolation, obvious forbidden SQL and the order of checks; it does not verify installed SAP behavior.

Review hardening: the group guard rejects pattern-like group values and failed lookups. The manifest checker explicitly recognizes the new isolated interface; the default demo remains byte-for-byte unchanged.
