CLASS ltc_basket_review DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA mo_review TYPE REF TO zcl_bd_basket_review.
    DATA mt_items TYPE zcl_bd_change_basket=>ty_items.
    DATA mt_rows TYPE zcl_bd_change_basket=>ty_rows.
    METHODS setup.
    METHODS approval FOR TESTING.
    METHODS rejection FOR TESTING.
    METHODS self_review FOR TESTING.
    METHODS blocked_snapshot FOR TESTING.
    METHODS stale_snapshot FOR TESTING.
    METHODS stale_after_approval FOR TESTING.
    METHODS duplicate_decision FOR TESTING.
    METHODS resubmit_new_revision FOR TESTING.
    METHODS missing_item FOR TESTING.
    METHODS scope_mismatch FOR TESTING.
    METHODS duplicate_submit FOR TESTING.
    METHODS empty_submit FOR TESTING.
    METHODS decision_before_submit FOR TESTING.
    METHODS missing_gate FOR TESTING.
    METHODS wrong_gate_status FOR TESTING.
    METHODS unknown_action FOR TESTING.
    METHODS resubmit_after_revert FOR TESTING.
    METHODS archives_exact_plan FOR TESTING.
    METHODS archive_export_identity FOR TESTING.
    METHODS archive_defensive_copy FOR TESTING.
    METHODS blocked_and_empty_archived FOR TESTING.
    METHODS duplicate_not_archived FOR TESTING.
    METHODS missing_revision FOR TESTING.
    METHODS capacity_refuses FOR TESTING.
    METHODS oversized_refused FOR TESTING.
    METHODS decide IMPORTING iv_actor TYPE zcl_bd_demo_audit=>ty_actor DEFAULT 'DEMO_REVIEW'
                             iv_decision TYPE c DEFAULT 'A'
                   RETURNING VALUE(rv_ok) TYPE abap_bool.
ENDCLASS.
CLASS ltc_basket_review IMPLEMENTATION.
  METHOD setup.
    mo_review = NEW zcl_bd_basket_review( ).
    DATA(lo_basket) = NEW zcl_bd_change_basket( ).
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    lo_basket->stage( VALUE #( system_id = 'DEV' client_id = '100' old_role = 'DEMO_READER'
      new_role = 'DEMO_NEW' key_date = '20260101' ) ).
    lo_basket->stage( VALUE #( system_id = 'DEV' client_id = '200' old_role = 'DEMO_READER'
      new_role = 'DEMO_NEW' key_date = '20260101' ) ).
    mt_items = lo_basket->entries( ).
    mt_rows = lo_basket->preview( it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_links = lo_demo->zif_bd_inventory~list_memberships( )
      it_assignments = lo_demo->zif_bd_inventory~list_assignments( ) ).
  ENDMETHOD.
  METHOD decide.
    rv_ok = mo_review->decide( it_items = mt_items it_preview = mt_rows
      iv_actor = iv_actor iv_decision = iv_decision iv_reason = 'Synthetic review' ).
  ENDMETHOD.
  METHOD approval.
    cl_abap_unit_assert=>assert_equals( act = mo_review->submit( it_items = mt_items it_preview = mt_rows ) exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = decide( ) exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->state( ) exp = 'DEMO_APPROVED' ).
    DATA(lt_history) = mo_review->history( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_history ) exp = 4 ).
    cl_abap_unit_assert=>assert_equals( act = lt_history[ 3 ]-actor exp = 'DEMO_REVIEW' ).
    cl_abap_unit_assert=>assert_equals( act = lt_history[ 4 ]-client_id exp = '200' ).
    cl_abap_unit_assert=>assert_equals( act = lt_history[ 3 ]-event_seq exp = lt_history[ 4 ]-event_seq ).
  ENDMETHOD.
  METHOD rejection.
    mo_review->submit( it_items = mt_items it_preview = mt_rows ).
    cl_abap_unit_assert=>assert_equals( act = decide( iv_decision = 'R' ) exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->state( ) exp = 'DEMO_REJECTED' ).
  ENDMETHOD.
  METHOD self_review.
    mo_review->submit( it_items = mt_items it_preview = mt_rows ).
    cl_abap_unit_assert=>assert_initial( decide( iv_actor = 'DEMO_AUTHOR' ) ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->state( ) exp = 'OPEN' ).
  ENDMETHOD.
  METHOD blocked_snapshot.
    mt_rows[ 1 ]-status = 'BLOCKED'.
    cl_abap_unit_assert=>assert_initial( mo_review->submit( it_items = mt_items it_preview = mt_rows ) ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->state( ) exp = 'BLOCKED' ).
    cl_abap_unit_assert=>assert_initial( decide( ) ).
  ENDMETHOD.
  METHOD stale_snapshot.
    mo_review->submit( it_items = mt_items it_preview = mt_rows ).
    mt_rows[ 1 ]-note = 'Modified'.
    cl_abap_unit_assert=>assert_initial( decide( ) ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->state( ) exp = 'STALE' ).
  ENDMETHOD.
  METHOD stale_after_approval.
    mo_review->submit( it_items = mt_items it_preview = mt_rows ).
    decide( ).
    DELETE mt_items INDEX 2.
    mo_review->sync( it_items = mt_items it_preview = mt_rows ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->state( ) exp = 'STALE' ).
  ENDMETHOD.
  METHOD duplicate_decision.
    mo_review->submit( it_items = mt_items it_preview = mt_rows ).
    decide( ).
    cl_abap_unit_assert=>assert_initial( decide( iv_decision = 'R' ) ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->state( ) exp = 'DEMO_APPROVED' ).
  ENDMETHOD.
  METHOD resubmit_new_revision.
    mo_review->submit( it_items = mt_items it_preview = mt_rows ).
    mt_rows[ 1 ]-note = 'New preview'.
    cl_abap_unit_assert=>assert_equals( act = mo_review->submit( it_items = mt_items it_preview = mt_rows ) exp = abap_true ).
    DATA(lt_history) = mo_review->history( ).
    cl_abap_unit_assert=>assert_equals( act = lt_history[ 5 ]-revision exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->state( ) exp = 'OPEN' ).
  ENDMETHOD.
  METHOD missing_item.
    DELETE mt_rows WHERE item_id = 2.
    cl_abap_unit_assert=>assert_initial( mo_review->submit( it_items = mt_items it_preview = mt_rows ) ).
  ENDMETHOD.
  METHOD scope_mismatch.
    mt_rows[ 1 ]-client_id = '999'.
    cl_abap_unit_assert=>assert_initial( mo_review->submit( it_items = mt_items it_preview = mt_rows ) ).
  ENDMETHOD.
  METHOD duplicate_submit.
    mo_review->submit( it_items = mt_items it_preview = mt_rows ).
    cl_abap_unit_assert=>assert_initial( mo_review->submit( it_items = mt_items it_preview = mt_rows ) ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->state( ) exp = 'OPEN' ).
  ENDMETHOD.
  METHOD empty_submit.
    cl_abap_unit_assert=>assert_initial( mo_review->submit( it_items = VALUE #( ) it_preview = VALUE #( ) ) ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->state( ) exp = 'BLOCKED' ).
  ENDMETHOD.
  METHOD missing_gate.
    DELETE mt_rows WHERE item_id = 1 AND action = 'CTS_DELETE_VERIFY'.
    cl_abap_unit_assert=>assert_initial( mo_review->submit( it_items = mt_items it_preview = mt_rows ) ).
  ENDMETHOD.
  METHOD wrong_gate_status.
    mt_rows[ item_id = 1 action = 'CTS_DELETE_PREPARE' ]-status = 'PREVIEW'.
    cl_abap_unit_assert=>assert_initial( mo_review->submit( it_items = mt_items it_preview = mt_rows ) ).
  ENDMETHOD.
  METHOD unknown_action.
    mt_rows[ item_id = 1 action = 'ADD_MEMBERSHIP' ]-action = 'UNKNOWN'.
    cl_abap_unit_assert=>assert_initial( mo_review->submit( it_items = mt_items it_preview = mt_rows ) ).
  ENDMETHOD.
  METHOD resubmit_after_revert.
    mo_review->submit( it_items = mt_items it_preview = mt_rows ).
    DATA(lt_changed) = mt_rows.
    lt_changed[ 1 ]-note = 'Modified'.
    mo_review->sync( it_items = mt_items it_preview = lt_changed ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->state( ) exp = 'STALE' ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->submit( it_items = mt_items it_preview = mt_rows ) exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->state( ) exp = 'OPEN' ).
  ENDMETHOD.
  METHOD archives_exact_plan.
    DATA(lt_original) = mt_rows.
    DATA(lt_items) = mt_items.
    mo_review->submit( it_items = mt_items it_preview = mt_rows ).
    decide( ).
    mt_rows[ 1 ]-note = 'New preview'.
    mo_review->submit( it_items = mt_items it_preview = mt_rows ).
    DATA(ls_first) = mo_review->revision( 1 ).
    DATA(ls_second) = mo_review->revision( 2 ).
    cl_abap_unit_assert=>assert_equals( act = ls_first-preview exp = lt_original ).
    cl_abap_unit_assert=>assert_equals( act = ls_first-items exp = lt_items ).
    cl_abap_unit_assert=>assert_equals( act = ls_first-submission_state exp = 'OPEN' ).
    cl_abap_unit_assert=>assert_not_initial( ls_first-submitted_at ).
    cl_abap_unit_assert=>assert_equals( act = ls_second-preview exp = mt_rows ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->revision_count( ) exp = 2 ).
  ENDMETHOD.
  METHOD archive_export_identity.
    mo_review->submit( it_items = mt_items it_preview = mt_rows ).
    DATA(ls_revision) = mo_review->revision( 1 ).
    DATA(lt_export) = mo_review->archive_rows( 1 ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_export ) exp = lines( mt_rows ) ).
    LOOP AT lt_export INTO DATA(ls_export).
      DATA(lv_index) = sy-tabix.
      DATA(ls_original) = CORRESPONDING zcl_bd_change_basket=>ty_row( ls_export ).
      cl_abap_unit_assert=>assert_equals( act = ls_original exp = mt_rows[ lv_index ] ).
      cl_abap_unit_assert=>assert_equals( act = ls_export-revision exp = 1 ).
      cl_abap_unit_assert=>assert_equals( act = ls_export-submitted_at exp = ls_revision-submitted_at ).
      cl_abap_unit_assert=>assert_equals( act = ls_export-submission_state exp = 'OPEN' ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_initial( mo_review->archive_rows( 999 ) ).
  ENDMETHOD.
  METHOD archive_defensive_copy.
    mo_review->submit( it_items = mt_items it_preview = mt_rows ).
    DATA(ls_copy) = mo_review->revision( 1 ).
    CLEAR: ls_copy-items, ls_copy-preview.
    DATA(ls_again) = mo_review->revision( 1 ).
    cl_abap_unit_assert=>assert_equals( act = ls_again-items exp = mt_items ).
    cl_abap_unit_assert=>assert_equals( act = ls_again-preview exp = mt_rows ).
  ENDMETHOD.
  METHOD blocked_and_empty_archived.
    mt_rows[ 1 ]-status = 'BLOCKED'.
    mo_review->submit( it_items = mt_items it_preview = mt_rows ).
    DATA(ls_blocked) = mo_review->revision( 1 ).
    cl_abap_unit_assert=>assert_equals( act = ls_blocked-submission_state exp = 'BLOCKED' ).
    cl_abap_unit_assert=>assert_equals( act = ls_blocked-preview exp = mt_rows ).
    mo_review->submit( it_items = VALUE #( ) it_preview = VALUE #( ) ).
    DATA(ls_empty) = mo_review->revision( 2 ).
    cl_abap_unit_assert=>assert_equals( act = ls_empty-revision exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = ls_empty-submission_state exp = 'BLOCKED' ).
    cl_abap_unit_assert=>assert_initial( ls_empty-preview ).
  ENDMETHOD.
  METHOD duplicate_not_archived.
    mo_review->submit( it_items = mt_items it_preview = mt_rows ).
    mo_review->submit( it_items = mt_items it_preview = mt_rows ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->revision_count( ) exp = 1 ).
  ENDMETHOD.
  METHOD missing_revision.
    cl_abap_unit_assert=>assert_initial( mo_review->revision( 0 ) ).
    cl_abap_unit_assert=>assert_initial( mo_review->revision( 1 ) ).
  ENDMETHOD.
  METHOD capacity_refuses.
    DO zcl_bd_basket_review=>c_revision_limit TIMES.
      mt_rows[ 1 ]-note = |Revision { sy-index }|.
      cl_abap_unit_assert=>assert_equals( act = mo_review->submit( it_items = mt_items it_preview = mt_rows ) exp = abap_true ).
    ENDDO.
    DATA(ls_last) = mo_review->revision( zcl_bd_basket_review=>c_revision_limit ).
    mt_rows[ 1 ]-note = 'Over limit'.
    cl_abap_unit_assert=>assert_initial( mo_review->submit( it_items = mt_items it_preview = mt_rows ) ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->state( ) exp = 'STALE' ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->revision_count( ) exp = zcl_bd_basket_review=>c_revision_limit ).
    cl_abap_unit_assert=>assert_equals( act = mo_review->revision( zcl_bd_basket_review=>c_revision_limit ) exp = ls_last ).
    cl_abap_unit_assert=>assert_initial( decide( ) ).
  ENDMETHOD.
  METHOD oversized_refused.
    DATA(ls_row) = mt_rows[ 1 ].
    DATA lt_large TYPE zcl_bd_change_basket=>ty_rows.
    DO 10001 TIMES.
      APPEND ls_row TO lt_large.
    ENDDO.
    cl_abap_unit_assert=>assert_initial( mo_review->submit( it_items = mt_items it_preview = lt_large ) ).
    cl_abap_unit_assert=>assert_initial( mo_review->revision_count( ) ).
    cl_abap_unit_assert=>assert_initial( mo_review->revision( 1 ) ).
  ENDMETHOD.
  METHOD decision_before_submit.
    cl_abap_unit_assert=>assert_initial( decide( ) ).
    cl_abap_unit_assert=>assert_initial( mo_review->state( ) ).
  ENDMETHOD.
ENDCLASS.
