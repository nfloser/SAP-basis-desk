CLASS ltc_role_workspace DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA mo_workspace TYPE REF TO zcl_bd_role_workspace.
    DATA ms_first TYPE zcl_bd_role_workspace=>ty_entry.
    DATA ms_second TYPE zcl_bd_role_workspace=>ty_entry.
    METHODS setup.
    METHODS opens_and_deduplicates FOR TESTING.
    METHODS isolates_client FOR TESTING.
    METHODS rejects_key_collision FOR TESTING.
    METHODS rejects_identity_collision FOR TESTING.
    METHODS invalid_activation FOR TESTING.
    METHODS closes_active FOR TESTING.
    METHODS closes_inactive FOR TESTING.
    METHODS clears_active_only FOR TESTING.
    METHODS limit_preserves_state FOR TESTING.
    METHODS exact_pair FOR TESTING.
    METHODS invalid_entry FOR TESTING.
    METHODS defensive_copy FOR TESTING.
ENDCLASS.

CLASS ltc_role_workspace IMPLEMENTATION.
  METHOD setup.
    mo_workspace = NEW zcl_bd_role_workspace( ).
    ms_first = VALUE #( node_key = 'R:0000000001'
      role = VALUE #( system_id = 'DEV' client_id = '100' role_name = 'DEMO_READER' role_kind = 'SINGLE' ) ).
    ms_second = ms_first.
    ms_second-node_key = 'R:0000000002'.
    ms_second-role-client_id = '200'.
  ENDMETHOD.
  METHOD opens_and_deduplicates.
    cl_abap_unit_assert=>assert_equals( act = mo_workspace->open_role( ms_first ) exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = mo_workspace->open_role( ms_first ) exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = lines( mo_workspace->entries( ) ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = mo_workspace->active_key( ) exp = ms_first-node_key ).
  ENDMETHOD.
  METHOD isolates_client.
    mo_workspace->open_role( ms_first ).
    mo_workspace->open_role( ms_second ).
    cl_abap_unit_assert=>assert_equals( act = lines( mo_workspace->entries( ) ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = mo_workspace->activate( ms_first-node_key ) exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = mo_workspace->active_key( ) exp = ms_first-node_key ).
  ENDMETHOD.
  METHOD rejects_key_collision.
    mo_workspace->open_role( ms_first ).
    ms_second-node_key = ms_first-node_key.
    cl_abap_unit_assert=>assert_initial( mo_workspace->open_role( ms_second ) ).
    cl_abap_unit_assert=>assert_equals( act = lines( mo_workspace->entries( ) ) exp = 1 ).
  ENDMETHOD.
  METHOD rejects_identity_collision.
    mo_workspace->open_role( ms_first ).
    ms_second-role = ms_first-role.
    cl_abap_unit_assert=>assert_initial( mo_workspace->open_role( ms_second ) ).
  ENDMETHOD.
  METHOD invalid_activation.
    mo_workspace->open_role( ms_first ).
    cl_abap_unit_assert=>assert_initial( mo_workspace->activate( ms_second-node_key ) ).
    cl_abap_unit_assert=>assert_equals( act = mo_workspace->active_key( ) exp = ms_first-node_key ).
  ENDMETHOD.
  METHOD closes_active.
    mo_workspace->open_role( ms_first ).
    mo_workspace->open_role( ms_second ).
    cl_abap_unit_assert=>assert_equals( act = mo_workspace->close_role( ms_second-node_key ) exp = abap_true ).
    cl_abap_unit_assert=>assert_initial( mo_workspace->active_key( ) ).
    cl_abap_unit_assert=>assert_equals( act = lines( mo_workspace->entries( ) ) exp = 1 ).
    cl_abap_unit_assert=>assert_initial( mo_workspace->close_role( ms_second-node_key ) ).
  ENDMETHOD.
  METHOD closes_inactive.
    mo_workspace->open_role( ms_first ).
    mo_workspace->open_role( ms_second ).
    mo_workspace->close_role( ms_first-node_key ).
    cl_abap_unit_assert=>assert_equals( act = mo_workspace->active_key( ) exp = ms_second-node_key ).
  ENDMETHOD.
  METHOD clears_active_only.
    mo_workspace->open_role( ms_first ).
    mo_workspace->clear_active( ).
    cl_abap_unit_assert=>assert_initial( mo_workspace->active_key( ) ).
    cl_abap_unit_assert=>assert_equals( act = lines( mo_workspace->entries( ) ) exp = 1 ).
  ENDMETHOD.
  METHOD limit_preserves_state.
    DATA ls_entry TYPE zcl_bd_role_workspace=>ty_entry.
    DO 5 TIMES.
      ls_entry = ms_first.
      ls_entry-node_key = |R:{ sy-index }|.
      ls_entry-role-role_name = |DEMO_{ sy-index }|.
      cl_abap_unit_assert=>assert_equals( act = mo_workspace->open_role( ls_entry ) exp = abap_true ).
    ENDDO.
    cl_abap_unit_assert=>assert_initial( mo_workspace->open_role( ms_first ) ).
    cl_abap_unit_assert=>assert_equals( act = lines( mo_workspace->entries( ) ) exp = 5 ).
    cl_abap_unit_assert=>assert_equals( act = mo_workspace->active_key( ) exp = ls_entry-node_key ).
  ENDMETHOD.
  METHOD exact_pair.
    mo_workspace->open_role( ms_first ).
    cl_abap_unit_assert=>assert_initial( mo_workspace->pair( ) ).
    mo_workspace->open_role( ms_second ).
    DATA(lt_pair) = mo_workspace->pair( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_pair ) exp = 2 ).
    cl_abap_unit_assert=>assert_equals( act = lt_pair[ 1 ] exp = ms_first ).
    cl_abap_unit_assert=>assert_equals( act = lt_pair[ 2 ] exp = ms_second ).
    DATA(ls_third) = ms_second.
    ls_third-node_key = 'R:0000000003'.
    ls_third-role-system_id = 'QAS'.
    mo_workspace->open_role( ls_third ).
    cl_abap_unit_assert=>assert_initial( mo_workspace->pair( ) ).
  ENDMETHOD.
  METHOD invalid_entry.
    CLEAR ms_first-role-role_name.
    cl_abap_unit_assert=>assert_initial( mo_workspace->open_role( ms_first ) ).
    cl_abap_unit_assert=>assert_initial( mo_workspace->entries( ) ).
  ENDMETHOD.
  METHOD defensive_copy.
    mo_workspace->open_role( ms_first ).
    DATA(lt_entries) = mo_workspace->entries( ).
    CLEAR lt_entries.
    cl_abap_unit_assert=>assert_equals( act = lines( mo_workspace->entries( ) ) exp = 1 ).
  ENDMETHOD.
ENDCLASS.
