# Batch migration preview

P_BATCH uses the native SAP multiple-selection dialog S_SCOPE for exact synthetic system/client pairs in SID/NNN format. Leave P_SYS, P_CLNT, comparison targets and P_USER blank; provide P_ROLE, P_NEW and P_DATE. Select only included exact values. Exclusions, wildcards, intervals, malformed pairs and empty lists are rejected. Duplicate selections are deduplicated and scope order is deterministic.

Every selected scope is evaluated using the existing single-role preview, including its dependency and validity checks. Unknown or absent source roles and existing target roles block that scope. If any scope is blocked, the entire batch is held: the result contains only BLOCKED diagnostics and one HELD row for each otherwise eligible scope. No proposed steps are displayed for a partially blocked batch. An unblocked batch displays per-scope ordered preview steps with global sequence numbers. All manual checks remain outstanding. This does not imply a cross-system transaction, actual transport sequence or permission to perform any action.

Batch audit/approval is not implemented. P_AUDIT remains restricted to P_PLAN because its snapshot identity is single-scope. No database, new DDIC object, RFC or write operation is introduced. Use only synthetic inputs.

## Sandbox acceptance

- S_SCOPE: DEV/100, DEV/200, QAS/100; P_ROLE=DEMO_READER; P_NEW=DEMO_NEW; P_DATE=20260101. Three copy proposals, per-scope membership/assignment steps, expired DEV/200 assignment reviewed rather than reactivated.
- Change P_NEW to DEMO_REVIEW: QAS/100 target collision; all other scopes HELD; no copy or assignment proposals.
- Add DEV/999: missing source diagnostic, other scopes held.
- Duplicate or reorder input scopes: identical output. Try exclusion, pattern, interval, malformed key and empty selection: reject.
- Clear S_SCOPE before switching modes; P_AUDIT cannot be combined with P_BATCH.
- Verify export, Back navigation and ABAP Unit in both report variants.
