CLASS ltc_landscape DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS deduplicates_clients FOR TESTING.
    METHODS isolates_client_in_system FOR TESTING.
    METHODS keeps_search_scope FOR TESTING.
    METHODS empty_inventory FOR TESTING.
    METHODS role_leaves FOR TESTING.
    METHODS role_keys_stable FOR TESTING.
    METHODS duplicate_identity FOR TESTING.
    METHODS filtered_role_leaves FOR TESTING.
    METHODS malformed_scope FOR TESTING.
    METHODS malformed_role FOR TESTING.
    METHODS unknown_kind FOR TESTING.
    METHODS zero_client FOR TESTING.
ENDCLASS.

CLASS ltc_landscape IMPLEMENTATION.
  METHOD deduplicates_clients.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_nodes) = zcl_bd_landscape=>build( lo_demo->zif_bd_inventory~list_roles( ) ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_nodes ) exp = 6 ).
    cl_abap_unit_assert=>assert_equals(
      act = lt_nodes[ node_key = 'C:QAS/100' ]-relatkey exp = 'S:QAS' ).
  ENDMETHOD.

  METHOD isolates_client_in_system.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_roles) = zcl_bd_landscape=>scope(
      it_roles = lo_demo->zif_bd_inventory~list_roles( ) iv_node = 'C:QAS/100' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_roles ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_roles[ 1 ]-system_id exp = 'QAS' ).
  ENDMETHOD.

  METHOD keeps_search_scope.
    DATA(lo_search) = NEW zcl_bd_role_search( NEW zcl_bd_demo_provider( ) ).
    DATA(lt_filtered) = lo_search->find( iv_role = 'DEMO_TEAM' ).
    cl_abap_unit_assert=>assert_equals(
      act = zcl_bd_landscape=>scope( it_roles = lt_filtered iv_node = 'ALL' )
      exp = lt_filtered ).
    cl_abap_unit_assert=>assert_initial(
      zcl_bd_landscape=>scope( it_roles = lt_filtered iv_node = 'C:QAS/100' ) ).
  ENDMETHOD.

  METHOD role_leaves.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA lt_nodes TYPE zcl_bd_landscape=>ty_nodes.
    DATA lt_map TYPE zcl_bd_landscape=>ty_role_nodes.
    DATA lv_valid TYPE abap_bool.
    zcl_bd_landscape=>role_nodes( EXPORTING it_roles = lo_demo->zif_bd_inventory~list_roles( )
      IMPORTING et_nodes = lt_nodes et_role_nodes = lt_map ev_valid = lv_valid ).
    cl_abap_unit_assert=>assert_equals( act = lv_valid exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_nodes ) exp = 11 ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_map ) exp = 5 ).
    LOOP AT lt_map INTO DATA(ls_map).
      DATA(lv_parent) = CONV zcl_bd_landscape=>ty_key( |C:{ ls_map-role-system_id }/{ ls_map-role-client_id }| ).
      cl_abap_unit_assert=>assert_equals(
        act = lt_nodes[ node_key = ls_map-node_key ]-relatkey exp = lv_parent ).
    ENDLOOP.
  ENDMETHOD.

  METHOD role_keys_stable.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_roles) = lo_demo->zif_bd_inventory~list_roles( ).
    DATA lt_first TYPE zcl_bd_landscape=>ty_role_nodes.
    DATA lt_second TYPE zcl_bd_landscape=>ty_role_nodes.
    zcl_bd_landscape=>role_nodes( EXPORTING it_roles = lt_roles IMPORTING et_role_nodes = lt_first ).
    SORT lt_roles BY system_id DESCENDING client_id DESCENDING role_name DESCENDING.
    zcl_bd_landscape=>role_nodes( EXPORTING it_roles = lt_roles IMPORTING et_role_nodes = lt_second ).
    cl_abap_unit_assert=>assert_equals( act = lt_first exp = lt_second ).
  ENDMETHOD.

  METHOD duplicate_identity.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_roles) = lo_demo->zif_bd_inventory~list_roles( ).
    DATA(ls_role) = lt_roles[ 1 ].
    APPEND ls_role TO lt_roles.
    DATA lt_map TYPE zcl_bd_landscape=>ty_role_nodes.
    DATA lv_valid TYPE abap_bool.
    zcl_bd_landscape=>role_nodes( EXPORTING it_roles = lt_roles
      IMPORTING et_role_nodes = lt_map ev_valid = lv_valid ).
    cl_abap_unit_assert=>assert_initial( lv_valid ).
    cl_abap_unit_assert=>assert_initial( lt_map ).
  ENDMETHOD.

  METHOD filtered_role_leaves.
    DATA(lo_search) = NEW zcl_bd_role_search( NEW zcl_bd_demo_provider( ) ).
    DATA(lt_roles) = lo_search->find( iv_role = 'DEMO_TEAM' ).
    DATA lt_map TYPE zcl_bd_landscape=>ty_role_nodes.
    DATA lt_nodes TYPE zcl_bd_landscape=>ty_nodes.
    zcl_bd_landscape=>role_nodes( EXPORTING it_roles = lt_roles
      IMPORTING et_role_nodes = lt_map et_nodes = lt_nodes ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_map ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_nodes ) exp = 4 ).
  ENDMETHOD.

  METHOD malformed_scope.
    DATA lt_nodes TYPE zcl_bd_landscape=>ty_nodes.
    DATA lt_map TYPE zcl_bd_landscape=>ty_role_nodes.
    DATA lv_valid TYPE abap_bool.
    zcl_bd_landscape=>role_nodes(
      EXPORTING it_roles = VALUE #( ( system_id = 'D/V' client_id = '100'
        role_name = 'DEMO_READER' role_kind = 'SINGLE' ) )
      IMPORTING et_nodes = lt_nodes et_role_nodes = lt_map ev_valid = lv_valid ).
    cl_abap_unit_assert=>assert_initial( lv_valid ).
    cl_abap_unit_assert=>assert_initial( lt_nodes ).
    cl_abap_unit_assert=>assert_initial( lt_map ).
  ENDMETHOD.
  METHOD malformed_role.
    DATA lv_valid TYPE abap_bool.
    zcl_bd_landscape=>role_nodes(
      EXPORTING it_roles = VALUE #( ( system_id = 'DEV' client_id = '100'
        role_name = 'DEMO*' role_kind = 'SINGLE' ) )
      IMPORTING ev_valid = lv_valid ).
    cl_abap_unit_assert=>assert_initial( lv_valid ).
  ENDMETHOD.
  METHOD unknown_kind.
    DATA lv_valid TYPE abap_bool.
    zcl_bd_landscape=>role_nodes(
      EXPORTING it_roles = VALUE #( ( system_id = 'DEV' client_id = '100'
        role_name = 'DEMO_READER' role_kind = 'UNKNOWN' ) )
      IMPORTING ev_valid = lv_valid ).
    cl_abap_unit_assert=>assert_initial( lv_valid ).
  ENDMETHOD.
  METHOD zero_client.
    DATA lt_nodes TYPE zcl_bd_landscape=>ty_nodes.
    DATA lt_map TYPE zcl_bd_landscape=>ty_role_nodes.
    DATA lv_valid TYPE abap_bool.
    zcl_bd_landscape=>role_nodes(
      EXPORTING it_roles = VALUE #( ( system_id = 'DEV' client_id = '000'
        role_name = 'DEMO_READER' role_kind = 'SINGLE' ) )
      IMPORTING et_nodes = lt_nodes et_role_nodes = lt_map ev_valid = lv_valid ).
    cl_abap_unit_assert=>assert_equals( act = lv_valid exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = lt_nodes[ 4 ]-relatkey exp = 'C:DEV/000' ).
    cl_abap_unit_assert=>assert_equals( act = lt_map[ 1 ]-role-client_id exp = '000' ).
  ENDMETHOD.
  METHOD empty_inventory.
    DATA lt_empty TYPE zif_bd_types=>ty_roles.
    DATA(lt_nodes) = zcl_bd_landscape=>build( lt_empty ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_nodes ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_nodes[ 1 ]-node_key exp = 'ALL' ).
  ENDMETHOD.
ENDCLASS.
