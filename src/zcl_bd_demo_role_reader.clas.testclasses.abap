CLASS ltc_demo_role_reader DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS known_role FOR TESTING.
    METHODS missing_role FOR TESTING.
    METHODS unknown_scope FOR TESTING.
    METHODS direct_invalid FOR TESTING.
ENDCLASS.
CLASS ltc_demo_role_reader IMPLEMENTATION.
  METHOD known_role.
    DATA(lo_reader) = NEW zcl_bd_demo_role_reader( NEW zcl_bd_demo_provider( ) ).
    DATA(ls_result) = zcl_bd_scoped_read=>read( io_reader = lo_reader
      is_query = VALUE #( system_id = 'QAS' client_id = '100' role_name = 'DEMO_READER' ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'FOUND' ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls_result-roles ) exp = 1 ).
  ENDMETHOD.
  METHOD missing_role.
    DATA(lo_reader) = NEW zcl_bd_demo_role_reader( NEW zcl_bd_demo_provider( ) ).
    DATA(ls_result) = zcl_bd_scoped_read=>read( io_reader = lo_reader
      is_query = VALUE #( system_id = 'DEV' client_id = '200' role_name = 'DEMO_TEAM' ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'EMPTY' ).
  ENDMETHOD.
  METHOD unknown_scope.
    DATA(lo_reader) = NEW zcl_bd_demo_role_reader( NEW zcl_bd_demo_provider( ) ).
    DATA(ls_result) = zcl_bd_scoped_read=>read( io_reader = lo_reader
      is_query = VALUE #( system_id = 'DEV' client_id = '000' role_name = 'DEMO_READER' ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'UNAVAILABLE' ).
  ENDMETHOD.
  METHOD direct_invalid.
    DATA(lo_reader) = NEW zcl_bd_demo_role_reader( NEW zcl_bd_demo_provider( ) ).
    DATA(ls_result) = lo_reader->zif_bd_role_reader~read_role(
      VALUE #( system_id = 'DEV' client_id = '100' role_name = '*' ) ).
    cl_abap_unit_assert=>assert_equals( act = ls_result-status exp = 'INVALID' ).
  ENDMETHOD.
ENDCLASS.
