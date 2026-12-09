# Whole-basket simulated review

Right-click ALL and use Basket: submit demo revision. The model stores a private copy of the exact item list and ordered preview, assigns a local revision number and validates every item/step scope, sequence, allowed action/status and the complete ordered mandatory gate chain. This is structural validation, not an independent proof of inventory completeness; the GUI supplies a freshly calculated preview. Empty, held, blocked or inconsistent snapshots are not reviewable. The history contains one event per affected item with revision and shared sequence/time, fictional actor, exact scope/old/new/date and reason. No real identity verification or actual authorization.

Right-click ALL to simulate reviewer approve/reject or demonstrate self-review refusal. Enter a fictional reason. Only the fictional DEMO_REVIEW label may decide an OPEN revision. Subsequent decisions and identical resubmissions of a non-stale revision are refused. Any basket or preview mutation invalidates the revision, including after simulated approval. Submit a new revision to review again, including when a previously invalidated basket has been restored to its old contents. The old event rows remain; only the current exact preview snapshot is held privately. Neither history nor snapshots persist after exit. The basket preview's original manual gates remain, even on DEMO_APPROVED. No execution or transport action exists.

Separate resizable SALV history panel and preview support export using standard functions. All data must be synthetic. Actual GUI popup, pane lifecycle, ABAP Unit and export require sandbox testing.

## Acceptance

- Stage DEV/100 and DEV/200 DEMO_READER -> DEMO_NEW; submit: OPEN. Self-review refused, simulated reviewer approves: DEMO_APPROVED. Both item identities appear for each event.
- Remove DEV/200: STALE and prior events remain. Submit again: new OPEN revision. Reject and retry; terminal refusal.
- Stage a collision: BLOCKED, approve refused. Cancel reason dialog: no decision. No real action even after demo approval.
- Test empty basket, re-entry, export, pane resizing. Run basket review unit tests. Portable output unchanged.
