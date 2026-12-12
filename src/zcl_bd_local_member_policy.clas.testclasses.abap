CLASS ltc_local_member_policy DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA ms_query TYPE zif_bd_membership_reader=>ty_query.
    METHODS setup.
    METHODS forward FOR TESTING.
    METHODS reverse FOR TESTING.
    METHODS compare_common_and_one_sided FOR TESTING.
    METHODS compare_an_empty_side FOR TESTING.
    METHODS compare_both_empty FOR TESTING.
    METHODS empty FOR TESTING.
    METHODS invalid_direction FOR TESTING.
    METHODS wrong_anchor FOR TESTING.
    METHODS malformed_endpoint FOR TESTING.
    METHODS duplicate_link FOR TESTING.
    METHODS self_link FOR TESTING.
    METHODS excessive_rows FOR TESTING.
    METHODS foreign_response FOR TESTING.
    METHODS failure_with_links FOR TESTING.
    METHODS denied_without_links FOR TESTING.
    METHODS found_without_links FOR TESTING.
    METHODS zero_client FOR TESTING.
    METHODS response_identity FOR TESTING.
    METHODS exact_limit FOR TESTING.
    METHODS unknown_status FOR TESTING.
    METHODS wrong_reverse_anchor FOR TESTING.
    METHODS invalid_client FOR TESTING.
ENDCLASS.

CLASS ltc_local_member_policy IMPLEMENTATION.
  METHOD setup.
    ms_query = VALUE #( anchor = VALUE #( system_id = 'DEV' client_id = '100'
      role_name = 'DEMO_TEAM' ) direction = 'M' ).
  ENDMETHOD.
  METHOD forward.
    DATA(ls_result) = zcl_bd_local_member_policy=>map_rows(
      is_query = ms_query it_rows = VALUE #( ( composite_name = 'DEMO_TEAM' member_name = 'DEMO_Z' )
                                            ( composite_name = 'DEMO_TEAM' member_name = 'DEMO_A' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'FOUND' ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls_result-links ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-links[ 1 ]-member_name exp = 'DEMO_A' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-links[ 1 ]-client_id exp = '100' ).
    cl_abap_unit_assert=>assert_equals( act = zcl_bd_local_member_policy=>validate_response(
      is_query = ms_query is_response = ls_result ) exp = ls_result ).
  ENDMETHOD.
  METHOD reverse.
    ms_query-direction = 'U'.
    ms_query-anchor-role_name = 'DEMO_READER'.
    DATA(ls_result) = zcl_bd_local_member_policy=>map_rows(
      is_query = ms_query it_rows = VALUE #( ( composite_name = 'DEMO_TEAM' member_name = 'DEMO_READER' )
                                            ( composite_name = 'DEMO_OTHER' member_name = 'DEMO_READER' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'FOUND' ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls_result-links ) exp = 2 ).
  ENDMETHOD.
  METHOD compare_common_and_one_sided.
    DATA(lt_rows) = zcl_bd_local_member_policy=>compare_parents(
      it_left = VALUE #( ( composite_name = 'DEMO_COMMON' member_name = 'DEMO_A' )
                         ( composite_name = 'DEMO_LEFT' member_name = 'DEMO_A' ) )
      it_right = VALUE #( ( composite_name = 'DEMO_COMMON' member_name = 'DEMO_S' )
                          ( composite_name = 'DEMO_RIGHT' member_name = 'DEMO_S' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 3 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ role_name = 'DEMO_COMMON' ]-status exp = 'MATCH' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ role_name = 'DEMO_LEFT' ]-status exp = 'LEFT ONLY' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ role_name = 'DEMO_RIGHT' ]-status exp = 'RIGHT ONLY' ).
  ENDMETHOD.
  METHOD compare_an_empty_side.
    DATA(lt_rows) = zcl_bd_local_member_policy=>compare_parents(
      it_left = VALUE #( )
      it_right = VALUE #( ( composite_name = 'DEMO_RIGHT' member_name = 'DEMO_S' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'RIGHT ONLY' ).
  ENDMETHOD.
  METHOD compare_both_empty.
    cl_abap_unit_assert=>assert_initial( zcl_bd_local_member_policy=>compare_parents(
      it_left = VALUE #( ) it_right = VALUE #( ) ) ).
  ENDMETHOD.
  METHOD empty.
    DATA(ls_result) = zcl_bd_local_member_policy=>map_rows( is_query = ms_query it_rows = VALUE #( ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'EMPTY' ).
    cl_abap_unit_assert=>assert_initial( ls_result-links ).
  ENDMETHOD.
  METHOD invalid_direction.
    ms_query-direction = 'X'.
    DATA(ls_result) = zcl_bd_local_member_policy=>map_rows( is_query = ms_query it_rows = VALUE #( ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
  METHOD wrong_anchor.
    DATA(ls_result) = zcl_bd_local_member_policy=>map_rows( is_query = ms_query
      it_rows = VALUE #( ( composite_name = 'DEMO_TEAM' member_name = 'DEMO_A' )
                         ( composite_name = 'DEMO_OTHER' member_name = 'DEMO_A' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-links ).
  ENDMETHOD.
  METHOD malformed_endpoint.
    DATA(ls_result) = zcl_bd_local_member_policy=>map_rows( is_query = ms_query
      it_rows = VALUE #( ( composite_name = 'DEMO_TEAM' member_name = '*' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-links ).
  ENDMETHOD.
  METHOD duplicate_link.
    DATA(ls_result) = zcl_bd_local_member_policy=>map_rows( is_query = ms_query
      it_rows = VALUE #( ( composite_name = 'DEMO_TEAM' member_name = 'DEMO_A' )
                         ( composite_name = 'DEMO_TEAM' member_name = 'DEMO_A' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-links ).
  ENDMETHOD.
  METHOD self_link.
    DATA(ls_result) = zcl_bd_local_member_policy=>map_rows( is_query = ms_query
      it_rows = VALUE #( ( composite_name = 'DEMO_TEAM' member_name = 'DEMO_TEAM' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
  ENDMETHOD.
  METHOD excessive_rows.
    DATA lt_rows TYPE zcl_bd_local_member_policy=>ty_raw_rows.
    DO 1001 TIMES.
      APPEND VALUE #( composite_name = 'DEMO_TEAM' member_name = |DEMO_{ sy-index }| ) TO lt_rows.
    ENDDO.
    DATA(ls_result) = zcl_bd_local_member_policy=>map_rows( is_query = ms_query it_rows = lt_rows ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-links ).
  ENDMETHOD.
  METHOD foreign_response.
    DATA(ls_result) = zcl_bd_local_member_policy=>validate_response( is_query = ms_query
      is_response = VALUE #( query = ms_query status = 'FOUND'
        links = VALUE #( ( system_id = 'DEV' client_id = '200'
          composite_name = 'DEMO_TEAM' member_name = 'DEMO_A' ) ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-links ).
  ENDMETHOD.
  METHOD failure_with_links.
    DATA(ls_result) = zcl_bd_local_member_policy=>validate_response( is_query = ms_query
      is_response = VALUE #( query = ms_query status = 'DENIED'
        links = VALUE #( ( system_id = 'DEV' client_id = '100'
          composite_name = 'DEMO_TEAM' member_name = 'DEMO_A' ) ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-links ).
  ENDMETHOD.
  METHOD denied_without_links.
    DATA(ls_result) = zcl_bd_local_member_policy=>validate_response( is_query = ms_query
      is_response = VALUE #( query = ms_query status = 'DENIED' ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'DENIED' ).
    cl_abap_unit_assert=>assert_initial( ls_result-links ).
  ENDMETHOD.
  METHOD found_without_links.
    DATA(ls_result) = zcl_bd_local_member_policy=>validate_response( is_query = ms_query
      is_response = VALUE #( query = ms_query status = 'FOUND' ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
  ENDMETHOD.
  METHOD zero_client.
    ms_query-anchor-client_id = '000'.
    DATA(ls_result) = zcl_bd_local_member_policy=>map_rows( is_query = ms_query
      it_rows = VALUE #( ( composite_name = 'DEMO_TEAM' member_name = 'DEMO_A' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'FOUND' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-links[ 1 ]-client_id exp = '000' ).
  ENDMETHOD.
  METHOD exact_limit.
    DATA lt_rows TYPE zcl_bd_local_member_policy=>ty_raw_rows.
    DO 1000 TIMES.
      APPEND VALUE #( composite_name = 'DEMO_TEAM' member_name = |DEMO_{ sy-index }| ) TO lt_rows.
    ENDDO.
    DATA(ls_result) = zcl_bd_local_member_policy=>map_rows( is_query = ms_query it_rows = lt_rows ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'FOUND' ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls_result-links ) exp = 1000 ).
  ENDMETHOD.
  METHOD unknown_status.
    DATA(ls_result) = zcl_bd_local_member_policy=>validate_response( is_query = ms_query
      is_response = VALUE #( query = ms_query status = 'UNKNOWN' ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
  ENDMETHOD.
  METHOD wrong_reverse_anchor.
    ms_query-direction = 'U'.
    ms_query-anchor-role_name = 'DEMO_READER'.
    DATA(ls_result) = zcl_bd_local_member_policy=>map_rows( is_query = ms_query
      it_rows = VALUE #( ( composite_name = 'DEMO_TEAM' member_name = 'DEMO_READER' )
                         ( composite_name = 'DEMO_OTHER' member_name = 'DEMO_WRITER' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-links ).
  ENDMETHOD.
  METHOD invalid_client.
    ms_query-anchor-client_id = 'ABC'.
    DATA(ls_result) = zcl_bd_local_member_policy=>map_rows( is_query = ms_query
      it_rows = VALUE #( ( composite_name = 'DEMO_TEAM' member_name = 'DEMO_A' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
    cl_abap_unit_assert=>assert_initial( ls_result-links ).
  ENDMETHOD.
  METHOD response_identity.
    DATA(ls_other) = ms_query.
    ls_other-direction = 'U'.
    DATA(ls_result) = zcl_bd_local_member_policy=>validate_response( is_query = ms_query
      is_response = VALUE #( query = ls_other status = 'EMPTY' ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
  ENDMETHOD.
ENDCLASS.

CLASS lcl_comparison_reader DEFINITION FINAL.
  PUBLIC SECTION.
    INTERFACES zif_bd_role_reader.
    INTERFACES zif_bd_membership_reader.
    DATA membership_calls TYPE i.
    DATA right_role_status TYPE zif_bd_role_reader=>ty_status VALUE 'FOUND'.
    DATA right_link_status TYPE zif_bd_role_reader=>ty_status VALUE 'FOUND'.
    DATA left_link_status TYPE zif_bd_role_reader=>ty_status VALUE 'FOUND'.
    DATA foreign_client TYPE abap_bool.
ENDCLASS.

CLASS lcl_comparison_reader IMPLEMENTATION.
  METHOD zif_bd_role_reader~read_role.
    rs_result-query = is_query.
    rs_result-status = 'FOUND'.
    IF is_query-role_name = 'DEMO_S'.
      rs_result-status = right_role_status.
    ENDIF.
    IF rs_result-status = 'FOUND'.
      rs_result-roles = VALUE #( ( system_id = is_query-system_id
        client_id = is_query-client_id role_name = is_query-role_name role_kind = 'SINGLE' ) ).
    ENDIF.
  ENDMETHOD.

  METHOD zif_bd_membership_reader~read_links.
    membership_calls = membership_calls + 1.
    rs_result-query = is_query.
    rs_result-status = left_link_status.
    IF is_query-anchor-role_name = 'DEMO_S'.
      rs_result-status = right_link_status.
    ENDIF.
    IF rs_result-status = 'FOUND'.
      DATA(lv_client) = is_query-anchor-client_id.
      IF foreign_client = abap_true AND is_query-anchor-role_name = 'DEMO_S'.
        lv_client = '200'.
      ENDIF.
      rs_result-links = VALUE #( ( system_id = is_query-anchor-system_id
        client_id = lv_client composite_name = 'DEMO_TEAM'
        member_name = is_query-anchor-role_name ) ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

CLASS ltc_parent_comparison DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA mo_reader TYPE REF TO lcl_comparison_reader.
    METHODS setup.
    METHODS run_comparison RETURNING VALUE(rs_result) TYPE zcl_bd_local_member_policy=>ty_comparison.
    METHODS denies_partial_result FOR TESTING.
    METHODS empty_is_authorized FOR TESTING.
    METHODS both_empty_are_authorized FOR TESTING.
    METHODS checks_role_before_links FOR TESTING.
    METHODS rejects_foreign_result FOR TESTING.
ENDCLASS.

CLASS ltc_parent_comparison IMPLEMENTATION.
  METHOD setup.
    mo_reader = NEW lcl_comparison_reader( ).
  ENDMETHOD.

  METHOD run_comparison.
    rs_result = zcl_bd_local_member_policy=>read_parent_comparison(
      io_roles = mo_reader io_memberships = mo_reader
      is_left = VALUE #( system_id = 'DEV' client_id = '100' role_name = 'DEMO_A' )
      iv_other = 'DEMO_S' ).
  ENDMETHOD.

  METHOD denies_partial_result.
    mo_reader->right_link_status = 'DENIED'.
    DATA(ls_result) = run_comparison( ).
    cl_abap_unit_assert=>assert_equals( act = mo_reader->membership_calls exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'DENIED' ).
    cl_abap_unit_assert=>assert_initial( ls_result-rows ).
  ENDMETHOD.

  METHOD empty_is_authorized.
    mo_reader->right_link_status = 'EMPTY'.
    DATA(ls_result) = run_comparison( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'FOUND' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-rows[ 1 ]-status exp = 'LEFT ONLY' ).
  ENDMETHOD.

  METHOD both_empty_are_authorized.
    mo_reader->left_link_status = 'EMPTY'.
    mo_reader->right_link_status = 'EMPTY'.
    DATA(ls_result) = run_comparison( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'FOUND' ).
    cl_abap_unit_assert=>assert_initial( ls_result-rows ).
  ENDMETHOD.

  METHOD checks_role_before_links.
    mo_reader->right_role_status = 'EMPTY'.
    DATA(ls_result) = run_comparison( ).
    cl_abap_unit_assert=>assert_equals( act = mo_reader->membership_calls exp = 0 ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'EMPTY' ).
    cl_abap_unit_assert=>assert_initial( ls_result-rows ).
  ENDMETHOD.

  METHOD rejects_foreign_result.
    mo_reader->foreign_client = abap_true.
    DATA(ls_result) = run_comparison( ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-rows ).
  ENDMETHOD.
ENDCLASS.
