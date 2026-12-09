CLASS ltc_landscape DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS deduplicates_clients FOR TESTING.
    METHODS isolates_client_in_system FOR TESTING.
    METHODS keeps_search_scope FOR TESTING.
    METHODS empty_inventory FOR TESTING.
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

  METHOD empty_inventory.
    DATA lt_empty TYPE zif_bd_types=>ty_roles.
    DATA(lt_nodes) = zcl_bd_landscape=>build( lt_empty ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_nodes ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_nodes[ 1 ]-node_key exp = 'ALL' ).
  ENDMETHOD.
ENDCLASS.
