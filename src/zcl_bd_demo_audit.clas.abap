CLASS zcl_bd_demo_audit DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES ty_actor TYPE c LENGTH 12.
    TYPES ty_reason TYPE c LENGTH 80.
    TYPES ty_state TYPE c LENGTH 16.
    TYPES: BEGIN OF ty_event,
             preview_id TYPE c LENGTH 12,
             seq_no TYPE i,
             event_time TYPE timestamp,
             system_id TYPE zif_bd_types=>ty_role-system_id,
             client_id TYPE zif_bd_types=>ty_role-client_id,
             old_role TYPE zif_bd_types=>ty_role-role_name,
             new_role TYPE zif_bd_types=>ty_role-role_name,
             key_date TYPE d,
             actor TYPE ty_actor,
             event_kind TYPE c LENGTH 16,
             state TYPE ty_state,
             reason TYPE ty_reason,
             detail TYPE c LENGTH 100,
           END OF ty_event,
           ty_events TYPE STANDARD TABLE OF ty_event WITH EMPTY KEY.
    CONSTANTS c_author TYPE ty_actor VALUE 'DEMO_AUTHOR'.
    CONSTANTS c_reviewer TYPE ty_actor VALUE 'DEMO_REVIEW'.
    METHODS constructor IMPORTING it_preview TYPE zcl_bd_migration=>ty_steps.
    METHODS decide IMPORTING it_current TYPE zcl_bd_migration=>ty_steps
                             iv_actor TYPE ty_actor
                             iv_decision TYPE c
                             iv_reason TYPE ty_reason
                   RETURNING VALUE(rv_accepted) TYPE abap_bool.
    METHODS history RETURNING VALUE(rt_events) TYPE ty_events.
    METHODS state RETURNING VALUE(rv_state) TYPE ty_state.
  PRIVATE SECTION.
    DATA mt_snapshot TYPE zcl_bd_migration=>ty_steps.
    DATA mt_events TYPE ty_events.
    DATA mv_state TYPE ty_state.
    METHODS record IMPORTING iv_actor TYPE ty_actor
                             iv_kind TYPE ty_event-event_kind
                             iv_reason TYPE ty_reason OPTIONAL
                             iv_detail TYPE ty_event-detail OPTIONAL.
ENDCLASS.

CLASS zcl_bd_demo_audit IMPLEMENTATION.
  METHOD constructor.
    mt_snapshot = it_preview.
    mv_state = 'OPEN'.
    READ TABLE mt_snapshot INDEX 1 INTO DATA(ls_first).
    IF sy-subrc <> 0 OR ls_first-system_id IS INITIAL
       OR ls_first-old_role IS INITIAL OR ls_first-new_role IS INITIAL
       OR ls_first-old_role = ls_first-new_role
       OR zcl_bd_assignments=>valid_date( ls_first-key_date ) = abap_false.
      mv_state = 'BLOCKED'.
    ENDIF.
    DATA lv_seq TYPE i.
    LOOP AT mt_snapshot INTO DATA(ls_step).
      lv_seq = lv_seq + 1.
      IF ls_step-step_no <> lv_seq
         OR ls_step-system_id <> ls_first-system_id
         OR ls_step-client_id <> ls_first-client_id
         OR ls_step-old_role <> ls_first-old_role
         OR ls_step-new_role <> ls_first-new_role
         OR ls_step-key_date <> ls_first-key_date
         OR ( ls_step-status <> 'PREVIEW' AND ls_step-status <> 'REVIEW'
              AND ls_step-status <> 'MANUAL_GATE' ).
        mv_state = 'BLOCKED'.
      ENDIF.
    ENDLOOP.
    record( iv_actor = c_author iv_kind = 'SUBMITTED'
            iv_detail = 'Synthetic preview snapshot; no actual change request.' ).
  ENDMETHOD.

  METHOD decide.
    rv_accepted = abap_false.
    IF mv_state <> 'OPEN'.
      record( iv_actor = iv_actor iv_kind = 'REFUSED' iv_reason = iv_reason
              iv_detail = 'Preview is blocked, stale or already decided.' ).
      RETURN.
    ENDIF.
    IF iv_actor <> c_reviewer.
      record( iv_actor = iv_actor iv_kind = 'REFUSED' iv_reason = iv_reason
              iv_detail = 'Only the distinct simulated reviewer may decide.' ).
      RETURN.
    ENDIF.
    IF ( iv_decision <> 'A' AND iv_decision <> 'R' ) OR iv_reason IS INITIAL.
      record( iv_actor = iv_actor iv_kind = 'REFUSED' iv_reason = iv_reason
              iv_detail = 'A or R and a non-empty reason are required.' ).
      RETURN.
    ENDIF.
    IF it_current <> mt_snapshot.
      mv_state = 'STALE'.
      record( iv_actor = iv_actor iv_kind = 'REFUSED' iv_reason = iv_reason
              iv_detail = 'Current preview differs; regenerate and review a new snapshot.' ).
      RETURN.
    ENDIF.
    IF iv_decision = 'A'.
      mv_state = 'DEMO_APPROVED'.
      record( iv_actor = iv_actor iv_kind = 'DEMO_APPROVAL' iv_reason = iv_reason
              iv_detail = 'Preview only. Manual gates, authorizations and actual approvals remain open.' ).
    ELSE.
      mv_state = 'DEMO_REJECTED'.
      record( iv_actor = iv_actor iv_kind = 'DEMO_REJECTION' iv_reason = iv_reason
              iv_detail = 'Preview rejected; no execution path exists.' ).
    ENDIF.
    rv_accepted = abap_true.
  ENDMETHOD.

  METHOD record.
    DATA ls_event TYPE ty_event.
    ls_event-preview_id = 'DEMO-1'.
    ls_event-seq_no = lines( mt_events ) + 1.
    GET TIME STAMP FIELD ls_event-event_time.
    READ TABLE mt_snapshot INDEX 1 INTO DATA(ls_first).
    IF sy-subrc = 0.
      ls_event-system_id = ls_first-system_id.
      ls_event-client_id = ls_first-client_id.
      ls_event-old_role = ls_first-old_role.
      ls_event-new_role = ls_first-new_role.
      ls_event-key_date = ls_first-key_date.
    ENDIF.
    ls_event-actor = iv_actor.
    ls_event-event_kind = iv_kind.
    ls_event-state = mv_state.
    ls_event-reason = iv_reason.
    ls_event-detail = iv_detail.
    APPEND ls_event TO mt_events.
  ENDMETHOD.

  METHOD history.
    rt_events = mt_events.
  ENDMETHOD.

  METHOD state.
    rv_state = mv_state.
  ENDMETHOD.
ENDCLASS.
