CLASS ltc_role_reader_double DEFINITION FINAL.
  PUBLIC SECTION.
    INTERFACES zif_bd_role_reader.
    DATA response TYPE zif_bd_role_reader=>ty_result.
    DATA calls TYPE i.
ENDCLASS.
CLASS ltc_role_reader_double IMPLEMENTATION.
  METHOD zif_bd_role_reader~read_role.
    calls = calls + 1.
    rs_result = response.
  ENDMETHOD.
ENDCLASS.

CLASS ltc_scoped_read DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA ms_query TYPE zif_bd_role_reader=>ty_query.
    DATA mo_double TYPE REF TO ltc_role_reader_double.
    METHODS setup.
    METHODS found FOR TESTING.
    METHODS empty FOR TESTING.
    METHODS denied FOR TESTING.
    METHODS unavailable FOR TESTING.
    METHODS invalid_input FOR TESTING.
    METHODS client_zero FOR TESTING.
    METHODS wrong_scope FOR TESTING.
    METHODS wrong_row FOR TESTING.
    METHODS duplicate_rows FOR TESTING.
    METHODS unknown_status FOR TESTING.
    METHODS failure_with_data FOR TESTING.
    METHODS found_without_data FOR TESTING.
    METHODS unbound_reader FOR TESTING.
    METHODS wrong_kind FOR TESTING.
ENDCLASS.

CLASS ltc_scoped_read IMPLEMENTATION.
  METHOD setup.
    ms_query = VALUE #( system_id = 'DEV' client_id = '100' role_name = 'DEMO_READER' ).
    mo_double = NEW ltc_role_reader_double( ).
    mo_double->response = VALUE #( query = ms_query status = zif_bd_role_reader=>c_found
      roles = VALUE #( ( system_id = 'DEV' client_id = '100'
                         role_name = 'DEMO_READER' role_kind = 'SINGLE' ) ) ).
  ENDMETHOD.
  METHOD found.
    DATA(ls_result) = zcl_bd_scoped_read=>read( io_reader = mo_double is_query = ms_query ).
    cl_abap_unit_assert=>assert_equals( act = ls_result exp = mo_double->response ).
    cl_abap_unit_assert=>assert_equals( act = mo_double->calls exp = 1 ).
  ENDMETHOD.
  METHOD empty.
    CLEAR mo_double->response-roles.
    mo_double->response-status = zif_bd_role_reader=>c_empty.
    DATA(ls_result) = zcl_bd_scoped_read=>read( io_reader = mo_double is_query = ms_query ).
    cl_abap_unit_assert=>assert_equals( act = ls_result exp = mo_double->response ).
  ENDMETHOD.
  METHOD denied.
    CLEAR mo_double->response-roles.
    mo_double->response-status = zif_bd_role_reader=>c_denied.
    DATA(ls_result) = zcl_bd_scoped_read=>read( io_reader = mo_double is_query = ms_query ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'DENIED' ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
  ENDMETHOD.
  METHOD unavailable.
    CLEAR mo_double->response-roles.
    mo_double->response-status = zif_bd_role_reader=>c_unavailable.
    DATA(ls_result) = zcl_bd_scoped_read=>read( io_reader = mo_double is_query = ms_query ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'UNAVAILABLE' ).
  ENDMETHOD.
  METHOD invalid_input.
    TYPES ty_queries TYPE STANDARD TABLE OF zif_bd_role_reader=>ty_query WITH EMPTY KEY.
    DATA(lt_queries) = VALUE ty_queries(
      ( system_id = 'DEV' role_name = 'DEMO_READER' )
      ( system_id = 'DEV' client_id = 'A00' role_name = 'DEMO_READER' )
      ( system_id = 'DE' client_id = '100' role_name = 'DEMO_READER' )
      ( system_id = 'DEV' client_id = '100' role_name = 'DEMO*' )
      ( system_id = 'DEV' client_id = '100' ) ).
    LOOP AT lt_queries INTO DATA(ls_query).
      DATA(ls_result) = zcl_bd_scoped_read=>read( io_reader = mo_double is_query = ls_query ).
      cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_initial( mo_double->calls ).
  ENDMETHOD.
  METHOD client_zero.
    ms_query-client_id = '000'.
    mo_double->response-query = ms_query.
    mo_double->response-roles[ 1 ]-client_id = '000'.
    DATA(ls_result) = zcl_bd_scoped_read=>read( io_reader = mo_double is_query = ms_query ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'FOUND' ).
  ENDMETHOD.
  METHOD wrong_scope.
    mo_double->response-query-system_id = 'QAS'.
    DATA(ls_result) = zcl_bd_scoped_read=>read( io_reader = mo_double is_query = ms_query ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-query exp = ms_query ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
  ENDMETHOD.
  METHOD wrong_row.
    mo_double->response-roles[ 1 ]-client_id = '200'.
    DATA(ls_result) = zcl_bd_scoped_read=>read( io_reader = mo_double is_query = ms_query ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    mo_double->response-roles[ 1 ]-client_id = '100'.
    mo_double->response-roles[ 1 ]-role_name = 'OTHER'.
    ls_result = zcl_bd_scoped_read=>read( io_reader = mo_double is_query = ms_query ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
  ENDMETHOD.
  METHOD duplicate_rows.
    DATA(ls_role) = mo_double->response-roles[ 1 ].
    APPEND ls_role TO mo_double->response-roles.
    DATA(ls_result) = zcl_bd_scoped_read=>read( io_reader = mo_double is_query = ms_query ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
  ENDMETHOD.
  METHOD unknown_status.
    CLEAR mo_double->response-roles.
    mo_double->response-status = 'MYSTERY'.
    DATA(ls_result) = zcl_bd_scoped_read=>read( io_reader = mo_double is_query = ms_query ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
  ENDMETHOD.
  METHOD failure_with_data.
    mo_double->response-status = zif_bd_role_reader=>c_denied.
    DATA(ls_result) = zcl_bd_scoped_read=>read( io_reader = mo_double is_query = ms_query ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
    cl_abap_unit_assert=>assert_initial( ls_result-roles ).
  ENDMETHOD.
  METHOD found_without_data.
    CLEAR mo_double->response-roles.
    DATA(ls_result) = zcl_bd_scoped_read=>read( io_reader = mo_double is_query = ms_query ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
  ENDMETHOD.
  METHOD unbound_reader.
    DATA lo_reader TYPE REF TO zif_bd_role_reader.
    DATA(ls_result) = zcl_bd_scoped_read=>read( io_reader = lo_reader is_query = ms_query ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
  ENDMETHOD.
  METHOD wrong_kind.
    mo_double->response-roles[ 1 ]-role_kind = 'UNKNOWN'.
    DATA(ls_result) = zcl_bd_scoped_read=>read( io_reader = mo_double is_query = ms_query ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'ERROR' ).
  ENDMETHOD.
ENDCLASS.
