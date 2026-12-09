CLASS ltc_demo_audit DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA mt_plan TYPE zcl_bd_migration=>ty_steps.
    METHODS setup.
    METHODS approval FOR TESTING.
    METHODS rejection FOR TESTING.
    METHODS self_approval FOR TESTING.
    METHODS blocked_plan FOR TESTING.
    METHODS stale_plan FOR TESTING.
    METHODS repeat_decision FOR TESTING.
    METHODS missing_reason FOR TESTING.
    METHODS scope_mismatch FOR TESTING.
    METHODS immutable_snapshot FOR TESTING.
    METHODS unknown_actor FOR TESTING.
    METHODS unknown_status FOR TESTING.
    METHODS empty_preview FOR TESTING.
    METHODS invalid_decision FOR TESTING.
ENDCLASS.

CLASS ltc_demo_audit IMPLEMENTATION.
  METHOD setup.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    mt_plan = zcl_bd_migration=>preview(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_links = lo_demo->zif_bd_inventory~list_memberships( )
      it_assignments = lo_demo->zif_bd_inventory~list_assignments( )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
  ENDMETHOD.

  METHOD approval.
    DATA(lo_audit) = NEW zcl_bd_demo_audit( mt_plan ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'OPEN' ).
    DATA(lv_ok) = lo_audit->decide( it_current = mt_plan
      iv_actor = zcl_bd_demo_audit=>c_reviewer iv_decision = 'A' iv_reason = 'Demo review' ).
    cl_abap_unit_assert=>assert_equals( act = lv_ok exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'DEMO_APPROVED' ).
    DATA(lt_events) = lo_audit->history( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_events ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_events[ 1 ]-actor exp = zcl_bd_demo_audit=>c_author ).
    cl_abap_unit_assert=>assert_equals( act = lt_events[ 2 ]-seq_no exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_events[ 2 ]-reason exp = 'Demo review' ).
    cl_abap_unit_assert=>assert_equals( act = lt_events[ 2 ]-system_id exp = 'DEV' ).
    cl_abap_unit_assert=>assert_equals( act = lt_events[ 2 ]-client_id exp = '100' ).
    cl_abap_unit_assert=>assert_not_initial( lt_events[ 2 ]-event_time ).
  ENDMETHOD.

  METHOD rejection.
    DATA(lo_audit) = NEW zcl_bd_demo_audit( mt_plan ).
    DATA(lv_ok) = lo_audit->decide( it_current = mt_plan
      iv_actor = zcl_bd_demo_audit=>c_reviewer iv_decision = 'R' iv_reason = 'Demo rejection' ).
    cl_abap_unit_assert=>assert_equals( act = lv_ok exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'DEMO_REJECTED' ).
  ENDMETHOD.

  METHOD self_approval.
    DATA(lo_audit) = NEW zcl_bd_demo_audit( mt_plan ).
    DATA(lv_ok) = lo_audit->decide( it_current = mt_plan
      iv_actor = zcl_bd_demo_audit=>c_author iv_decision = 'A' iv_reason = 'Self review' ).
    cl_abap_unit_assert=>assert_initial( lv_ok ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'OPEN' ).
    DATA(lt_events) = lo_audit->history( ).
    cl_abap_unit_assert=>assert_equals( act = lt_events[ 2 ]-event_kind exp = 'REFUSED' ).
  ENDMETHOD.

  METHOD blocked_plan.
    mt_plan[ 1 ]-status = 'BLOCKED'.
    DATA(lo_audit) = NEW zcl_bd_demo_audit( mt_plan ).
    DATA(lv_ok) = lo_audit->decide( it_current = mt_plan
      iv_actor = zcl_bd_demo_audit=>c_reviewer iv_decision = 'A' iv_reason = 'Blocked demo' ).
    cl_abap_unit_assert=>assert_initial( lv_ok ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD stale_plan.
    DATA(lo_audit) = NEW zcl_bd_demo_audit( mt_plan ).
    DATA(lt_changed) = mt_plan.
    lt_changed[ 1 ]-note = 'Changed preview'.
    DATA(lv_ok) = lo_audit->decide( it_current = lt_changed
      iv_actor = zcl_bd_demo_audit=>c_reviewer iv_decision = 'A' iv_reason = 'Changed data' ).
    cl_abap_unit_assert=>assert_initial( lv_ok ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'STALE' ).
  ENDMETHOD.

  METHOD repeat_decision.
    DATA(lo_audit) = NEW zcl_bd_demo_audit( mt_plan ).
    DATA(lv_ok) = lo_audit->decide( it_current = mt_plan
      iv_actor = zcl_bd_demo_audit=>c_reviewer iv_decision = 'A' iv_reason = 'First decision' ).
    cl_abap_unit_assert=>assert_equals( act = lv_ok exp = abap_true ).
    lv_ok = lo_audit->decide( it_current = mt_plan
      iv_actor = zcl_bd_demo_audit=>c_reviewer iv_decision = 'R' iv_reason = 'Second decision' ).
    cl_abap_unit_assert=>assert_initial( lv_ok ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'DEMO_APPROVED' ).
    DATA(lt_events) = lo_audit->history( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_events ) exp = 3 ).
  ENDMETHOD.

  METHOD missing_reason.
    DATA(lo_audit) = NEW zcl_bd_demo_audit( mt_plan ).
    DATA(lv_ok) = lo_audit->decide( it_current = mt_plan
      iv_actor = zcl_bd_demo_audit=>c_reviewer iv_decision = 'A' iv_reason = space ).
    cl_abap_unit_assert=>assert_initial( lv_ok ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'OPEN' ).
  ENDMETHOD.

  METHOD scope_mismatch.
    mt_plan[ 2 ]-client_id = '200'.
    DATA(lo_audit) = NEW zcl_bd_demo_audit( mt_plan ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD unknown_actor.
    DATA(lo_audit) = NEW zcl_bd_demo_audit( mt_plan ).
    DATA(lv_ok) = lo_audit->decide( it_current = mt_plan
      iv_actor = 'OTHER' iv_decision = 'A' iv_reason = 'Unknown actor' ).
    cl_abap_unit_assert=>assert_initial( lv_ok ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'OPEN' ).
  ENDMETHOD.

  METHOD unknown_status.
    mt_plan[ 1 ]-status = 'UNEXPECTED'.
    DATA(lo_audit) = NEW zcl_bd_demo_audit( mt_plan ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD empty_preview.
    DATA(lo_audit) = NEW zcl_bd_demo_audit( VALUE #( ) ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'BLOCKED' ).
    DATA(lt_events) = lo_audit->history( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_events ) exp = 1 ).
  ENDMETHOD.

  METHOD invalid_decision.
    DATA(lo_audit) = NEW zcl_bd_demo_audit( mt_plan ).
    DATA(lv_ok) = lo_audit->decide( it_current = mt_plan
      iv_actor = zcl_bd_demo_audit=>c_reviewer iv_decision = 'X' iv_reason = 'Invalid choice' ).
    cl_abap_unit_assert=>assert_initial( lv_ok ).
    cl_abap_unit_assert=>assert_equals( act = lo_audit->state( ) exp = 'OPEN' ).
  ENDMETHOD.

  METHOD immutable_snapshot.
    DATA(lo_audit) = NEW zcl_bd_demo_audit( mt_plan ).
    DATA(lt_original) = mt_plan.
    mt_plan[ 1 ]-note = 'Caller changed data'.
    DATA(lt_events) = lo_audit->history( ).
    CLEAR lt_events.
    DATA(lv_ok) = lo_audit->decide( it_current = lt_original
      iv_actor = zcl_bd_demo_audit=>c_reviewer iv_decision = 'A' iv_reason = 'Original snapshot' ).
    cl_abap_unit_assert=>assert_equals( act = lv_ok exp = abap_true ).
    lt_events = lo_audit->history( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_events ) exp = 2 ).
  ENDMETHOD.
ENDCLASS.
