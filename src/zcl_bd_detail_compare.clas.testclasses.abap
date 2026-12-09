CLASS ltc_detail_compare DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA mt_roles TYPE zif_bd_types=>ty_roles.
    DATA mt_links TYPE zif_bd_types=>ty_memberships.
    DATA mt_assign TYPE zif_bd_types=>ty_assignments.
    DATA mt_selected TYPE zif_bd_types=>ty_roles.
    METHODS setup.
    METHODS matching_kind FOR TESTING.
    METHODS one_sided_links FOR TESTING.
    METHODS different_intervals FOR TESTING.
    METHODS matching_assignment FOR TESTING.
    METHODS different_kind FOR TESTING.
    METHODS different_link_status FOR TESTING.
    METHODS duplicate_selection FOR TESTING.
    METHODS missing_second FOR TESTING.
    METHODS compare RETURNING VALUE(rt_rows) TYPE zcl_bd_role_detail=>ty_rows.
ENDCLASS.
CLASS ltc_detail_compare IMPLEMENTATION.
  METHOD setup.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    mt_roles = lo_demo->zif_bd_inventory~list_roles( ).
    mt_links = lo_demo->zif_bd_inventory~list_memberships( ).
    mt_assign = lo_demo->zif_bd_inventory~list_assignments( ).
    mt_selected = VALUE #( ( mt_roles[ system_id = 'DEV' client_id = '100' role_name = 'DEMO_READER' ] )
                           ( mt_roles[ system_id = 'DEV' client_id = '200' role_name = 'DEMO_READER' ] ) ).
  ENDMETHOD.
  METHOD compare.
    rt_rows = zcl_bd_detail_compare=>compare( it_selected = mt_selected it_roles = mt_roles
      it_links = mt_links it_assignments = mt_assign iv_date = '20260101' ).
  ENDMETHOD.
  METHOD matching_kind.
    DATA(lt_rows) = compare( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ compare_side = 'LEFT' category = 'ROLE' ]-difference exp = 'MATCH' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ compare_side = 'RIGHT' category = 'ROLE' ]-client_id exp = '200' ).
  ENDMETHOD.
  METHOD one_sided_links.
    DATA(lt_rows) = compare( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ category = 'WHERE_USED' ]-difference exp = 'LEFT_ONLY' ).
  ENDMETHOD.
  METHOD different_intervals.
    DATA(lt_rows) = compare( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ compare_side = 'LEFT' user_name = 'DEMO_USER01' ]-difference exp = 'LEFT_ONLY' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ compare_side = 'RIGHT' user_name = 'DEMO_USER01' ]-difference exp = 'RIGHT_ONLY' ).
  ENDMETHOD.
  METHOD matching_assignment.
    mt_selected[ 2 ] = mt_roles[ system_id = 'QAS' client_id = '100' role_name = 'DEMO_READER' ].
    DATA(lt_rows) = compare( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ compare_side = 'LEFT' user_name = 'DEMO_USER01' ]-difference exp = 'MATCH' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ compare_side = 'RIGHT' user_name = 'DEMO_USER01' ]-difference exp = 'MATCH' ).
  ENDMETHOD.
  METHOD different_kind.
    mt_selected[ 2 ] = mt_roles[ system_id = 'DEV' client_id = '100' role_name = 'DEMO_TEAM' ].
    DATA(lt_rows) = compare( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ compare_side = 'LEFT' category = 'ROLE' ]-difference exp = 'DIFFERENT' ).
  ENDMETHOD.
  METHOD different_link_status.
    INSERT VALUE #( system_id = 'DEV' client_id = '200' composite_name = 'DEMO_TEAM'
      member_name = 'DEMO_READER' ) INTO TABLE mt_links.
    DATA(lt_rows) = compare( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ compare_side = 'LEFT' category = 'WHERE_USED' ]-difference exp = 'DIFFERENT' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ compare_side = 'RIGHT' category = 'WHERE_USED' ]-status exp = 'MISSING' ).
  ENDMETHOD.
  METHOD duplicate_selection.
    mt_selected[ 2 ] = mt_selected[ 1 ].
    cl_abap_unit_assert=>assert_initial( compare( ) ).
  ENDMETHOD.
  METHOD missing_second.
    mt_selected[ 2 ]-role_name = 'DEMO_UNKNOWN'.
    cl_abap_unit_assert=>assert_initial( compare( ) ).
  ENDMETHOD.
ENDCLASS.
