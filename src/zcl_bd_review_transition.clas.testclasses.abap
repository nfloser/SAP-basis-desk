CLASS ltc_gateway DEFINITION FINAL.
  PUBLIC SECTION.
    INTERFACES zif_bd_review_gateway.
    DATA view TYPE zif_bd_review_gateway=>ty_view.
    DATA persisted TYPE zif_bd_review_gateway=>ty_record.
    DATA event TYPE zif_bd_review_gateway=>ty_event.
    DATA read_count TYPE i.
    DATA write_count TYPE i.
    DATA write_status TYPE zif_bd_review_gateway=>ty_status VALUE 'COMMITTED'.
    DATA race TYPE abap_bool.
    DATA lookup_count TYPE i.
    DATA lost_reply TYPE abap_bool.
    DATA lookup_denied TYPE abap_bool.
ENDCLASS.
CLASS ltc_gateway IMPLEMENTATION.
  METHOD zif_bd_review_gateway~read_for_review.
    read_count = read_count + 1.
    rs_view = view.
  ENDMETHOD.
  METHOD zif_bd_review_gateway~commit_decision.
    write_count = write_count + 1.
    IF race = abap_true.
      view-record-version = view-record-version + 1.
    ENDIF.
    IF is_expected <> view.
      rv_status = 'CONFLICT'.
      RETURN.
    ENDIF.
    rv_status = write_status.
    IF rv_status = 'COMMITTED'.
      persisted = is_next.
      event = is_event.
      view-record = is_next.
      IF lost_reply = abap_true.
        rv_status = 'UNKNOWN'.
      ENDIF.
    ENDIF.
  ENDMETHOD.
  METHOD zif_bd_review_gateway~lookup_decision.
    lookup_count = lookup_count + 1.
    IF lookup_denied = abap_true.
      rs_receipt-status = 'DENIED'.
    ELSEIF event-revision_id = iv_revision AND event-command_id = iv_command.
      rs_receipt = VALUE #( status = 'COMMITTED' actor = view-actor event = event ).
    ELSE.
      rs_receipt-status = 'NOT_RECORDED'.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

CLASS ltc_review_transition DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA mo_gateway TYPE REF TO ltc_gateway.
    DATA ms_command TYPE zcl_bd_review_transition=>ty_command.
    METHODS setup.
    METHODS decide RETURNING VALUE(rv_status) TYPE zif_bd_review_gateway=>ty_status.
    METHODS approved FOR TESTING.
    METHODS rejected FOR TESTING.
    METHODS self_review FOR TESTING.
    METHODS denied_access FOR TESTING.
    METHODS stale_plan FOR TESTING.
    METHODS stale_items FOR TESTING.
    METHODS wrong_version FOR TESTING.
    METHODS race_conflict FOR TESTING.
    METHODS retry_conflict FOR TESTING.
    METHODS terminal FOR TESTING.
    METHODS malformed_snapshot FOR TESTING.
    METHODS mismatched_identity FOR TESTING.
    METHODS missing_actor FOR TESTING.
    METHODS invalid_command FOR TESTING.
    METHODS unavailable FOR TESTING.
    METHODS missing_gateway FOR TESTING.
    METHODS rollback_result FOR TESTING.
    METHODS uncertain_result FOR TESTING.
    METHODS unknown_result FOR TESTING.
    METHODS revoked_at_commit FOR TESTING.
    METHODS lost_reply_reconciled FOR TESTING.
    METHODS missing_receipt FOR TESTING.
    METHODS mismatched_receipt FOR TESTING.
    METHODS receipt_actor_mismatch FOR TESTING.
    METHODS receipt_denied FOR TESTING.
    METHODS invalid_reconcile FOR TESTING.
    METHODS reconcile RETURNING VALUE(rv_status) TYPE zif_bd_review_gateway=>ty_status.
ENDCLASS.
CLASS ltc_review_transition IMPLEMENTATION.
  METHOD setup.
    mo_gateway = NEW ltc_gateway( ).
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lo_basket) = NEW zcl_bd_change_basket( ).
    lo_basket->stage( VALUE #( system_id = 'DEV' client_id = '100'
      old_role = 'DEMO_READER' new_role = 'DEMO_NEW' key_date = '20260101' ) ).
    mo_gateway->view = VALUE #( status = 'OK' actor = 'DEMO_REVIEW'
      record = VALUE #( revision_id = 'DEMO-REV-1' version = 1 author = 'DEMO_AUTHOR' state = 'OPEN'
        items = lo_basket->entries( )
        preview = lo_basket->preview( it_roles = lo_demo->zif_bd_inventory~list_roles( )
          it_links = lo_demo->zif_bd_inventory~list_memberships( )
          it_assignments = lo_demo->zif_bd_inventory~list_assignments( ) ) ) ).
    mo_gateway->view-current_items = mo_gateway->view-record-items.
    mo_gateway->view-current_preview = mo_gateway->view-record-preview.
    ms_command = VALUE #( revision_id = 'DEMO-REV-1' command_id = 'DEMO-CMD-1'
      expected_version = 1 decision = 'A' reason = 'Fictional review' ).
  ENDMETHOD.
  METHOD decide.
    rv_status = zcl_bd_review_transition=>decide( io_gateway = mo_gateway is_command = ms_command ).
  ENDMETHOD.
  METHOD approved.
    DATA(ls_original) = mo_gateway->view-record.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'COMMITTED' ).
    cl_abap_unit_assert=>assert_equals( act = mo_gateway->persisted-state exp = 'APPROVED' ).
    cl_abap_unit_assert=>assert_equals( act = mo_gateway->persisted-version exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = mo_gateway->persisted-preview exp = ls_original-preview ).
    cl_abap_unit_assert=>assert_equals( act = mo_gateway->persisted-items exp = ls_original-items ).
    cl_abap_unit_assert=>assert_equals( act = mo_gateway->event-actor exp = 'DEMO_REVIEW' ).
    cl_abap_unit_assert=>assert_equals( act = mo_gateway->event-command_id exp = 'DEMO-CMD-1' ).
    cl_abap_unit_assert=>assert_equals( act = mo_gateway->event-previous_version exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = mo_gateway->event-new_version exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = mo_gateway->write_count exp = 1 ).
  ENDMETHOD.
  METHOD rejected.
    ms_command-decision = 'R'.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'COMMITTED' ).
    cl_abap_unit_assert=>assert_equals( act = mo_gateway->event-new_state exp = 'REJECTED' ).
  ENDMETHOD.
  METHOD self_review.
    mo_gateway->view-actor = mo_gateway->view-record-author.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'DENIED' ).
    cl_abap_unit_assert=>assert_initial( mo_gateway->write_count ).
  ENDMETHOD.
  METHOD denied_access.
    mo_gateway->view-status = 'DENIED'.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'DENIED' ).
    cl_abap_unit_assert=>assert_initial( mo_gateway->write_count ).
  ENDMETHOD.
  METHOD stale_plan.
    mo_gateway->view-current_preview[ 1 ]-note = 'Changed'.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'STALE' ).
    cl_abap_unit_assert=>assert_initial( mo_gateway->write_count ).
  ENDMETHOD.
  METHOD stale_items.
    CLEAR mo_gateway->view-current_items.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'STALE' ).
    cl_abap_unit_assert=>assert_initial( mo_gateway->write_count ).
  ENDMETHOD.
  METHOD wrong_version.
    ms_command-expected_version = 2.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'CONFLICT' ).
    cl_abap_unit_assert=>assert_initial( mo_gateway->write_count ).
  ENDMETHOD.
  METHOD race_conflict.
    mo_gateway->race = abap_true.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'CONFLICT' ).
    cl_abap_unit_assert=>assert_initial( mo_gateway->persisted ).
    cl_abap_unit_assert=>assert_initial( mo_gateway->event ).
  ENDMETHOD.
  METHOD retry_conflict.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'COMMITTED' ).
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'CONFLICT' ).
    cl_abap_unit_assert=>assert_equals( act = mo_gateway->write_count exp = 1 ).
  ENDMETHOD.
  METHOD terminal.
    mo_gateway->view-record-state = 'REJECTED'.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'TERMINAL' ).
    cl_abap_unit_assert=>assert_initial( mo_gateway->write_count ).
  ENDMETHOD.
  METHOD malformed_snapshot.
    mo_gateway->view-record-preview[ 1 ]-action = 'UNKNOWN'.
    mo_gateway->view-current_preview = mo_gateway->view-record-preview.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( mo_gateway->write_count ).
  ENDMETHOD.
  METHOD mismatched_identity.
    mo_gateway->view-record-revision_id = 'OTHER'.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( mo_gateway->write_count ).
  ENDMETHOD.
  METHOD missing_actor.
    CLEAR mo_gateway->view-actor.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( mo_gateway->write_count ).
  ENDMETHOD.
  METHOD invalid_command.
    CLEAR ms_command-reason.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'INVALID' ).
    cl_abap_unit_assert=>assert_initial( mo_gateway->read_count ).
  ENDMETHOD.
  METHOD unavailable.
    mo_gateway->view-status = 'UNAVAILABLE'.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'UNAVAILABLE' ).
    cl_abap_unit_assert=>assert_initial( mo_gateway->write_count ).
  ENDMETHOD.
  METHOD missing_gateway.
    CLEAR mo_gateway.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'ERROR' ).
  ENDMETHOD.
  METHOD rollback_result.
    mo_gateway->write_status = 'ERROR'.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( mo_gateway->event ).
  ENDMETHOD.
  METHOD uncertain_result.
    mo_gateway->write_status = 'UNKNOWN'.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'UNKNOWN' ).
    cl_abap_unit_assert=>assert_equals( act = mo_gateway->write_count exp = 1 ).
  ENDMETHOD.
  METHOD unknown_result.
    mo_gateway->write_status = 'OTHER'.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'UNKNOWN' ).
  ENDMETHOD.
  METHOD reconcile.
    rv_status = zcl_bd_review_transition=>reconcile( io_gateway = mo_gateway is_command = ms_command ).
  ENDMETHOD.
  METHOD lost_reply_reconciled.
    mo_gateway->lost_reply = abap_true.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'UNKNOWN' ).
    cl_abap_unit_assert=>assert_equals( act = reconcile( ) exp = 'COMMITTED' ).
    cl_abap_unit_assert=>assert_equals( act = mo_gateway->write_count exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = mo_gateway->lookup_count exp = 1 ).
  ENDMETHOD.
  METHOD missing_receipt.
    cl_abap_unit_assert=>assert_equals( act = reconcile( ) exp = 'NOT_RECORDED' ).
    cl_abap_unit_assert=>assert_initial( mo_gateway->write_count ).
  ENDMETHOD.
  METHOD mismatched_receipt.
    decide( ).
    ms_command-reason = 'Different reason'.
    cl_abap_unit_assert=>assert_equals( act = reconcile( ) exp = 'UNKNOWN' ).
    cl_abap_unit_assert=>assert_equals( act = mo_gateway->write_count exp = 1 ).
  ENDMETHOD.
  METHOD receipt_actor_mismatch.
    decide( ).
    mo_gateway->view-actor = 'DEMO_OTHER'.
    cl_abap_unit_assert=>assert_equals( act = reconcile( ) exp = 'UNKNOWN' ).
  ENDMETHOD.
  METHOD receipt_denied.
    decide( ).
    mo_gateway->lookup_denied = abap_true.
    cl_abap_unit_assert=>assert_equals( act = reconcile( ) exp = 'DENIED' ).
  ENDMETHOD.
  METHOD invalid_reconcile.
    CLEAR ms_command-command_id.
    cl_abap_unit_assert=>assert_equals( act = reconcile( ) exp = 'INVALID' ).
    cl_abap_unit_assert=>assert_initial( mo_gateway->lookup_count ).
  ENDMETHOD.
  METHOD revoked_at_commit.
    mo_gateway->write_status = 'DENIED'.
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = 'DENIED' ).
    cl_abap_unit_assert=>assert_initial( mo_gateway->event ).
  ENDMETHOD.
ENDCLASS.
