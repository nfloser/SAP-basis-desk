CLASS ltc_integration DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS shared_inventory FOR TESTING.
    METHODS composite_assignment_path FOR TESTING.
ENDCLASS.

CLASS ltc_integration IMPLEMENTATION.
  METHOD shared_inventory.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lo_search) = NEW zcl_bd_role_search( lo_demo ).
    DATA(lt_roles) = lo_demo->zif_bd_inventory~list_roles( ).
    DATA(lt_links) = lo_demo->zif_bd_inventory~list_memberships( ).
    DATA(lt_assignments) = lo_demo->zif_bd_inventory~list_assignments( ).
    DATA(lt_dev) = lo_search->find( iv_system = 'DEV' iv_client = '100' ).
    DATA(lt_qas) = lo_search->find( iv_system = 'QAS' iv_client = '100' ).
    DATA(lt_diff) = zcl_bd_role_compare=>compare( it_left = lt_dev it_right = lt_qas ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_diff ) exp = 3 ).
    DATA(lt_usage) = zcl_bd_memberships=>find(
      it_roles = lt_roles it_links = lt_links iv_role = 'DEMO_READER'
      iv_reverse = abap_true iv_system = 'QAS' iv_client = '100' ).
    cl_abap_unit_assert=>assert_equals( act = lt_usage[ 1 ]-composite_name exp = 'DEMO_REVIEW' ).
    cl_abap_unit_assert=>assert_equals(
      act = lt_diff[ role_name = lt_usage[ 1 ]-composite_name ]-status exp = 'RIGHT ONLY' ).
    DATA(lt_users) = zcl_bd_assignments=>find(
      it_roles = lt_roles it_assignments = lt_assignments
      iv_role = 'DEMO_READER' iv_system = 'QAS' iv_client = '100' iv_as_of = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_users ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_users[ 1 ]-role_status exp = 'OK' ).
  ENDMETHOD.

  METHOD composite_assignment_path.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_roles) = lo_demo->zif_bd_inventory~list_roles( ).
    DATA(lt_links) = lo_demo->zif_bd_inventory~list_memberships( ).
    DATA(lt_users) = zcl_bd_assignments=>find(
      it_roles = lt_roles it_assignments = lo_demo->zif_bd_inventory~list_assignments( )
      iv_user = 'DEMO_USER02' iv_as_of = '20260101'
      iv_system = 'DEV' iv_client = '100' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_users ) exp = 2 ).
    READ TABLE lt_users INTO DATA(ls_direct) WITH KEY origin = 'DIRECT'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    READ TABLE lt_users INTO DATA(ls_indirect) WITH KEY origin = 'COMPOSITE'.
    cl_abap_unit_assert=>assert_subrc( exp = 0 ).
    DATA(lt_members) = zcl_bd_memberships=>find(
      it_roles = lt_roles it_links = lt_links iv_role = ls_direct-role_name
      iv_reverse = abap_false iv_system = ls_direct-system_id iv_client = ls_direct-client_id ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_members ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_members[ 1 ]-member_name exp = ls_indirect-role_name ).
  ENDMETHOD.
ENDCLASS.
