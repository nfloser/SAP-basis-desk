CLASS zcl_bd_basket_review DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    CONSTANTS c_revision_limit TYPE i VALUE 100.
    CONSTANTS c_row_limit TYPE i VALUE 10000.
    CONSTANTS c_item_limit TYPE i VALUE 50.
    TYPES: BEGIN OF ty_revision,
             revision TYPE i,
             submitted_at TYPE timestamp,
             submission_state TYPE zcl_bd_demo_audit=>ty_state,
             items TYPE zcl_bd_change_basket=>ty_items,
             preview TYPE zcl_bd_change_basket=>ty_rows,
           END OF ty_revision,
           ty_revisions TYPE SORTED TABLE OF ty_revision WITH UNIQUE KEY revision,
           BEGIN OF ty_archive_row.
             INCLUDE TYPE zcl_bd_change_basket=>ty_row.
    TYPES:   revision TYPE i,
             submitted_at TYPE timestamp,
             submission_state TYPE zcl_bd_demo_audit=>ty_state,
           END OF ty_archive_row,
           ty_archive_rows TYPE STANDARD TABLE OF ty_archive_row WITH EMPTY KEY.
    TYPES: BEGIN OF ty_event,
             revision TYPE i,
             event_seq TYPE i,
             event_time TYPE timestamp,
             item_id TYPE i,
             system_id TYPE zif_bd_types=>ty_role-system_id,
             client_id TYPE zif_bd_types=>ty_role-client_id,
             old_role TYPE zif_bd_types=>ty_role-role_name,
             new_role TYPE zif_bd_types=>ty_role-role_name,
             key_date TYPE d,
             actor TYPE zcl_bd_demo_audit=>ty_actor,
             event_kind TYPE c LENGTH 16,
             state TYPE zcl_bd_demo_audit=>ty_state,
             reason TYPE zcl_bd_demo_audit=>ty_reason,
           END OF ty_event,
           ty_events TYPE STANDARD TABLE OF ty_event WITH EMPTY KEY.
    METHODS submit IMPORTING it_items TYPE zcl_bd_change_basket=>ty_items
                             it_preview TYPE zcl_bd_change_basket=>ty_rows
                   RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS sync IMPORTING it_items TYPE zcl_bd_change_basket=>ty_items
                           it_preview TYPE zcl_bd_change_basket=>ty_rows.
    METHODS decide IMPORTING it_items TYPE zcl_bd_change_basket=>ty_items
                             it_preview TYPE zcl_bd_change_basket=>ty_rows
                             iv_actor TYPE zcl_bd_demo_audit=>ty_actor
                             iv_decision TYPE c
                             iv_reason TYPE zcl_bd_demo_audit=>ty_reason
                   RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS revision IMPORTING iv_revision TYPE i
                     RETURNING VALUE(rs_revision) TYPE ty_revision.
    METHODS archive_rows IMPORTING iv_revision TYPE i
                         RETURNING VALUE(rt_rows) TYPE ty_archive_rows.
    METHODS revision_count RETURNING VALUE(rv_count) TYPE i.
    METHODS state RETURNING VALUE(rv_state) TYPE zcl_bd_demo_audit=>ty_state.
    METHODS history RETURNING VALUE(rt_events) TYPE ty_events.
    CLASS-METHODS valid_snapshot
      IMPORTING it_items TYPE zcl_bd_change_basket=>ty_items
                it_preview TYPE zcl_bd_change_basket=>ty_rows
      RETURNING VALUE(rv_valid) TYPE abap_bool.
  PRIVATE SECTION.
    DATA mt_items TYPE zcl_bd_change_basket=>ty_items.
    DATA mt_preview TYPE zcl_bd_change_basket=>ty_rows.
    DATA mt_events TYPE ty_events.
    DATA mt_revisions TYPE ty_revisions.
    DATA mv_archived_rows TYPE i.
    DATA mv_state TYPE zcl_bd_demo_audit=>ty_state.
    DATA mv_revision TYPE i.
    DATA mv_event TYPE i.
    METHODS record IMPORTING iv_actor TYPE zcl_bd_demo_audit=>ty_actor
                             iv_kind TYPE ty_event-event_kind
                             iv_reason TYPE zcl_bd_demo_audit=>ty_reason OPTIONAL.
ENDCLASS.

CLASS zcl_bd_basket_review IMPLEMENTATION.
  METHOD valid_snapshot.
    IF it_items IS INITIAL OR it_preview IS INITIAL.
      RETURN.
    ENDIF.
    DATA(lo_check) = NEW zcl_bd_change_basket( ).
    DATA lt_ids TYPE SORTED TABLE OF i WITH UNIQUE KEY table_line.
    DATA lv_position TYPE i.
    TYPES: BEGIN OF ty_operation,
             action TYPE zcl_bd_migration=>ty_step-action,
             object_name TYPE zcl_bd_migration=>ty_step-object_name,
             valid_from TYPE d,
             valid_to TYPE d,
           END OF ty_operation.
    DATA lt_operations TYPE SORTED TABLE OF ty_operation
      WITH UNIQUE KEY action object_name valid_from valid_to.
    LOOP AT it_items INTO DATA(ls_item).
      IF ls_item-item_id <= 0 OR zcl_bd_scoped_read=>valid_query( VALUE #(
           system_id = ls_item-system_id client_id = ls_item-client_id role_name = ls_item-old_role ) ) = abap_false
         OR zcl_bd_scoped_read=>valid_query( VALUE #(
           system_id = ls_item-system_id client_id = ls_item-client_id role_name = ls_item-new_role ) ) = abap_false.
        RETURN.
      ENDIF.
      INSERT ls_item-item_id INTO TABLE lt_ids.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
      DATA(ls_check) = ls_item.
      CLEAR ls_check-item_id.
      IF lo_check->stage( ls_check ) = 0.
        RETURN.
      ENDIF.
      DATA lv_seq TYPE i.
      DATA lv_gate TYPE i.
      CLEAR: lv_seq, lv_gate, lt_operations.
      LOOP AT it_preview INTO DATA(ls_row) WHERE item_id = ls_item-item_id.
        lv_seq = lv_seq + 1.
        lv_position = lv_position + 1.
        IF ls_row <> it_preview[ lv_position ].
          RETURN.
        ENDIF.
        INSERT CORRESPONDING ty_operation( ls_row ) INTO TABLE lt_operations.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.
        IF ls_row-action = 'ADD_DIRECT' OR ls_row-action = 'REVIEW_INHERITED'
           OR ls_row-action = 'REVIEW_HISTORY'.
          IF ls_row-object_name IS INITIAL OR strlen( ls_row-object_name ) > 12
             OR ls_row-object_name CA '*+?'
             OR zcl_bd_assignments=>valid_date( ls_row-valid_from ) = abap_false
             OR zcl_bd_assignments=>valid_date( ls_row-valid_to ) = abap_false
             OR ls_row-valid_from > ls_row-valid_to
             OR ( ls_row-action = 'ADD_DIRECT' AND ls_row-valid_to < ls_item-key_date )
             OR ( ls_row-action = 'REVIEW_HISTORY' AND ls_row-valid_to >= ls_item-key_date ).
            RETURN.
          ENDIF.
        ELSEIF ls_row-valid_from IS NOT INITIAL OR ls_row-valid_to IS NOT INITIAL.
          RETURN.
        ENDIF.
        IF ls_row-action = 'ADD_MEMBERSHIP' AND
           ( ls_row-object_name IS INITIAL OR ls_row-object_name CA '*+?'
             OR ls_row-object_name = ls_item-old_role OR ls_row-object_name = ls_item-new_role ).
          RETURN.
        ENDIF.
        IF ( ls_row-action = 'VERIFY_NEW' OR ls_row-action = 'CTS_CREATE_VERIFY'
             OR ls_row-action = 'CTS_DELETE_PREPARE' OR ls_row-action = 'CTS_DELETE_VERIFY' )
           AND ls_row-object_name IS NOT INITIAL.
          RETURN.
        ENDIF.
        IF ls_row-step_no <> lv_seq
           OR ls_row-system_id <> ls_item-system_id OR ls_row-client_id <> ls_item-client_id
           OR ls_row-old_role <> ls_item-old_role OR ls_row-new_role <> ls_item-new_role
           OR ls_row-key_date <> ls_item-key_date
           OR ( ls_row-status <> 'PREVIEW' AND ls_row-status <> 'REVIEW'
                AND ls_row-status <> 'MANUAL_GATE' ).
          RETURN.
        ENDIF.
        CASE ls_row-action.
          WHEN 'COPY_ROLE'.
            IF lv_gate <> 0 OR ls_row-status <> 'PREVIEW'
               OR ls_row-object_name <> ls_item-new_role.
              RETURN.
            ENDIF.
            lv_gate = 1.
          WHEN 'GENERATE_PROFILE'.
            IF lv_gate <> 1 OR ls_row-status <> 'MANUAL_GATE'
               OR ls_row-object_name <> ls_item-new_role.
              RETURN.
            ENDIF.
            lv_gate = 2.
          WHEN 'ADD_MEMBERSHIP' OR 'ADD_DIRECT'.
            IF lv_gate <> 2 OR ls_row-status <> 'PREVIEW'.
              RETURN.
            ENDIF.
          WHEN 'REVIEW_INHERITED' OR 'REVIEW_HISTORY'.
            IF lv_gate <> 2 OR ls_row-status <> 'REVIEW'.
              RETURN.
            ENDIF.
          WHEN 'VERIFY_NEW'.
            IF lv_gate <> 2 OR ls_row-status <> 'MANUAL_GATE'.
              RETURN.
            ENDIF.
            lv_gate = 3.
          WHEN 'CTS_CREATE_VERIFY'.
            IF lv_gate <> 3 OR ls_row-status <> 'MANUAL_GATE'.
              RETURN.
            ENDIF.
            lv_gate = 4.
          WHEN 'CTS_DELETE_PREPARE'.
            IF lv_gate <> 4 OR ls_row-status <> 'MANUAL_GATE'.
              RETURN.
            ENDIF.
            lv_gate = 5.
          WHEN 'RETIRE_OLD_LINKS'.
            IF lv_gate <> 5 OR ls_row-status <> 'MANUAL_GATE'
               OR ls_row-object_name <> ls_item-old_role.
              RETURN.
            ENDIF.
            lv_gate = 6.
          WHEN 'DELETE_OLD_ROLE'.
            IF lv_gate <> 6 OR ls_row-status <> 'MANUAL_GATE'
               OR ls_row-object_name <> ls_item-old_role.
              RETURN.
            ENDIF.
            lv_gate = 7.
          WHEN 'CTS_DELETE_VERIFY'.
            IF lv_gate <> 7 OR ls_row-status <> 'MANUAL_GATE'.
              RETURN.
            ENDIF.
            lv_gate = 8.
          WHEN OTHERS.
            RETURN.
        ENDCASE.
      ENDLOOP.
      IF lv_gate <> 8.
        RETURN.
      ENDIF.
    ENDLOOP.
    IF lines( lo_check->entries( ) ) <> lines( it_items ).
      RETURN.
    ENDIF.
    LOOP AT it_preview INTO ls_row.
      READ TABLE lt_ids TRANSPORTING NO FIELDS WITH TABLE KEY table_line = ls_row-item_id.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
    ENDLOOP.
    rv_valid = abap_true.
  ENDMETHOD.

  METHOD submit.
    sync( it_items = it_items it_preview = it_preview ).
    IF mv_revision > 0 AND mv_state <> 'STALE'
       AND mt_items = it_items AND mt_preview = it_preview.
      record( iv_actor = zcl_bd_demo_audit=>c_author iv_kind = 'REFUSED'
        iv_reason = 'Identical revision already submitted' ).
      RETURN.
    ENDIF.
    IF mv_revision >= c_revision_limit
       OR lines( it_items ) > c_item_limit
       OR lines( it_preview ) > c_row_limit - mv_archived_rows.
      record( iv_actor = zcl_bd_demo_audit=>c_author iv_kind = 'REFUSED'
        iv_reason = 'Revision archive capacity reached; export before restarting' ).
      RETURN.
    ENDIF.
    mv_revision = mv_revision + 1.
    mt_items = it_items.
    mt_preview = it_preview.
    mv_state = 'BLOCKED'.
    IF valid_snapshot( it_items = mt_items it_preview = mt_preview ) = abap_true.
      mv_state = 'OPEN'.
      rv_ok = abap_true.
    ENDIF.
    DATA ls_revision TYPE ty_revision.
    ls_revision-revision = mv_revision.
    GET TIME STAMP FIELD ls_revision-submitted_at.
    ls_revision-submission_state = mv_state.
    ls_revision-items = mt_items.
    ls_revision-preview = mt_preview.
    INSERT ls_revision INTO TABLE mt_revisions.
    mv_archived_rows = mv_archived_rows + lines( mt_preview ).
    record( iv_actor = zcl_bd_demo_audit=>c_author iv_kind = 'SUBMITTED' ).
  ENDMETHOD.

  METHOD sync.
    IF mv_revision > 0 AND mv_state <> 'STALE'
       AND ( mt_items <> it_items OR mt_preview <> it_preview ).
      mv_state = 'STALE'.
      record( iv_actor = zcl_bd_demo_audit=>c_author iv_kind = 'INVALIDATED'
        iv_reason = 'Basket or preview changed; submit a new revision' ).
    ENDIF.
  ENDMETHOD.

  METHOD decide.
    sync( it_items = it_items it_preview = it_preview ).
    IF mv_state <> 'OPEN' OR iv_actor <> zcl_bd_demo_audit=>c_reviewer
       OR ( iv_decision <> 'A' AND iv_decision <> 'R' ) OR iv_reason IS INITIAL.
      record( iv_actor = iv_actor iv_kind = 'REFUSED' iv_reason = iv_reason ).
      RETURN.
    ENDIF.
    IF iv_decision = 'A'.
      mv_state = 'DEMO_APPROVED'.
      record( iv_actor = iv_actor iv_kind = 'DEMO_APPROVAL' iv_reason = iv_reason ).
    ELSE.
      mv_state = 'DEMO_REJECTED'.
      record( iv_actor = iv_actor iv_kind = 'DEMO_REJECTION' iv_reason = iv_reason ).
    ENDIF.
    rv_ok = abap_true.
  ENDMETHOD.

  METHOD record.
    DATA ls_base TYPE ty_event.
    mv_event = mv_event + 1.
    ls_base-revision = mv_revision.
    ls_base-event_seq = mv_event.
    GET TIME STAMP FIELD ls_base-event_time.
    ls_base-actor = iv_actor.
    ls_base-event_kind = iv_kind.
    ls_base-state = mv_state.
    ls_base-reason = iv_reason.
    IF mt_items IS INITIAL.
      APPEND ls_base TO mt_events.
      RETURN.
    ENDIF.
    LOOP AT mt_items INTO DATA(ls_item).
      DATA(ls_event) = ls_base.
      MOVE-CORRESPONDING ls_item TO ls_event.
      APPEND ls_event TO mt_events.
    ENDLOOP.
  ENDMETHOD.
  METHOD revision.
    READ TABLE mt_revisions INTO rs_revision WITH TABLE KEY revision = iv_revision.
  ENDMETHOD.
  METHOD archive_rows.
    DATA(ls_revision) = revision( iv_revision ).
    LOOP AT ls_revision-preview INTO DATA(ls_step).
      DATA(ls_row) = CORRESPONDING ty_archive_row( ls_step ).
      ls_row-revision = ls_revision-revision.
      ls_row-submitted_at = ls_revision-submitted_at.
      ls_row-submission_state = ls_revision-submission_state.
      APPEND ls_row TO rt_rows.
    ENDLOOP.
  ENDMETHOD.
  METHOD revision_count.
    rv_count = lines( mt_revisions ).
  ENDMETHOD.
  METHOD state.
    rv_state = mv_state.
  ENDMETHOD.
  METHOD history.
    rt_events = mt_events.
  ENDMETHOD.
ENDCLASS.
