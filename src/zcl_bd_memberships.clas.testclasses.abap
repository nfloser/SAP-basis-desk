CLASS ltc_memberships DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS reverse_global FOR TESTING.
    METHODS scope_isolation FOR TESTING.
    METHODS forward_members FOR TESTING.
    METHODS exact_no_match FOR TESTING.
    METHODS dangling_references FOR TESTING.
    METHODS incorrect_kinds FOR TESTING.
    METHODS explicit_client_zero FOR TESTING.
ENDCLASS.

CLASS ltc_memberships IMPLEMENTATION.
  METHOD reverse_global.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_rows) = zcl_bd_memberships=>find(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_links = lo_demo->zif_bd_inventory~list_memberships( )
      iv_role = 'DEMO_READER' iv_reverse = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-system_id exp = 'DEV' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 2 ]-system_id exp = 'QAS' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-parent_status exp = 'OK' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-member_status exp = 'OK' ).
  ENDMETHOD.
  METHOD scope_isolation.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_rows) = zcl_bd_memberships=>find(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_links = lo_demo->zif_bd_inventory~list_memberships( )
      iv_role = 'DEMO_READER' iv_reverse = abap_true
      iv_system = 'QAS' iv_client = '100' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-composite_name exp = 'DEMO_REVIEW' ).
    cl_abap_unit_assert=>assert_initial( zcl_bd_memberships=>find(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_links = lo_demo->zif_bd_inventory~list_memberships( )
      iv_role = 'DEMO_READER' iv_reverse = abap_true
      iv_system = 'DEV' iv_client = '200' ) ).
  ENDMETHOD.
  METHOD forward_members.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_rows) = zcl_bd_memberships=>find(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_links = lo_demo->zif_bd_inventory~list_memberships( )
      iv_role = 'DEMO_TEAM' iv_reverse = abap_false ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-member_name exp = 'DEMO_READER' ).
  ENDMETHOD.
  METHOD exact_no_match.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    cl_abap_unit_assert=>assert_initial( zcl_bd_memberships=>find(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_links = lo_demo->zif_bd_inventory~list_memberships( )
      iv_role = 'DEMO_READ' iv_reverse = abap_true ) ).
    cl_abap_unit_assert=>assert_initial( zcl_bd_memberships=>find(
      it_roles = lo_demo->zif_bd_inventory~list_roles( )
      it_links = VALUE #( ) iv_role = 'DEMO_READER' iv_reverse = abap_true ) ).
  ENDMETHOD.
  METHOD dangling_references.
    DATA(lt_rows) = zcl_bd_memberships=>find(
      it_roles = VALUE #( ( system_id = 'QAS' client_id = '100'
                            role_name = 'DEMO_TEAM' role_kind = 'COMPOSITE' )
                          ( system_id = 'DEV' client_id = '200'
                            role_name = 'DEMO_READER' role_kind = 'SINGLE' ) )
      it_links = VALUE #( ( system_id = 'DEV' client_id = '100'
                            composite_name = 'DEMO_TEAM' member_name = 'DEMO_READER' ) )
      iv_role = 'DEMO_READER' iv_reverse = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-parent_status exp = 'MISSING' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-member_status exp = 'MISSING' ).
  ENDMETHOD.
  METHOD incorrect_kinds.
    DATA(lt_rows) = zcl_bd_memberships=>find(
      it_roles = VALUE #( ( system_id = 'DEV' client_id = '100'
                            role_name = 'DEMO_TEAM' role_kind = 'SINGLE' )
                          ( system_id = 'DEV' client_id = '100'
                            role_name = 'DEMO_READER' role_kind = 'COMPOSITE' ) )
      it_links = VALUE #( ( system_id = 'DEV' client_id = '100'
                            composite_name = 'DEMO_TEAM' member_name = 'DEMO_READER' ) )
      iv_role = 'DEMO_TEAM' iv_reverse = abap_false ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-parent_status exp = 'WRONG_KIND' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-member_status exp = 'WRONG_KIND' ).
  ENDMETHOD.
  METHOD explicit_client_zero.
    DATA(lt_rows) = zcl_bd_memberships=>find(
      it_roles = VALUE #( )
      it_links = VALUE #( ( system_id = 'DEV' client_id = '000'
                            composite_name = 'DEMO_TEAM' member_name = 'DEMO_READER' )
                          ( system_id = 'DEV' client_id = '100'
                            composite_name = 'DEMO_TEAM' member_name = 'DEMO_READER' ) )
      iv_role = 'DEMO_READER' iv_reverse = abap_true iv_system = 'DEV' iv_client = '000' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-client_id exp = '000' ).
  ENDMETHOD.
ENDCLASS.
