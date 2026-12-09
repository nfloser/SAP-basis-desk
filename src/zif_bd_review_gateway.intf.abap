INTERFACE zif_bd_review_gateway PUBLIC.
  TYPES ty_id TYPE c LENGTH 32.
  TYPES ty_status TYPE c LENGTH 16.
  TYPES: BEGIN OF ty_record,
           revision_id TYPE ty_id,
           version TYPE i,
           author TYPE zcl_bd_demo_audit=>ty_actor,
           state TYPE ty_status,
           items TYPE zcl_bd_change_basket=>ty_items,
           preview TYPE zcl_bd_change_basket=>ty_rows,
         END OF ty_record,
         BEGIN OF ty_view,
           status TYPE ty_status,
           actor TYPE zcl_bd_demo_audit=>ty_actor,
           record TYPE ty_record,
           current_items TYPE zcl_bd_change_basket=>ty_items,
           current_preview TYPE zcl_bd_change_basket=>ty_rows,
         END OF ty_view,
         BEGIN OF ty_event,
           revision_id TYPE ty_id,
           command_id TYPE ty_id,
           previous_version TYPE i,
           new_version TYPE i,
           actor TYPE zcl_bd_demo_audit=>ty_actor,
           new_state TYPE ty_status,
           reason TYPE zcl_bd_demo_audit=>ty_reason,
         END OF ty_event,
         BEGIN OF ty_receipt,
           status TYPE ty_status,
           actor TYPE zcl_bd_demo_audit=>ty_actor,
           event TYPE ty_event,
         END OF ty_receipt.
  " Gateway derives identity and checks review access to every item, never from UI flags.
  METHODS read_for_review
    IMPORTING iv_revision TYPE ty_id
    RETURNING VALUE(rs_view) TYPE ty_view.
  " Atomically recheck identity, access, version and authoritative preview,
  " store new state AND event, with unique command identity. No partial commit.
  " COMMITTED, CONFLICT, DENIED, ERROR (known rollback), or UNKNOWN (uncertain).
  METHODS commit_decision
    IMPORTING is_expected TYPE ty_view
              is_next TYPE ty_record
              is_event TYPE ty_event
    RETURNING VALUE(rv_status) TYPE ty_status.
  " Authorize the current actor and all affected scopes before looking up a committed event.
  " No write, no automatic retry, no receipt for another actor.
  METHODS lookup_decision
    IMPORTING iv_revision TYPE ty_id
              iv_command TYPE ty_id
    RETURNING VALUE(rs_receipt) TYPE ty_receipt.
ENDINTERFACE.
