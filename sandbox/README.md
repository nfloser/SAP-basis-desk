# Native local membership check

This candidate runs in the current SAP system and client. Use an approved sandbox and install the dependencies from this same branch. The candidate is outside the abapGit import folder and is installed explicitly.

1. Activate the existing BasisDesk types, role reader interface and ALV class. Activate the membership reader interface, local role and membership policies, and local membership reader from this branch in the documented dependency order.
2. In SE80 create executable program `ZBD_MEMBERSHIP_CHECK` in the approved sandbox package. Paste the source in this folder, syntax check and activate.
3. In the program's selection texts, set `P_ROLE` to **Rolle**, `P_USAGE` to **Sammelrollen finden**, and `P_MEMB` to **Mitglieder anzeigen**.
4. For usage, enter an exact existing single role and compare the rows with the approved display of `AGR_AGRS` filtered by `CHILD_AGR` in the current client. For members, enter an exact composite and compare with `AGR_NAME`.
5. Check an authorized role without matches and a role or table access refused by the sandbox authorization configuration. The first is empty and the second must show an error without rows. Check the generated column labels. Record only anonymized outcomes.
