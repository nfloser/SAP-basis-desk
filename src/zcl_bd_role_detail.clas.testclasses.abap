CLASS ltc_role_detail DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA mt_roles TYPE zif_bd_types=>ty_roles.
    DATA mt_links TYPE zif_bd_types=>ty_memberships.
    DATA mt_assign TYPE zif_bd_types=>ty_assignments.
    METHODS setup.
    METHODS scoped_reader FOR TESTING.
    METHODS scoped_composite FOR TESTING.
    METHODS expired_other_client FOR TESTING.
    METHODS invalid_date FOR TESTING.
    METHODS unknown_role FOR TESTING.
    METHODS ambiguous_role FOR TESTING.
    METHODS missing_relationship FOR TESTING.
    METHODS pair_scope FOR TESTING.
    METHODS pair_duplicate FOR TESTING.
    METHODS pair_invalid_second FOR TESTING.
    METHODS pair_wrong_count FOR TESTING.
    METHODS detail IMPORTING iv_system TYPE zif_bd_types=>ty_role-system_id
                             iv_client TYPE zif_bd_types=>ty_role-client_id
                             iv_role TYPE zif_bd_types=>ty_role-role_name
                   RETURNING VALUE(rt_rows) TYPE zcl_bd_role_detail=>ty_rows.
ENDCLASS.

CLASS ltc_role_detail IMPLEMENTATION.
  METHOD setup.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    mt_roles = lo_demo->zif_bd_inventory~list_roles( ).
    mt_links = lo_demo->zif_bd_inventory~list_memberships( ).
    mt_assign = lo_demo->zif_bd_inventory~list_assignments( ).
  ENDMETHOD.
  METHOD detail.
    DATA(ls_role) = mt_roles[ system_id = iv_system client_id = iv_client role_name = iv_role ].
    rt_rows = zcl_bd_role_detail=>build( is_role = ls_role it_roles = mt_roles
      it_links = mt_links it_assignments = mt_assign iv_date = '20260101' ).
  ENDMETHOD.
  METHOD scoped_reader.
    DATA(lt_rows) = detail( iv_system = 'DEV' iv_client = '100' iv_role = 'DEMO_READER' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 4 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ category = 'WHERE_USED' ]-related_role exp = 'DEMO_TEAM' ).
    LOOP AT lt_rows INTO DATA(ls_row).
      cl_abap_unit_assert=>assert_equals( act = ls_row-system_id exp = 'DEV' ).
      cl_abap_unit_assert=>assert_equals( act = ls_row-client_id exp = '100' ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ user_name = 'DEMO_USER02' ]-origin exp = 'COMPOSITE' ).
  ENDMETHOD.
  METHOD scoped_composite.
    DATA(lt_rows) = detail( iv_system = 'QAS' iv_client = '100' iv_role = 'DEMO_REVIEW' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ category = 'MEMBER' ]-related_role exp = 'DEMO_READER' ).
  ENDMETHOD.
  METHOD expired_other_client.
    DATA(lt_rows) = detail( iv_system = 'DEV' iv_client = '200' iv_role = 'DEMO_READER' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ category = 'ASSIGNMENT' ]-status exp = 'EXPIRED' ).
  ENDMETHOD.
  METHOD invalid_date.
    cl_abap_unit_assert=>assert_initial( zcl_bd_role_detail=>build(
      is_role = mt_roles[ 1 ] it_roles = mt_roles it_links = mt_links
      it_assignments = mt_assign iv_date = '20260230' ) ).
  ENDMETHOD.
  METHOD unknown_role.
    DATA(ls_role) = mt_roles[ 1 ].
    ls_role-role_name = 'UNKNOWN'.
    cl_abap_unit_assert=>assert_initial( zcl_bd_role_detail=>build(
      is_role = ls_role it_roles = mt_roles it_links = mt_links
      it_assignments = mt_assign iv_date = '20260101' ) ).
  ENDMETHOD.
  METHOD ambiguous_role.
    DATA(ls_role) = mt_roles[ 1 ].
    APPEND ls_role TO mt_roles.
    cl_abap_unit_assert=>assert_initial( detail( iv_system = ls_role-system_id
      iv_client = ls_role-client_id iv_role = ls_role-role_name ) ).
  ENDMETHOD.
  METHOD pair_scope.
    DATA(lt_rows) = zcl_bd_role_detail=>build_pair(
      it_selected = VALUE #( ( mt_roles[ system_id = 'DEV' client_id = '100' role_name = 'DEMO_READER' ] )
                             ( mt_roles[ system_id = 'DEV' client_id = '200' role_name = 'DEMO_READER' ] ) )
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign iv_date = '20260101' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_rows ) exp = 6 ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-client_id exp = '100' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 5 ]-client_id exp = '200' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 6 ]-status exp = 'EXPIRED' ).
  ENDMETHOD.
  METHOD pair_duplicate.
    DATA(ls_role) = mt_roles[ 1 ].
    cl_abap_unit_assert=>assert_initial( zcl_bd_role_detail=>build_pair(
      it_selected = VALUE #( ( ls_role ) ( ls_role ) )
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign iv_date = '20260101' ) ).
  ENDMETHOD.
  METHOD pair_invalid_second.
    DATA(ls_role) = mt_roles[ 1 ].
    ls_role-role_name = 'UNKNOWN'.
    cl_abap_unit_assert=>assert_initial( zcl_bd_role_detail=>build_pair(
      it_selected = VALUE #( ( mt_roles[ 1 ] ) ( ls_role ) )
      it_roles = mt_roles it_links = mt_links it_assignments = mt_assign iv_date = '20260101' ) ).
  ENDMETHOD.
  METHOD pair_wrong_count.
    cl_abap_unit_assert=>assert_initial( zcl_bd_role_detail=>build_pair(
      it_selected = mt_roles it_roles = mt_roles it_links = mt_links
      it_assignments = mt_assign iv_date = '20260101' ) ).
  ENDMETHOD.
  METHOD missing_relationship.
    INSERT VALUE #( system_id = 'DEV' client_id = '100'
      composite_name = 'DEMO_MISSING' member_name = 'DEMO_READER' ) INTO TABLE mt_links.
    DATA(lt_rows) = detail( iv_system = 'DEV' iv_client = '100' iv_role = 'DEMO_READER' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ related_role = 'DEMO_MISSING' ]-status exp = 'MISSING' ).
  ENDMETHOD.
ENDCLASS.
