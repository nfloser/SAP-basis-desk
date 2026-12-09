CLASS zcl_bd_execution_cursor DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_receipt,
             revision_id TYPE zif_bd_review_gateway=>ty_id,
             version TYPE i,
             position TYPE i,
             evidence_id TYPE zif_bd_review_gateway=>ty_id,
             step TYPE zcl_bd_change_basket=>ty_row,
             outcome TYPE zif_bd_review_gateway=>ty_status,
           END OF ty_receipt,
           ty_receipts TYPE STANDARD TABLE OF ty_receipt WITH EMPTY KEY,
           BEGIN OF ty_result,
             status TYPE zif_bd_review_gateway=>ty_status,
             completed TYPE i,
             position TYPE i,
             step TYPE zcl_bd_change_basket=>ty_row,
           END OF ty_result.
    CLASS-METHODS inspect
      IMPORTING is_record TYPE zif_bd_review_gateway=>ty_record
                is_approval TYPE zif_bd_review_gateway=>ty_event
                it_receipts TYPE ty_receipts
      RETURNING VALUE(rs_result) TYPE ty_result.
ENDCLASS.

CLASS zcl_bd_execution_cursor IMPLEMENTATION.
  METHOD inspect.
    " Structural inspection only. Neither inputs nor outputs grant authority.
    rs_result-status = 'INVALID'.
    IF is_record-revision_id IS INITIAL OR is_record-version < 2
       OR is_record-state <> 'APPROVED' OR is_record-author IS INITIAL
       OR is_approval-revision_id <> is_record-revision_id
       OR is_approval-command_id IS INITIAL OR is_approval-actor IS INITIAL
       OR is_approval-actor = is_record-author OR is_approval-reason IS INITIAL
       OR is_approval-new_state <> 'APPROVED'
       OR is_approval-new_version <> is_record-version
       OR is_approval-previous_version <> is_record-version - 1
       OR lines( is_record-items ) > zcl_bd_basket_review=>c_item_limit
       OR lines( is_record-preview ) > zcl_bd_basket_review=>c_row_limit
       OR lines( it_receipts ) > lines( is_record-preview ).
      RETURN.
    ENDIF.
    IF zcl_bd_basket_review=>valid_snapshot(
         it_items = is_record-items it_preview = is_record-preview ) = abap_false.
      RETURN.
    ENDIF.
    " Refuse interleaved item groups or any noncanonical global step order.
    DATA lt_ordered TYPE zcl_bd_change_basket=>ty_rows.
    LOOP AT is_record-items INTO DATA(ls_item).
      LOOP AT is_record-preview INTO DATA(ls_row) WHERE item_id = ls_item-item_id.
        APPEND ls_row TO lt_ordered.
      ENDLOOP.
    ENDLOOP.
    IF lt_ordered <> is_record-preview.
      RETURN.
    ENDIF.
    DATA lt_evidence TYPE SORTED TABLE OF zif_bd_review_gateway=>ty_id
      WITH UNIQUE KEY table_line.
    DATA lv_position TYPE i.
    DATA lv_completed TYPE i.
    DATA lv_stop TYPE zif_bd_review_gateway=>ty_status.
    LOOP AT it_receipts INTO DATA(ls_receipt).
      lv_position = lv_position + 1.
      IF lv_stop IS NOT INITIAL OR ls_receipt-position <> lv_position
         OR ls_receipt-revision_id <> is_record-revision_id
         OR ls_receipt-version <> is_record-version
         OR ls_receipt-step <> lt_ordered[ lv_position ]
         OR ls_receipt-evidence_id IS INITIAL.
        RETURN.
      ENDIF.
      INSERT ls_receipt-evidence_id INTO TABLE lt_evidence.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
      CASE ls_receipt-outcome.
        WHEN 'FAILED'.
          lv_stop = 'FAILED'.
        WHEN 'UNKNOWN'.
          lv_stop = 'UNCERTAIN'.
        WHEN 'ACTION_DONE'.
          IF ls_receipt-step-status <> 'PREVIEW'.
            RETURN.
          ENDIF.
          lv_completed = lv_completed + 1.
        WHEN 'MANUAL_DONE'.
          IF ls_receipt-step-status <> 'MANUAL_GATE'.
            RETURN.
          ENDIF.
          lv_completed = lv_completed + 1.
        WHEN 'REVIEW_DONE'.
          IF ls_receipt-step-status <> 'REVIEW'.
            RETURN.
          ENDIF.
          lv_completed = lv_completed + 1.
        WHEN OTHERS.
          RETURN.
      ENDCASE.
    ENDLOOP.
    rs_result-completed = lv_completed.
    IF lv_stop IS NOT INITIAL.
      rs_result-status = lv_stop.
      RETURN.
    ENDIF.
    IF lv_completed = lines( lt_ordered ).
      rs_result-status = 'RECORDED_ALL'.
      RETURN.
    ENDIF.
    rs_result-position = lv_completed + 1.
    rs_result-step = lt_ordered[ rs_result-position ].
    CASE rs_result-step-status.
      WHEN 'PREVIEW'.
        rs_result-status = 'CHECK_ACTION'.
      WHEN 'MANUAL_GATE'.
        rs_result-status = 'CHECK_MANUAL'.
      WHEN 'REVIEW'.
        rs_result-status = 'CHECK_REVIEW'.
      WHEN OTHERS.
        CLEAR rs_result.
        rs_result-status = 'INVALID'.
    ENDCASE.
  ENDMETHOD.
ENDCLASS.
