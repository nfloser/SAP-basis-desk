CLASS ltc_execution_cursor DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA ms_record TYPE zif_bd_review_gateway=>ty_record.
    DATA ms_approval TYPE zif_bd_review_gateway=>ty_event.
    DATA mt_receipts TYPE zcl_bd_execution_cursor=>ty_receipts.
    METHODS setup.
    METHODS inspect RETURNING VALUE(rs_result) TYPE zcl_bd_execution_cursor=>ty_result.
    METHODS append_receipt IMPORTING iv_outcome TYPE zif_bd_review_gateway=>ty_status OPTIONAL.
    METHODS first_candidate FOR TESTING.
    METHODS manual_gate FOR TESTING.
    METHODS review_gate FOR TESTING.
    METHODS complete_recorded FOR TESTING.
    METHODS demo_approval_refused FOR TESTING.
    METHODS wrong_approval_version FOR TESTING.
    METHODS self_approval_refused FOR TESTING.
    METHODS bad_snapshot FOR TESTING.
    METHODS wrong_receipt_revision FOR TESTING.
    METHODS wrong_receipt_version FOR TESTING.
    METHODS skipped_step FOR TESTING.
    METHODS altered_step FOR TESTING.
    METHODS manual_not_action FOR TESTING.
    METHODS failed_stops FOR TESTING.
    METHODS uncertain_stops FOR TESTING.
    METHODS no_step_after_failure FOR TESTING.
    METHODS duplicate_evidence FOR TESTING.
    METHODS unknown_outcome FOR TESTING.
    METHODS interleaved_plan FOR TESTING.
    METHODS next_item_identity FOR TESTING.
    METHODS missing_evidence FOR TESTING.
    METHODS malformed_scope FOR TESTING.
    METHODS invalid_assignment_date FOR TESTING.
    METHODS duplicate_action FOR TESTING.
    METHODS malformed_gate FOR TESTING.
ENDCLASS.

CLASS ltc_execution_cursor IMPLEMENTATION.
  METHOD setup.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lo_basket) = NEW zcl_bd_change_basket( ).
    lo_basket->stage( VALUE #( system_id = 'DEV' client_id = '100'
      old_role = 'DEMO_READER' new_role = 'DEMO_NEW' key_date = '20260101' ) ).
    lo_basket->stage( VALUE #( system_id = 'DEV' client_id = '200'
      old_role = 'DEMO_READER' new_role = 'DEMO_NEW' key_date = '20260101' ) ).
    ms_record = VALUE #( revision_id = 'DEMO-REV-1' version = 2 author = 'DEMO_AUTHOR'
      state = 'APPROVED' items = lo_basket->entries( )
      preview = lo_basket->preview( it_roles = lo_demo->zif_bd_inventory~list_roles( )
        it_links = lo_demo->zif_bd_inventory~list_memberships( )
        it_assignments = lo_demo->zif_bd_inventory~list_assignments( ) ) ).
    ms_approval = VALUE #( revision_id = ms_record-revision_id command_id = 'DEMO-CMD-1'
      previous_version = 1 new_version = 2 actor = 'DEMO_REVIEW'
      new_state = 'APPROVED' reason = 'Fictional test evidence' ).
  ENDMETHOD.
  METHOD inspect.
    rs_result = zcl_bd_execution_cursor=>inspect( is_record = ms_record
      is_approval = ms_approval it_receipts = mt_receipts ).
  ENDMETHOD.
  METHOD append_receipt.
    DATA(lv_pos) = lines( mt_receipts ) + 1.
    DATA(ls_row) = ms_record-preview[ lv_pos ].
    DATA lv_outcome TYPE zif_bd_review_gateway=>ty_status.
    lv_outcome = iv_outcome.
    IF lv_outcome IS INITIAL.
      CASE ls_row-status.
        WHEN 'PREVIEW'.
          lv_outcome = 'ACTION_DONE'.
        WHEN 'MANUAL_GATE'.
          lv_outcome = 'MANUAL_DONE'.
        WHEN 'REVIEW'.
          lv_outcome = 'REVIEW_DONE'.
      ENDCASE.
    ENDIF.
    APPEND VALUE #( revision_id = ms_record-revision_id version = ms_record-version
      position = lv_pos evidence_id = |DEMO-{ lv_pos }| step = ls_row outcome = lv_outcome )
      TO mt_receipts.
  ENDMETHOD.
  METHOD first_candidate.
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'CHECK_ACTION' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-position exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-step exp = ms_record-preview[ 1 ] ).
  ENDMETHOD.
  METHOD manual_gate.
    append_receipt( ).
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'CHECK_MANUAL' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-step-action exp = 'GENERATE_PROFILE' ).
  ENDMETHOD.
  METHOD review_gate.
    LOOP AT ms_record-preview INTO DATA(ls_row).
      IF ls_row-status = 'REVIEW'.
        EXIT.
      ENDIF.
      append_receipt( ).
    ENDLOOP.
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'CHECK_REVIEW' ).
  ENDMETHOD.
  METHOD complete_recorded.
    DO lines( ms_record-preview ) TIMES.
      append_receipt( ).
    ENDDO.
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'RECORDED_ALL' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-completed exp = lines( ms_record-preview ) ).
    cl_abap_unit_assert=>assert_initial( ls_result-step ).
  ENDMETHOD.
  METHOD demo_approval_refused.
    ms_record-state = 'DEMO_APPROVED'.
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
    cl_abap_unit_assert=>assert_initial( ls_result-step ).
  ENDMETHOD.
  METHOD wrong_approval_version.
    ms_approval-new_version = 3.
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
  METHOD self_approval_refused.
    ms_approval-actor = ms_record-author.
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
  METHOD bad_snapshot.
    ms_record-preview[ 1 ]-action = 'UNKNOWN'.
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
  METHOD wrong_receipt_revision.
    append_receipt( ).
    mt_receipts[ 1 ]-revision_id = 'OTHER'.
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
  METHOD wrong_receipt_version.
    append_receipt( ).
    mt_receipts[ 1 ]-version = 1.
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
  METHOD skipped_step.
    append_receipt( ).
    mt_receipts[ 1 ]-position = 2.
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
  METHOD altered_step.
    append_receipt( ).
    mt_receipts[ 1 ]-step-client_id = '200'.
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
  METHOD manual_not_action.
    append_receipt( ).
    append_receipt( 'ACTION_DONE' ).
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
  METHOD failed_stops.
    append_receipt( ).
    append_receipt( 'FAILED' ).
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'FAILED' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-completed exp = 1 ).
    cl_abap_unit_assert=>assert_initial( ls_result-step ).
  ENDMETHOD.
  METHOD uncertain_stops.
    append_receipt( 'UNKNOWN' ).
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'UNCERTAIN' ).
    cl_abap_unit_assert=>assert_initial( ls_result-step ).
  ENDMETHOD.
  METHOD no_step_after_failure.
    append_receipt( 'FAILED' ).
    append_receipt( ).
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
  METHOD duplicate_evidence.
    append_receipt( ).
    append_receipt( ).
    mt_receipts[ 2 ]-evidence_id = mt_receipts[ 1 ]-evidence_id.
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
  METHOD unknown_outcome.
    append_receipt( 'OTHER' ).
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
  METHOD interleaved_plan.
    READ TABLE ms_record-preview INTO DATA(ls_second) WITH KEY item_id = 2.
    DATA(lv_index) = sy-tabix.
    DELETE ms_record-preview INDEX lv_index.
    INSERT ls_second INTO ms_record-preview INDEX 2.
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
  METHOD next_item_identity.
    LOOP AT ms_record-preview INTO DATA(ls_row) WHERE item_id = 1.
      append_receipt( ).
    ENDLOOP.
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'CHECK_ACTION' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-step-item_id exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-step-client_id exp = '200' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-step-step_no exp = 1 ).
  ENDMETHOD.
  METHOD malformed_scope.
    ms_record-items[ 1 ]-system_id = 'D/V'.
    LOOP AT ms_record-preview ASSIGNING FIELD-SYMBOL(<ls_row>) WHERE item_id = 1.
      <ls_row>-system_id = 'D/V'.
    ENDLOOP.
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
  METHOD invalid_assignment_date.
    ms_record-preview[ item_id = 1 action = 'ADD_DIRECT' ]-valid_to = '20241231'.
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
  METHOD duplicate_action.
    READ TABLE ms_record-preview INTO DATA(ls_row) WITH KEY item_id = 1 action = 'ADD_MEMBERSHIP'.
    DATA(lv_pos) = sy-tabix.
    INSERT ls_row INTO ms_record-preview INDEX lv_pos.
    DATA lv_seq TYPE i.
    LOOP AT ms_record-preview ASSIGNING FIELD-SYMBOL(<ls_row>) WHERE item_id = 1.
      lv_seq = lv_seq + 1.
      <ls_row>-step_no = lv_seq.
    ENDLOOP.
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
  METHOD malformed_gate.
    ms_record-preview[ item_id = 1 action = 'CTS_CREATE_VERIFY' ]-object_name = 'DEMO_UNEXPECTED'.
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
  METHOD missing_evidence.
    append_receipt( ).
    CLEAR mt_receipts[ 1 ]-evidence_id.
    DATA(ls_result) = inspect( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
ENDCLASS.
