CLASS ltc_assignments DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS role_global FOR TESTING.
    METHODS scope_isolation FOR TESTING.
    METHODS user_and_role FOR TESTING.
    METHODS origins_preserved FOR TESTING.
    METHODS inclusive_dates FOR TESTING.
    METHODS invalid_dates FOR TESTING.
    METHODS invalid_endpoints FOR TESTING.
    METHODS empty_assignments FOR TESTING.
    METHODS missing_role FOR TESTING.
    METHODS client_zero FOR TESTING.
ENDCLASS.

CLASS ltc_assignments IMPLEMENTATION.
  METHOD role_global.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_rows) = zcl_bd_assignments=>find(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_assignments = lo_demo->zif_bd_inventory~list_assignments( )
      iv_as_of = '20260101' iv_role = 'DEMO_READER' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 4 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 3 ]-validity exp = 'EXPIRED' ).
    LOOP AT lt_rows INTO DATA(ls_row).
      cl_abap_unit_assert=>assert_equals( act = ls_row-role_status exp = 'OK' ).
    ENDLOOP.
  ENDMETHOD.

  METHOD scope_isolation.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_rows) = zcl_bd_assignments=>find(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_assignments = lo_demo->zif_bd_inventory~list_assignments( )
      iv_as_of = '20260101' iv_role = 'DEMO_READER'
      iv_system = 'QAS' iv_client = '100' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-system_id exp = 'QAS' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-client_id exp = '100' ).
  ENDMETHOD.

  METHOD user_and_role.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_rows) = zcl_bd_assignments=>find(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_assignments = lo_demo->zif_bd_inventory~list_assignments( )
      iv_as_of = '20260101' iv_user = 'DEMO_USER02' iv_role = 'DEMO_READER' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-origin exp = 'COMPOSITE' ).
    cl_abap_unit_assert=>assert_initial( zcl_bd_assignments=>find(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_assignments = lo_demo->zif_bd_inventory~list_assignments( )
      iv_as_of = '20260101' iv_user = 'DEMO_USER' ) ).
  ENDMETHOD.

  METHOD origins_preserved.
    DATA(lt_rows) = zcl_bd_assignments=>find(
      it_roles = VALUE #( )
      it_assignments = VALUE #(
        ( system_id = 'DEV' client_id = '100' user_name = 'DEMO_USER01'
          role_name = 'DEMO_READER' valid_from = '20250101' valid_to = '99991231' origin = 'DIRECT' )
        ( system_id = 'DEV' client_id = '100' user_name = 'DEMO_USER01'
          role_name = 'DEMO_READER' valid_from = '20250101' valid_to = '99991231' origin = 'COMPOSITE' ) )
      iv_as_of = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-origin exp = 'COMPOSITE' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 2 ]-origin exp = 'DIRECT' ).
  ENDMETHOD.

  METHOD inclusive_dates.
    DATA(lt_assignments) = VALUE zif_bd_types=>ty_assignments(
      ( valid_from = '20260101' valid_to = '20260131' ) ).
    DATA(lt_rows) = zcl_bd_assignments=>find(
      it_roles = VALUE #( ) it_assignments = lt_assignments iv_as_of = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-validity exp = 'ACTIVE' ).
    lt_rows = zcl_bd_assignments=>find(
      it_roles = VALUE #( ) it_assignments = lt_assignments iv_as_of = '20260131' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-validity exp = 'ACTIVE' ).
    lt_rows = zcl_bd_assignments=>find(
      it_roles = VALUE #( ) it_assignments = lt_assignments iv_as_of = '20251231' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-validity exp = 'FUTURE' ).
    lt_rows = zcl_bd_assignments=>find(
      it_roles = VALUE #( ) it_assignments = lt_assignments iv_as_of = '20260201' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-validity exp = 'EXPIRED' ).
  ENDMETHOD.

  METHOD invalid_dates.
    cl_abap_unit_assert=>assert_equals( act = zcl_bd_assignments=>valid_date( '20240229' ) exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = zcl_bd_assignments=>valid_date( '19000229' ) exp = abap_false ).
    cl_abap_unit_assert=>assert_equals( act = zcl_bd_assignments=>valid_date( '20260431' ) exp = abap_false ).
    cl_abap_unit_assert=>assert_equals( act = zcl_bd_assignments=>valid_date( '00000000' ) exp = abap_false ).
    DATA(lt_assignments) = VALUE zif_bd_types=>ty_assignments(
      ( valid_from = '20260201' valid_to = '20260101' ) ).
    DATA(lt_rows) = zcl_bd_assignments=>find(
      it_roles = VALUE #( ) it_assignments = lt_assignments iv_as_of = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-validity exp = 'INVALID' ).
    lt_rows = zcl_bd_assignments=>find(
      it_roles = VALUE #( ) it_assignments = lt_assignments iv_as_of = '00000000' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-validity exp = 'BAD_KEY_DATE' ).
  ENDMETHOD.

  METHOD invalid_endpoints.
    DATA(lt_rows) = zcl_bd_assignments=>find(
      it_roles = VALUE #( )
      it_assignments = VALUE #(
        ( user_name = 'DEMO_USER01' valid_from = '00000000' valid_to = '99991231' )
        ( user_name = 'DEMO_USER02' valid_from = '20260101' valid_to = '20260230' )
        ( user_name = 'DEMO_USER03' valid_from = '20260101' valid_to = '20260101' ) )
      iv_as_of = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-validity exp = 'INVALID' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 2 ]-validity exp = 'INVALID' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 3 ]-validity exp = 'ACTIVE' ).
  ENDMETHOD.

  METHOD empty_assignments.
    cl_abap_unit_assert=>assert_initial( zcl_bd_assignments=>find(
      it_roles = VALUE #( ) it_assignments = VALUE #( )
      iv_as_of = '20260101' iv_role = 'DEMO_READER' ) ).
  ENDMETHOD.

  METHOD missing_role.
    DATA(lt_rows) = zcl_bd_assignments=>find(
      it_roles = VALUE #( ( system_id = 'QAS' client_id = '100' role_name = 'DEMO_READER' )
                          ( system_id = 'DEV' client_id = '200' role_name = 'DEMO_READER' ) )
      it_assignments = VALUE #( ( system_id = 'DEV' client_id = '100' role_name = 'DEMO_READER'
                                  valid_from = '20250101' valid_to = '99991231' ) )
      iv_as_of = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-role_status exp = 'MISSING' ).
  ENDMETHOD.

  METHOD client_zero.
    DATA(lt_rows) = zcl_bd_assignments=>find(
      it_roles = VALUE #( )
      it_assignments = VALUE #( ( system_id = 'DEV' client_id = '000' role_name = 'DEMO_READER' )
                                ( system_id = 'DEV' client_id = '100' role_name = 'DEMO_READER' ) )
      iv_as_of = '20260101' iv_system = 'DEV' iv_client = '000' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-client_id exp = '000' ).
  ENDMETHOD.
ENDCLASS.
