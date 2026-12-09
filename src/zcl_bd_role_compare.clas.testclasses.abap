CLASS ltc_compare DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS compares_clients FOR TESTING.
    METHODS changed_role_kind FOR TESTING.
    METHODS empty_input FOR TESTING.
ENDCLASS.

CLASS ltc_compare IMPLEMENTATION.
  METHOD compares_clients.
    DATA(lo_search) = NEW zcl_bd_role_search( NEW zcl_bd_demo_provider( ) ).
    DATA(lt_dev) = lo_search->find( iv_system = 'DEV' iv_client = '100' ).
    DATA(lt_qas) = lo_search->find( iv_system = 'QAS' iv_client = '100' ).
    DATA(lt_result) = zcl_bd_role_compare=>compare( it_left = lt_dev it_right = lt_qas ).
    cl_abap_unit_assert=>assert_equals(
      act = lt_result[ role_name = 'DEMO_READER' ]-status exp = 'MATCH' ).
    cl_abap_unit_assert=>assert_equals(
      act = lt_result[ role_name = 'DEMO_TEAM' ]-status exp = 'LEFT ONLY' ).
    cl_abap_unit_assert=>assert_equals(
      act = lt_result[ role_name = 'DEMO_REVIEW' ]-status exp = 'RIGHT ONLY' ).
    lt_result = zcl_bd_role_compare=>compare( it_left = lt_qas it_right = lt_dev ).
    cl_abap_unit_assert=>assert_equals(
      act = lt_result[ role_name = 'DEMO_TEAM' ]-status exp = 'RIGHT ONLY' ).
  ENDMETHOD.

  METHOD changed_role_kind.
    DATA(lt_result) = zcl_bd_role_compare=>compare(
      it_left = VALUE #( ( role_name = 'DEMO_ROLE' role_kind = 'SINGLE' ) )
      it_right = VALUE #( ( role_name = 'DEMO_ROLE' role_kind = 'COMPOSITE' ) ) ).
    cl_abap_unit_assert=>assert_equals( act = lt_result[ 1 ]-status exp = 'DIFFERENT' ).
  ENDMETHOD.

  METHOD empty_input.
    cl_abap_unit_assert=>assert_initial(
      zcl_bd_role_compare=>compare( it_left = VALUE #( ) it_right = VALUE #( ) ) ).
  ENDMETHOD.
ENDCLASS.
