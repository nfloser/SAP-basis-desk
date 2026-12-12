# BasisDesk sandbox acceptance from one branch

Use the same revision of this branch for every object. The reports run in a sandbox package approved for the tests. Keep screenshots and real system, role and user identifiers internal.

## Quick test of the local reader in SE38

Download the **basisdesk-local-sandbox** artifact from the green Repository checks run for the candidate. Extract the source ZIP and follow its INSTALL.md. It lists the 15 production objects for `ZBD_LOCAL_CHECK` in activation order, includes selection texts and supplies the ABAP Unit includes that fit this smaller package. Use it for the direct reader and comparison checks below. The full install is still needed for Explorer navigation and the launch/return check.

Run the optional [ZBD_LOCAL_DDIC_CHECK](zbd_local_ddic_check.prog.abap) first if the SAP Dictionary layout is uncertain. Create and activate just this report in SE38. Its [SAP runtime type inspection](https://help.sap.com/docs/SUPPORT_CONTENT/abapobjects/3353526555.html) checks the active field names used by the local readers and lists the required tables and structures with findings. Verify reported findings in SE11 before activating reader objects. Record the SAP_BASIS release and whether the report shows zero findings. Field availability is only one part of native acceptance. The probe reads no business records and performs no authorization or reader runtime tests.

## Install the full Explorer package

1. Download this branch as a ZIP from **Code → Download ZIP**. If abapGit is available and approved for the full sandbox package, import this branch into the approved development package. Both reports and their selection texts are part of the import.
2. For manual installation in SE80/SE24, follow the [object order](../docs/install-order.md). Activate the 45 interfaces and classes first, then the executable reports **ZBD_LOCAL_CHECK** and **ZBD_EXPLORER**, in that order. Add test includes after their production dependencies activate. The portable demo can keep its own program name.
3. Run **ZBD_EXPLORER** with **Browse landscape tree** selected and scope and role filters empty. Test the explorer and flat modes using the [acceptance matrix](../docs/acceptance.md). The optional [native preflight](../docs/m1-preflight.md) helps isolate activation and ALV issues.
4. For a manually created **ZBD_LOCAL_CHECK**, open **Text Elements → Selection Texts** in SE80. Add the following labels, save and activate. For a manual Explorer install also apply the [Explorer selection texts](../src/zbd_explorer.prog.xml).

| Field | Label |
| --- | --- |
| P_ROLE | Rolle |
| P_EXACT | Rolle nachschlagen |
| P_USAGE | Sammelrollen finden |
| P_MEMB | Mitglieder der Sammelrolle |
| P_ASSIGN | Benutzerzuordnung prüfen |
| P_CMP | Sammelrollen vergleichen |
| P_OTHER | Zweite Einzelrolle |
| P_USER | Benutzer |
| P_DATE | Stichtag |

## Check live reader results

| Mode | Input and comparison |
| --- | --- |
| Exact role | Enter a known role and compare the reported role type with its PFCG display. |
| Where used | Enter a single role, compare composite names with the authorized display of AGR_AGRS filtered by CHILD_AGR. |
| Members | Enter a composite role, compare member names with AGR_AGRS filtered by AGR_NAME. |
| Assignment | If the assignment reader and group lookup are approved, enter a known role, an exact user and a date. Compare the stored dates and date classification with the approved display of that assignment. |
| Compare parent composites | Enter two different existing single roles from the current client. Cross-check both usage lists with AGR_AGRS. Expect MATCH for a common parent, LEFT ONLY for a parent of the first role only, and RIGHT ONLY for a parent of the second role only. Repeat with one role having no parents, then two roles without parents. A missing, composite or unauthorized role must prevent a comparison. |
| Empty result | Query an authorized role with no membership in the selected direction. Expect a no-match message without rows. |
| Denied result | Use a sandbox test identity without the required display authorization. Expect a denial without result rows. |

Record the branch commit, SAP_BASIS release and actual activation/test outcome. Cross-client routing, live CTS and real changes require separate adapters and acceptance. The explorer's existing tree, comparison and migration modes use synthetic data.

After activating ZBD_LOCAL_CHECK, run ZBD_EXPLORER and select **Read local SAP data**. Clear all four system/client fields and the System/client (SID/NNN) multiple-selection list. You can prefill role, user and date on the first screen or enter them on the local screen. Choose the exact role, where-used, member, assignment or parent-comparison check there. F3 returns to the Explorer. Run ZBD_LOCAL_CHECK directly when diagnosing activation.

## Record the result

CI exercises the comparison service with stand-in readers, including denial of the second read and a reply for the wrong client. Record the actual SAP results for the same cases. Keep role names, user names and screenshots in the internal sandbox notes. Use the same revision for both reports and all class/test includes.

| Check | Expected evidence |
| --- | --- |
| Revision and platform | Full Git SHA, SAP_BASIS release and support package, SAP GUI release, and whether abapGit or manual install was used. |
| Activation and tests | Activation result for both reports; ABAP Unit executed, passed, failed and skipped counts. If blocked, record the affected object and exact redacted SAP message. |
| Entry and return | Start in the Explorer, launch the local reader using **Read local SAP data**, then return with F3. Run a flat synthetic list after returning. |
| Parent comparison | Record presence of the expected common and one-sided parents and compare against an authorized reference display. Swap the input roles; common parents stay MATCH and one-sided statuses swap. |
| Empty versus denied | With approved test roles, verify the empty result separately from denied access. Repeat the denied test with an authorized first role and a denied second role; the comparison must show no partial list. |

For a demo-only installation, use main or the portable report. The narrower [membership check](README.md) is available if only the membership reader is approved.
