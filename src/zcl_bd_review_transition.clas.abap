CLASS zcl_bd_review_transition DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_command,
             revision_id TYPE zif_bd_review_gateway=>ty_id,
             command_id TYPE zif_bd_review_gateway=>ty_id,
             expected_version TYPE i,
             decision TYPE c LENGTH 1,
             reason TYPE zcl_bd_demo_audit=>ty_reason,
           END OF ty_command.
    CLASS-METHODS decide
      IMPORTING io_gateway TYPE REF TO zif_bd_review_gateway
                is_command TYPE ty_command
      RETURNING VALUE(rv_status) TYPE zif_bd_review_gateway=>ty_status.
    CLASS-METHODS reconcile
      IMPORTING io_gateway TYPE REF TO zif_bd_review_gateway
                is_command TYPE ty_command
      RETURNING VALUE(rv_status) TYPE zif_bd_review_gateway=>ty_status.
  PRIVATE SECTION.
    CLASS-METHODS valid_command IMPORTING is_command TYPE ty_command
      RETURNING VALUE(rv_valid) TYPE abap_bool.
ENDCLASS.

CLASS zcl_bd_review_transition IMPLEMENTATION.
  METHOD valid_command.
    rv_valid = xsdbool( is_command-revision_id IS NOT INITIAL
      AND is_command-command_id IS NOT INITIAL AND is_command-expected_version > 0
      AND is_command-expected_version < 2147483647 AND is_command-reason IS NOT INITIAL
      AND ( is_command-decision = 'A' OR is_command-decision = 'R' ) ).
  ENDMETHOD.

  METHOD decide.
    rv_status = 'INVALID'.
    IF valid_command( is_command ) = abap_false.
      RETURN.
    ENDIF.
    rv_status = 'ERROR'.
    IF io_gateway IS NOT BOUND.
      RETURN.
    ENDIF.
    TRY.
        DATA(ls_view) = io_gateway->read_for_review( is_command-revision_id ).
      CATCH cx_root.
        RETURN.
    ENDTRY.
    CASE ls_view-status.
      WHEN 'DENIED' OR 'NOT_FOUND' OR 'UNAVAILABLE'.
        rv_status = ls_view-status.
        RETURN.
      WHEN 'OK'.
        " Continue only with an authorized, complete view from the trusted gateway.
      WHEN OTHERS.
        RETURN.
    ENDCASE.
    IF ls_view-record-revision_id <> is_command-revision_id
       OR ls_view-record-version < 1 OR ls_view-record-author IS INITIAL
       OR ls_view-actor IS INITIAL.
      RETURN.
    ENDIF.
    IF ls_view-actor = ls_view-record-author.
      rv_status = 'DENIED'.
      RETURN.
    ENDIF.
    IF ls_view-record-version <> is_command-expected_version.
      rv_status = 'CONFLICT'.
      RETURN.
    ENDIF.
    IF ls_view-record-state <> 'OPEN'.
      rv_status = 'TERMINAL'.
      RETURN.
    ENDIF.
    IF lines( ls_view-record-items ) > zcl_bd_basket_review=>c_item_limit
       OR lines( ls_view-record-preview ) > zcl_bd_basket_review=>c_row_limit
       OR zcl_bd_basket_review=>valid_snapshot(
         it_items = ls_view-record-items it_preview = ls_view-record-preview ) = abap_false
       OR ls_view-record-version = 2147483647.
      RETURN.
    ENDIF.
    IF ls_view-current_items <> ls_view-record-items
       OR ls_view-current_preview <> ls_view-record-preview.
      rv_status = 'STALE'.
      RETURN.
    ENDIF.
    DATA(ls_next) = ls_view-record.
    ls_next-version = ls_next-version + 1.
    IF is_command-decision = 'A'.
      ls_next-state = 'APPROVED'.
    ELSE.
      ls_next-state = 'REJECTED'.
    ENDIF.
    DATA(ls_event) = VALUE zif_bd_review_gateway=>ty_event(
      revision_id = ls_next-revision_id command_id = is_command-command_id
      previous_version = ls_view-record-version new_version = ls_next-version
      actor = ls_view-actor new_state = ls_next-state reason = is_command-reason ).
    " Exceptions or an unrecognized write outcome cannot prove rollback.
    rv_status = 'UNKNOWN'.
    TRY.
        DATA(lv_result) = io_gateway->commit_decision( is_expected = ls_view
          is_next = ls_next is_event = ls_event ).
        CASE lv_result.
          WHEN 'COMMITTED' OR 'CONFLICT' OR 'DENIED' OR 'ERROR' OR 'UNKNOWN'.
            rv_status = lv_result.
        ENDCASE.
      CATCH cx_root.
        RETURN.
    ENDTRY.
  ENDMETHOD.

  METHOD reconcile.
    rv_status = 'INVALID'.
    IF valid_command( is_command ) = abap_false.
      RETURN.
    ENDIF.
    rv_status = 'UNKNOWN'.
    IF io_gateway IS NOT BOUND.
      RETURN.
    ENDIF.
    TRY.
        DATA(ls_receipt) = io_gateway->lookup_decision(
          iv_revision = is_command-revision_id iv_command = is_command-command_id ).
      CATCH cx_root.
        RETURN.
    ENDTRY.
    CASE ls_receipt-status.
      WHEN 'DENIED'.
        rv_status = 'DENIED'.
        RETURN.
      WHEN 'NOT_RECORDED'.
        " Absence alone does not establish that a previous transaction cannot finish.
        rv_status = 'NOT_RECORDED'.
        RETURN.
      WHEN 'COMMITTED'.
      WHEN OTHERS.
        RETURN.
    ENDCASE.
    DATA lv_state TYPE zif_bd_review_gateway=>ty_status.
    IF is_command-decision = 'A'.
      lv_state = 'APPROVED'.
    ELSE.
      lv_state = 'REJECTED'.
    ENDIF.
    IF ls_receipt-actor IS INITIAL OR ls_receipt-event-actor <> ls_receipt-actor
       OR ls_receipt-event-revision_id <> is_command-revision_id
       OR ls_receipt-event-command_id <> is_command-command_id
       OR ls_receipt-event-previous_version <> is_command-expected_version
       OR ls_receipt-event-new_version <> is_command-expected_version + 1
       OR ls_receipt-event-new_state <> lv_state
       OR ls_receipt-event-reason <> is_command-reason.
      RETURN.
    ENDIF.
    rv_status = 'COMMITTED'.
  ENDMETHOD.
ENDCLASS.
