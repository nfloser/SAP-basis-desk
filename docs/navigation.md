# Session navigation and favorites

The native explorer toolbar offers Back and Forward for visited tree nodes. Consecutive identical visits are not duplicated; navigating to a new node after Back discards forward history. History is capped at 100 visits and uses the exact keys generated for the filtered session. A history move is committed only after the target is accepted by the workspace; a full five-role workspace can refuse a role reopening. Pair inspection/difference views are not history entries. Back/Forward traverse visited tree nodes, not the pair view itself. The tree selection highlight may differ from the displayed node until native frontend behavior is verified.

Right-click a role to Add favorite or Remove favorite. Right-click ALL to see up to ten favorite role entries with full SID/client/name labels. Favorites refer only to this session's filtered tree, do not persist and do not close or open roles until chosen. Unknown nodes/menu codes are ignored. Closing a role does not remove its favorite. No database or personal configuration writes.

ZCL_BD_NAVIGATION is a pure model, activated after the role workspace and before the GUI explorer. The portable report excludes this optional feature.

## Sandbox acceptance

- Visit ALL, DEV/100 DEMO_READER and DEV/200 DEMO_READER. Back and Forward restore exact roles and scopes; repeated clicks do not duplicate visits. Back then choose QAS: forward disabled.
- Favorite both same-name roles; root menu opens each exact identity. Remove one favorite; the other remains. Verify closed favorite reopens, filter isolation and re-entry clears history and favorites.
- Verify navigation preserves basket entries, and failed role reopen leaves history cursor unchanged. Unit tests cover limits beyond demo fixture size.
- Native GUI/runtime verification remains #7.
