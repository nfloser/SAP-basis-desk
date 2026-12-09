CLASS ltc_selection DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS valid_list FOR TESTING.
    METHODS invalid_mode FOR TESTING.
    METHODS stale_filters FOR TESTING.
    METHODS audit_isolation FOR TESTING.
    METHODS valid_batch FOR TESTING.
    METHODS valid_transport_check FOR TESTING.
ENDCLASS.

CLASS ltc_selection IMPLEMENTATION.
  METHOD valid_list.
    cl_abap_unit_assert=>assert_initial( zcl_bd_selection=>validate(
      VALUE #( mode = 'LIST' system_id = 'DEV' client_input = '100' role_name = 'DEMO_READER' ) ) ).
  ENDMETHOD.
  METHOD invalid_mode.
    cl_abap_unit_assert=>assert_not_initial( zcl_bd_selection=>validate( VALUE #( mode = 'UNKNOWN' ) ) ).
  ENDMETHOD.
  METHOD stale_filters.
    cl_abap_unit_assert=>assert_not_initial( zcl_bd_selection=>validate(
      VALUE #( mode = 'LIST' request_id = 'DEVK900001' ) ) ).
    cl_abap_unit_assert=>assert_not_initial( zcl_bd_selection=>validate(
      VALUE #( mode = 'LIST' scopes = VALUE #( ( sign = 'I' option = 'EQ' low = 'DEV/100' ) ) ) ) ).
    cl_abap_unit_assert=>assert_not_initial( zcl_bd_selection=>validate(
      VALUE #( mode = 'LIST' target_role = 'DEMO_NEW' ) ) ).
    cl_abap_unit_assert=>assert_not_initial( zcl_bd_selection=>validate(
      VALUE #( mode = 'LIST' right_system = 'QAS' ) ) ).
    cl_abap_unit_assert=>assert_not_initial( zcl_bd_selection=>validate(
      VALUE #( mode = 'LIST' user_name = 'DEMO_USER01' ) ) ).
  ENDMETHOD.
  METHOD audit_isolation.
    cl_abap_unit_assert=>assert_not_initial( zcl_bd_selection=>validate(
      VALUE #( mode = 'BATCH' demo_audit = abap_true ) ) ).
    cl_abap_unit_assert=>assert_not_initial( zcl_bd_selection=>validate(
      VALUE #( mode = 'PLAN' decision = 'A' ) ) ).
    cl_abap_unit_assert=>assert_not_initial( zcl_bd_selection=>validate(
      VALUE #( mode = 'PLAN' demo_audit = abap_true reason = 'No decision' ) ) ).
    cl_abap_unit_assert=>assert_initial( zcl_bd_selection=>validate(
      VALUE #( mode = 'PLAN' demo_audit = abap_true decision = 'A' reason = 'Demo' ) ) ).
  ENDMETHOD.
  METHOD valid_batch.
    cl_abap_unit_assert=>assert_initial( zcl_bd_selection=>validate(
      VALUE #( mode = 'BATCH' target_role = 'DEMO_NEW'
        scopes = VALUE #( ( sign = 'I' option = 'EQ' low = 'DEV/100' ) ) ) ) ).
  ENDMETHOD.
  METHOD valid_transport_check.
    cl_abap_unit_assert=>assert_initial( zcl_bd_selection=>validate(
      VALUE #( mode = 'CTCHK' request_id = 'DEVK900002' target_role = 'DEMO_NEW' ) ) ).
  ENDMETHOD.
ENDCLASS.
