CLASS ltc_local_assign_policy DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA ms_query TYPE zif_bd_assignment_reader=>ty_query.
    METHODS setup.
    METHODS no_match FOR TESTING.
    METHODS inclusive_dates FOR TESTING.
    METHODS flags_preserved FOR TESTING.
    METHODS future_and_expired FOR TESTING.
    METHODS invalid_interval FOR TESTING.
    METHODS invalid_date FOR TESTING.
    METHODS wrong_user FOR TESTING.
    METHODS wrong_role FOR TESTING.
    METHODS duplicate_rows FOR TESTING.
    METHODS invalid_query FOR TESTING.
    METHODS zero_client FOR TESTING.
    METHODS overflow FOR TESTING.
    METHODS group_guard FOR TESTING.
    METHODS missing_user FOR TESTING.
    METHODS blank_user_query FOR TESTING.
ENDCLASS.

CLASS ltc_local_assign_policy IMPLEMENTATION.
  METHOD setup.
    ms_query = VALUE #( anchor = VALUE #( system_id = 'DEV' client_id = '100'
      role_name = 'DEMO_READER' ) user_name = 'DEMO_USER01' key_date = '20260101' ).
  ENDMETHOD.
  METHOD no_match.
    DATA(ls_result) = zcl_bd_local_assign_policy=>map_rows( is_query = ms_query it_rows = VALUE #( ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'EMPTY' ).
    cl_abap_unit_assert=>assert_initial( ls_result-rows ).
  ENDMETHOD.
  METHOD inclusive_dates.
    DATA(ls_result) = zcl_bd_local_assign_policy=>map_rows( is_query = ms_query it_rows = VALUE #(
      ( role_name = 'DEMO_READER' user_name = 'DEMO_USER01' valid_from = '20260101' valid_to = '20260101' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'FOUND' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-rows[ 1 ]-validity exp = 'IN_INTERVAL' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-query exp = ms_query ).
  ENDMETHOD.
  METHOD flags_preserved.
    DATA(ls_result) = zcl_bd_local_assign_policy=>map_rows( is_query = ms_query it_rows = VALUE #(
      ( role_name = 'DEMO_READER' user_name = 'DEMO_USER01' valid_from = '20250101' valid_to = '99991231'
        col_flag = 'X' org_flag = 'X' exclude_flag = 'Y' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-rows[ 1 ]-col_flag exp = 'X' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-rows[ 1 ]-org_flag exp = 'X' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-rows[ 1 ]-exclude_flag exp = 'Y' ).
  ENDMETHOD.
  METHOD future_and_expired.
    DATA(ls_result) = zcl_bd_local_assign_policy=>map_rows( is_query = ms_query it_rows = VALUE #(
      ( role_name = 'DEMO_READER' user_name = 'DEMO_USER01' valid_from = '20270101' valid_to = '20271231' )
      ( role_name = 'DEMO_READER' user_name = 'DEMO_USER01' valid_from = '20250101' valid_to = '20251231' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-rows[ 1 ]-validity exp = 'EXPIRED' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-rows[ 2 ]-validity exp = 'FUTURE' ).
  ENDMETHOD.
  METHOD invalid_interval.
    DATA(ls_result) = zcl_bd_local_assign_policy=>map_rows( is_query = ms_query it_rows = VALUE #(
      ( role_name = 'DEMO_READER' user_name = 'DEMO_USER01' valid_from = '20260201' valid_to = '20260101' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-rows[ 1 ]-validity exp = 'INVALID' ).
  ENDMETHOD.
  METHOD invalid_date.
    DATA(ls_result) = zcl_bd_local_assign_policy=>map_rows( is_query = ms_query it_rows = VALUE #(
      ( role_name = 'DEMO_READER' user_name = 'DEMO_USER01' valid_from = '20260230' valid_to = '99991231' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-rows[ 1 ]-validity exp = 'INVALID' ).
  ENDMETHOD.
  METHOD wrong_user.
    DATA(ls_result) = zcl_bd_local_assign_policy=>map_rows( is_query = ms_query it_rows = VALUE #(
      ( role_name = 'DEMO_READER' user_name = 'DEMO_USER01' valid_from = '20250101' valid_to = '99991231' )
      ( role_name = 'DEMO_READER' user_name = 'DEMO_USER02' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-rows ).
  ENDMETHOD.
  METHOD wrong_role.
    DATA(ls_result) = zcl_bd_local_assign_policy=>map_rows( is_query = ms_query it_rows = VALUE #(
      ( role_name = 'DEMO_OTHER' user_name = 'DEMO_USER01' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
  ENDMETHOD.
  METHOD duplicate_rows.
    DATA(ls_result) = zcl_bd_local_assign_policy=>map_rows( is_query = ms_query it_rows = VALUE #(
      ( role_name = 'DEMO_READER' user_name = 'DEMO_USER01' valid_from = '20250101' valid_to = '99991231' )
      ( role_name = 'DEMO_READER' user_name = 'DEMO_USER01' valid_from = '20250101' valid_to = '99991231' col_flag = 'X' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-rows ).
  ENDMETHOD.
  METHOD invalid_query.
    ms_query-user_name = '*'.
    DATA(ls_result) = zcl_bd_local_assign_policy=>map_rows( is_query = ms_query it_rows = VALUE #( ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
    ms_query-user_name = 'DEMO_USER01'.
    ms_query-key_date = '20260230'.
    ls_result = zcl_bd_local_assign_policy=>map_rows( is_query = ms_query it_rows = VALUE #( ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
  METHOD zero_client.
    ms_query-anchor-client_id = '000'.
    DATA(ls_result) = zcl_bd_local_assign_policy=>map_rows( is_query = ms_query it_rows = VALUE #(
      ( role_name = 'DEMO_READER' user_name = 'DEMO_USER01' valid_from = '20250101' valid_to = '99991231' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-rows[ 1 ]-client_id exp = '000' ).
  ENDMETHOD.
  METHOD group_guard.
    cl_abap_unit_assert=>assert_equals(
      act = zcl_bd_local_assign_policy=>group_is_usable( iv_group = 'DEMO' iv_subrc = 0 )
      exp = abap_true ).
    cl_abap_unit_assert=>assert_initial(
      zcl_bd_local_assign_policy=>group_is_usable( iv_group = space iv_subrc = 0 ) ).
    cl_abap_unit_assert=>assert_initial(
      zcl_bd_local_assign_policy=>group_is_usable( iv_group = '*' iv_subrc = 0 ) ).
  ENDMETHOD.
  METHOD missing_user.
    cl_abap_unit_assert=>assert_initial(
      zcl_bd_local_assign_policy=>group_is_usable( iv_group = 'DEMO' iv_subrc = 4 ) ).
  ENDMETHOD.
  METHOD blank_user_query.
    CLEAR ms_query-user_name.
    DATA(ls_result) = zcl_bd_local_assign_policy=>map_rows( is_query = ms_query it_rows = VALUE #( ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
    cl_abap_unit_assert=>assert_initial( ls_result-rows ).
  ENDMETHOD.
  METHOD overflow.
    DATA lt_raw TYPE zcl_bd_local_assign_policy=>ty_raw_rows.
    DO 1001 TIMES.
      APPEND VALUE #( role_name = 'DEMO_READER' user_name = 'DEMO_USER01' ) TO lt_raw.
    ENDDO.
    DATA(ls_result) = zcl_bd_local_assign_policy=>map_rows( is_query = ms_query it_rows = lt_raw ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-rows ).
  ENDMETHOD.
ENDCLASS.
