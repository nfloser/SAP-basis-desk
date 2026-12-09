CLASS ltc_batch_migration DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA mt_roles TYPE zif_bd_types=>ty_roles.
    DATA mt_links TYPE zif_bd_types=>ty_memberships.
    DATA mt_assign TYPE zif_bd_types=>ty_assignments.
    METHODS setup.
    METHODS exact_selection FOR TESTING.
    METHODS invalid_selection FOR TESTING.
    METHODS empty_selection FOR TESTING.
    METHODS all_scopes FOR TESTING.
    METHODS collision_holds_all FOR TESTING.
    METHODS missing_source FOR TESTING.
    METHODS unknown_scope FOR TESTING.
    METHODS stable_order FOR TESTING.
    METHODS explicit_client_zero FOR TESTING.
    METHODS malformed_core_scope FOR TESTING.
    METHODS all_scopes_blocked FOR TESTING.
    METHODS invalid_dependency_holds FOR TESTING.
ENDCLASS.

CLASS ltc_batch_migration IMPLEMENTATION.
  METHOD setup.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    mt_roles = lo_demo->zif_bd_inventory~list_roles( ).
    mt_links = lo_demo->zif_bd_inventory~list_memberships( ).
    mt_assign = lo_demo->zif_bd_inventory~list_assignments( ).
  ENDMETHOD.

  METHOD exact_selection.
    DATA lt_scopes TYPE zcl_bd_batch_migration=>ty_scopes.
    DATA lv_error TYPE string.
    zcl_bd_batch_migration=>validate_selection(
      EXPORTING it_selection = VALUE #( ( sign = 'I' option = 'EQ' low = 'QAS/100' )
                                        ( sign = 'I' option = 'EQ' low = 'DEV/100' )
                                        ( sign = 'I' option = 'EQ' low = 'DEV/100' ) )
      IMPORTING et_scopes = lt_scopes ev_error = lv_error ).
    cl_abap_unit_assert=>assert_initial( lv_error ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_scopes ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_scopes[ 1 ] exp = 'DEV/100' ).
    cl_abap_unit_assert=>assert_equals( act = lt_scopes[ 2 ] exp = 'QAS/100' ).
  ENDMETHOD.

  METHOD invalid_selection.
    DATA lt_scopes TYPE zcl_bd_batch_migration=>ty_scopes.
    DATA lv_error TYPE string.
    DATA(lt_bad) = VALUE zcl_bd_batch_migration=>ty_selection(
      ( sign = 'I' option = 'CP' low = 'DEV/*' )
      ( sign = 'E' option = 'EQ' low = 'DEV/100' )
      ( sign = 'I' option = 'BT' low = 'DEV/100' high = 'DEV/200' )
      ( sign = 'I' option = 'EQ' low = 'DEV/10X' )
      ( sign = 'I' option = 'EQ' low = 'DEV100' )
      ( sign = 'I' option = 'EQ' low = 'DEV/100' high = 'DEV/200' ) ).
    LOOP AT lt_bad INTO DATA(ls_bad).
      zcl_bd_batch_migration=>validate_selection(
        EXPORTING it_selection = VALUE #( ( sign = 'I' option = 'EQ' low = 'QAS/100' ) ( ls_bad ) )
        IMPORTING et_scopes = lt_scopes ev_error = lv_error ).
      cl_abap_unit_assert=>assert_not_initial( lv_error ).
      cl_abap_unit_assert=>assert_initial( lt_scopes ).
    ENDLOOP.
  ENDMETHOD.

  METHOD empty_selection.
    DATA lt_scopes TYPE zcl_bd_batch_migration=>ty_scopes.
    DATA lv_error TYPE string.
    zcl_bd_batch_migration=>validate_selection(
      EXPORTING it_selection = VALUE #( )
      IMPORTING et_scopes = lt_scopes ev_error = lv_error ).
    cl_abap_unit_assert=>assert_not_initial( lv_error ).
    cl_abap_unit_assert=>assert_initial( lt_scopes ).
    DATA(lt_steps) = zcl_bd_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = lt_scopes iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD all_scopes.
    DATA(lt_steps) = zcl_bd_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'DEV/100' ) ( 'DEV/200' ) ( 'QAS/100' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    DATA lv_copies TYPE i.
    DATA lv_index TYPE i.
    LOOP AT lt_steps INTO DATA(ls_step).
      lv_index = lv_index + 1.
      cl_abap_unit_assert=>assert_equals( act = ls_step-step_no exp = lv_index ).
      IF ls_step-action = 'COPY_ROLE'.
        lv_copies = lv_copies + 1.
      ENDIF.
      IF ls_step-system_id = 'DEV' AND ls_step-client_id = '200'.
        cl_abap_unit_assert=>assert_equals(
          act = xsdbool( ls_step-action <> 'ADD_DIRECT' ) exp = abap_true ).
      ENDIF.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( act = lv_copies exp = 3 ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'DEV'
      client_id = '200' action = 'REVIEW_HISTORY'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'QAS'
      client_id = '100' action = 'ADD_MEMBERSHIP' object_name = 'DEMO_REVIEW'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
  ENDMETHOD.

  METHOD collision_holds_all.
    DATA(lt_steps) = zcl_bd_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'DEV/100' ) ( 'QAS/100' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_REVIEW' iv_date = '20260101' ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'DEV' status = 'HELD'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'QAS'
      action = 'CHECK_TARGET' status = 'BLOCKED'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    LOOP AT lt_steps INTO DATA(ls_step).
      cl_abap_unit_assert=>assert_equals(
        act = xsdbool( ls_step-status = 'BLOCKED' OR ls_step-status = 'HELD' ) exp = abap_true ).
    ENDLOOP.
  ENDMETHOD.

  METHOD missing_source.
    DELETE mt_roles WHERE system_id = 'QAS' AND role_name = 'DEMO_READER'.
    DATA(lt_steps) = zcl_bd_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'DEV/100' ) ( 'QAS/100' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'QAS'
      action = 'CHECK_SOURCE' status = 'BLOCKED'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'DEV' status = 'HELD'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
  ENDMETHOD.

  METHOD unknown_scope.
    DATA(lt_steps) = zcl_bd_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'DEV/999' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-client_id exp = '999' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.

  METHOD stable_order.
    DATA(lt_first) = zcl_bd_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'QAS/100' ) ( 'DEV/100' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    DATA(lt_second) = zcl_bd_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'DEV/100' ) ( 'QAS/100' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_first exp = lt_second ).
    cl_abap_unit_assert=>assert_equals( act = lt_first[ 1 ]-system_id exp = 'DEV' ).
  ENDMETHOD.

  METHOD explicit_client_zero.
    APPEND VALUE #( system_id = 'DEV' client_id = '000' role_name = 'DEMO_READER'
      role_kind = 'SINGLE' ) TO mt_roles.
    DATA(lt_steps) = zcl_bd_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'DEV/000' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-client_id exp = '000' ).
    cl_abap_unit_assert=>assert_equals( act = lt_steps[ 1 ]-action exp = 'COPY_ROLE' ).
  ENDMETHOD.

  METHOD all_scopes_blocked.
    DATA(lt_steps) = zcl_bd_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'DEV/100' ) ( 'QAS/100' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260230' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_steps ) exp = 2 ).
    LOOP AT lt_steps INTO DATA(ls_step).
      cl_abap_unit_assert=>assert_equals( act = ls_step-status exp = 'BLOCKED' ).
      cl_abap_unit_assert=>assert_equals( act = ls_step-action exp = 'CHECK_INPUT' ).
    ENDLOOP.
  ENDMETHOD.

  METHOD invalid_dependency_holds.
    INSERT VALUE #( system_id = 'DEV' client_id = '100'
      composite_name = 'DEMO_MISSING' member_name = 'DEMO_READER' ) INTO TABLE mt_links.
    DATA(lt_steps) = zcl_bd_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'DEV/100' ) ( 'DEV/200' ) ( 'QAS/100' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_steps ) exp = 3 ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'DEV'
      client_id = '100' action = 'CHECK_MEMBERSHIP' status = 'BLOCKED'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    LOOP AT lt_steps INTO DATA(ls_step) WHERE status = 'HELD'.
      cl_abap_unit_assert=>assert_equals( act = ls_step-action exp = 'CHECK_SCOPE' ).
    ENDLOOP.
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'DEV'
      client_id = '200' status = 'HELD'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'QAS'
      client_id = '100' status = 'HELD'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
  ENDMETHOD.

  METHOD malformed_core_scope.
    DATA(lt_steps) = zcl_bd_batch_migration=>preview(
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign
      it_scopes = VALUE #( ( 'DEV/ABC' ) ( 'QAS/100' ) )
      iv_old = 'DEMO_READER' iv_new = 'DEMO_NEW' iv_date = '20260101' ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY object_name = 'DEV/ABC' status = 'BLOCKED'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    READ TABLE lt_steps TRANSPORTING NO FIELDS WITH KEY system_id = 'QAS' status = 'HELD'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
  ENDMETHOD.
ENDCLASS.
