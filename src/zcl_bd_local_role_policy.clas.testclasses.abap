CLASS ltc_local_role_policy DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA ms_query TYPE zif_bd_role_reader=>ty_query.
    METHODS setup.
    METHODS exact_scope FOR TESTING.
    METHODS wrong_system FOR TESTING.
    METHODS wrong_client FOR TESTING.
    METHODS zero_client FOR TESTING.
    METHODS invalid_query FOR TESTING.
    METHODS table_statuses FOR TESTING.
    METHODS single_role FOR TESTING.
    METHODS composite_role FOR TESTING.
    METHODS no_role FOR TESTING.
    METHODS missing_flag FOR TESTING.
    METHODS bad_flag FOR TESTING.
    METHODS wrong_name FOR TESTING.
    METHODS duplicate_rows FOR TESTING.
ENDCLASS.

CLASS ltc_local_role_policy IMPLEMENTATION.
  METHOD setup.
    ms_query = VALUE #( system_id = 'DEV' client_id = '100' role_name = 'DEMO_READER' ).
  ENDMETHOD.
  METHOD exact_scope.
    cl_abap_unit_assert=>assert_initial( zcl_bd_local_role_policy=>check_scope(
      is_query = ms_query iv_system = 'DEV' iv_client = '100' ) ).
  ENDMETHOD.
  METHOD wrong_system.
    cl_abap_unit_assert=>assert_equals( act = zcl_bd_local_role_policy=>check_scope(
      is_query = ms_query iv_system = 'QAS' iv_client = '100' ) exp = 'UNAVAILABLE' ).
  ENDMETHOD.
  METHOD wrong_client.
    cl_abap_unit_assert=>assert_equals( act = zcl_bd_local_role_policy=>check_scope(
      is_query = ms_query iv_system = 'DEV' iv_client = '200' ) exp = 'UNAVAILABLE' ).
  ENDMETHOD.
  METHOD zero_client.
    ms_query-client_id = '000'.
    cl_abap_unit_assert=>assert_initial( zcl_bd_local_role_policy=>check_scope(
      is_query = ms_query iv_system = 'DEV' iv_client = '000' ) ).
    cl_abap_unit_assert=>assert_equals( act = zcl_bd_local_role_policy=>check_scope(
      is_query = ms_query iv_system = 'DEV' iv_client = '100' ) exp = 'UNAVAILABLE' ).
    DATA(ls_result) = zcl_bd_local_role_policy=>map_rows(
      is_query = ms_query it_rows = VALUE #( ( role_name = 'DEMO_READER' flag_type = 'COLL_AGR' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-roles[ 1 ]-client_id exp = '000' ).
  ENDMETHOD.
  METHOD invalid_query.
    CLEAR ms_query-client_id.
    cl_abap_unit_assert=>assert_equals( act = zcl_bd_local_role_policy=>check_scope(
      is_query = ms_query iv_system = 'DEV' iv_client = '100' ) exp = 'INVALID' ).
    DATA(ls_result) = zcl_bd_local_role_policy=>map_rows(
      is_query = ms_query it_rows = VALUE #( ( role_name = 'DEMO_READER' flag_type = 'COLL_AGR' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
  ENDMETHOD.
  METHOD table_statuses.
    cl_abap_unit_assert=>assert_initial( zcl_bd_local_role_policy=>table_check_status( 0 ) ).
    cl_abap_unit_assert=>assert_equals( act = zcl_bd_local_role_policy=>table_check_status( 2 ) exp = 'DENIED' ).
    cl_abap_unit_assert=>assert_equals( act = zcl_bd_local_role_policy=>table_check_status( 3 ) exp = 'DENIED' ).
    cl_abap_unit_assert=>assert_equals( act = zcl_bd_local_role_policy=>table_check_status( 5 ) exp = 'DENIED' ).
    cl_abap_unit_assert=>assert_equals( act = zcl_bd_local_role_policy=>table_check_status( 1 ) exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_equals( act = zcl_bd_local_role_policy=>table_check_status( 4 ) exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_equals( act = zcl_bd_local_role_policy=>table_check_status( 6 ) exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_equals( act = zcl_bd_local_role_policy=>table_check_status( 99 ) exp = 'ERROR' ).
  ENDMETHOD.
  METHOD single_role.
    DATA(ls_result) = zcl_bd_local_role_policy=>map_rows(
      is_query = ms_query it_rows = VALUE #( ( role_name = 'DEMO_READER' flag_type = 'COLL_AGR' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'FOUND' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-query exp = ms_query ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-roles[ 1 ]-role_kind exp = 'SINGLE' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-roles[ 1 ]-system_id exp = 'DEV' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-roles[ 1 ]-client_id exp = '100' ).
  ENDMETHOD.
  METHOD composite_role.
    DATA(ls_result) = zcl_bd_local_role_policy=>map_rows(
      is_query = ms_query it_rows = VALUE #( ( role_name = 'DEMO_READER' composite_flag = 'X' flag_type = 'COLL_AGR' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'FOUND' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-roles[ 1 ]-role_kind exp = 'COMPOSITE' ).
  ENDMETHOD.
  METHOD no_role.
    DATA(ls_result) = zcl_bd_local_role_policy=>map_rows(
      is_query = ms_query it_rows = VALUE #( ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'EMPTY' ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
  ENDMETHOD.
  METHOD missing_flag.
    DATA(ls_result) = zcl_bd_local_role_policy=>map_rows(
      is_query = ms_query it_rows = VALUE #( ( role_name = 'DEMO_READER' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
  ENDMETHOD.
  METHOD bad_flag.
    DATA(ls_result) = zcl_bd_local_role_policy=>map_rows(
      is_query = ms_query it_rows = VALUE #( ( role_name = 'DEMO_READER' composite_flag = 'INVALID' flag_type = 'COLL_AGR' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
  ENDMETHOD.
  METHOD wrong_name.
    DATA(ls_result) = zcl_bd_local_role_policy=>map_rows(
      is_query = ms_query it_rows = VALUE #( ( role_name = 'DEMO_OTHER' flag_type = 'COLL_AGR' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
  ENDMETHOD.
  METHOD duplicate_rows.
    DATA(ls_result) = zcl_bd_local_role_policy=>map_rows(
      is_query = ms_query it_rows = VALUE #( ( role_name = 'DEMO_READER' flag_type = 'COLL_AGR' )
                                             ( role_name = 'DEMO_READER' flag_type = 'COLL_AGR' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
  ENDMETHOD.
ENDCLASS.
