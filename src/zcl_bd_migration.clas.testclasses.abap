CLASS ltc_migration DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS scoped_plan FOR TESTING.
    METHODS deterministic FOR TESTING.
    METHODS target_collision FOR TESTING.
    METHODS source_missing FOR TESTING.
    METHODS same_role FOR TESTING.
    METHODS expired_history FOR TESTING.
    METHODS invalid_reference FOR TESTING.
    METHODS dangling_target FOR TESTING.
    METHODS delete_gate_order FOR TESTING.
    METHODS future_assignment FOR TESTING.
    METHODS other_scope_target FOR TESTING.
    METHODS ambiguous_parent FOR TESTING.
ENDCLASS.

CLASS ltc_migration IMPLEMENTATION.
  METHOD scoped_plan.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_steps) = zcl_bd_migration=>preview(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_links = lo_demo->zif_bd_inventory~list_memberships( )
      it_assignments = lo_demo->zif_bd_inventory~list_assignments( )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_steps ) exp = 11 ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'ADD_MEMBERSHIP' ]-object_name exp = 'DEMO_TEAM' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'ADD_DIRECT' ]-object_name exp = 'DEMO_USER01' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'ADD_DIRECT' ]-valid_from exp = '20250101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'REVIEW_INHERITED' ]-object_name exp = 'DEMO_USER02' ).
    LOOP AT lt_steps INTO DATA(ls_step).
      cl_abap_unit_assert=>assert_equals( act = ls_step-system_id exp = 'DEV' ).
      cl_abap_unit_assert=>assert_equals( act = ls_step-client_id exp = '100' ).
    ENDLOOP.
  ENDMETHOD.

  METHOD deterministic.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_roles) = lo_demo->zif_bd_inventory~list_roles( ).
    DATA(lt_links) = lo_demo->zif_bd_inventory~list_memberships( ).
    DATA(lt_assign) = lo_demo->zif_bd_inventory~list_assignments( ).
    DATA(lt_first) = zcl_bd_migration=>preview(
      it_roles = lt_roles it_links = lt_links it_assignments = lt_assign
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    DATA(lt_second) = zcl_bd_migration=>preview(
      it_roles = lt_roles it_links = lt_links it_assignments = lt_assign
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_first exp = lt_second ).
    cl_abap_unit_assert=>assert_equals( act = lt_roles exp = lo_demo->zif_bd_inventory~list_roles( ) ).
    cl_abap_unit_assert=>assert_equals( act = lt_links exp = lo_demo->zif_bd_inventory~list_memberships( ) ).
    cl_abap_unit_assert=>assert_equals( act = lt_assign exp = lo_demo->zif_bd_inventory~list_assignments( ) ).
  ENDMETHOD.

  METHOD target_collision.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_steps) = zcl_bd_migration=>preview(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_links = lo_demo->zif_bd_inventory~list_memberships( )
      it_assignments = lo_demo->zif_bd_inventory~list_assignments( )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_TEAM' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'CHECK_TARGET' ]-status exp = 'BLOCKED' ).
    LOOP AT lt_steps INTO DATA(ls_step).
      cl_abap_unit_assert=>assert_equals( act = ls_step-status exp = 'BLOCKED' ).
    ENDLOOP.
  ENDMETHOD.

  METHOD source_missing.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_steps) = zcl_bd_migration=>preview(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_links = VALUE #( ) it_assignments = VALUE #( )
      iv_system = 'QAS' iv_client = '100' iv_old = 'DEMO_TEAM'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_steps ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-action exp = 'CHECK_SOURCE' ).
  ENDMETHOD.

  METHOD same_role.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_steps) = zcl_bd_migration=>preview(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_links = VALUE #( ) it_assignments = VALUE #( )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_READER' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'CHECK_INPUT' ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD expired_history.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_steps) = zcl_bd_migration=>preview(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_links = lo_demo->zif_bd_inventory~list_memberships( )
      it_assignments = lo_demo->zif_bd_inventory~list_assignments( )
      iv_system = 'DEV' iv_client = '200' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'REVIEW_HISTORY' ]-valid_to exp = '20241231' ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY action = 'ADD_DIRECT'.
    cl_abap_unit_assert=>assert_equals( act = sy-subrc exp = 4 ).
  ENDMETHOD.

  METHOD invalid_reference.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_steps) = zcl_bd_migration=>preview(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_links = VALUE #( ( system_id = 'DEV' client_id = '100'
                            composite_name = 'DEMO_REVIEW' member_name = 'DEMO_READER' ) )
      it_assignments = VALUE #( ( system_id = 'DEV' client_id = '100' user_name = 'DEMO_USER01'
        role_name = 'DEMO_READER' valid_from = '20260201' valid_to = '20260101' origin = 'DIRECT' ) )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_steps ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'CHECK_MEMBERSHIP' ]-status exp = 'BLOCKED' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'CHECK_ASSIGNMENT' ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD dangling_target.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_steps) = zcl_bd_migration=>preview(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_links = VALUE #( ( system_id = 'DEV' client_id = '100'
                            composite_name = 'DEMO_TEAM' member_name = 'DEMO_NEW' ) )
      it_assignments = VALUE #( )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_steps ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD future_assignment.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_steps) = zcl_bd_migration=>preview(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_links = VALUE #( )
      it_assignments = VALUE #( ( system_id = 'DEV' client_id = '100' user_name = 'DEMO_USER01'
        role_name = 'DEMO_READER' valid_from = '20270101' valid_to = '20271231' origin = 'DIRECT' ) )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'ADD_DIRECT' ]-valid_from exp = '20270101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ action = 'ADD_DIRECT' ]-valid_to exp = '20271231' ).
  ENDMETHOD.

  METHOD other_scope_target.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_steps) = zcl_bd_migration=>preview(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_links = lo_demo->zif_bd_inventory~list_memberships( )
      it_assignments = lo_demo->zif_bd_inventory~list_assignments( )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_REVIEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-action exp = 'COPY_ROLE' ).
  ENDMETHOD.

  METHOD ambiguous_parent.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_roles) = lo_demo->zif_bd_inventory~list_roles( ).
    APPEND VALUE #( system_id = 'DEV' client_id = '100'
      role_name = 'DEMO_TEAM' role_kind = 'SINGLE' ) TO lt_roles.
    DATA(lt_steps) = zcl_bd_migration=>preview(
      it_roles = lt_roles it_links = lo_demo->zif_bd_inventory~list_memberships( )
      it_assignments = lo_demo->zif_bd_inventory~list_assignments( )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_steps ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-action exp = 'CHECK_MEMBERSHIP' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD delete_gate_order.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_steps) = zcl_bd_migration=>preview(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_links = lo_demo->zif_bd_inventory~list_memberships( )
      it_assignments = lo_demo->zif_bd_inventory~list_assignments( )
      iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER'
      iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    DATA(ls_prepare) = lt_steps[ action = 'CTS_DELETE_PREPARE' ].
    DATA(ls_delete) = lt_steps[ action = 'DELETE_OLD_ROLE' ].
    DATA(ls_verify) = lt_steps[ action = 'VERIFY_NEW' ].
    cl_abap_unit_assert=>assert_equals( act = xsdbool( ls_verify-step_no < ls_prepare-step_no ) exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = xsdbool( ls_prepare-step_no < ls_delete-step_no ) exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = ls_delete-status exp = 'MANUAL_GATE' ).
  ENDMETHOD.
ENDCLASS.
