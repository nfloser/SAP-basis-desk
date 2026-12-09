CLASS ltc_drop_selection DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA mo_drop TYPE REF TO zcl_bd_drop_selection.
    DATA ms_single TYPE zcl_bd_role_workspace=>ty_entry.
    DATA ms_other TYPE zcl_bd_role_workspace=>ty_entry.
    DATA ms_composite TYPE zcl_bd_role_workspace=>ty_entry.
    METHODS setup.
    METHODS valid_drop FOR TESTING.
    METHODS wrong_target FOR TESTING.
    METHODS composite_refused FOR TESTING.
    METHODS unknown_source FOR TESTING.
    METHODS wrong_scope_payload FOR TESTING.
    METHODS duplicate_key FOR TESTING.
    METHODS duplicate_identity FOR TESTING.
    METHODS replace_pending FOR TESTING.
    METHODS invalid_preserves_pending FOR TESTING.
    METHODS clear_pending FOR TESTING.
ENDCLASS.
CLASS ltc_drop_selection IMPLEMENTATION.
  METHOD setup.
    ms_single = VALUE #( node_key = 'R:1'
      role = VALUE #( system_id = 'DEV' client_id = '100' role_name = 'DEMO_READER' role_kind = 'SINGLE' ) ).
    ms_other = ms_single.
    ms_other-node_key = 'R:2'.
    ms_other-role-client_id = '200'.
    ms_composite = VALUE #( node_key = 'R:3'
      role = VALUE #( system_id = 'DEV' client_id = '100' role_name = 'DEMO_TEAM' role_kind = 'COMPOSITE' ) ).
    mo_drop = NEW zcl_bd_drop_selection( VALUE #( ( ms_single ) ( ms_other ) ( ms_composite ) ) ).
  ENDMETHOD.
  METHOD valid_drop.
    cl_abap_unit_assert=>assert_equals( act = mo_drop->source( 'R:1' ) exp = ms_single ).
    cl_abap_unit_assert=>assert_equals( act = mo_drop->accept( iv_target = 'BASKET' is_entry = ms_single ) exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = mo_drop->pending( ) exp = ms_single ).
    cl_abap_unit_assert=>assert_equals( act = mo_drop->take( ) exp = ms_single ).
    cl_abap_unit_assert=>assert_initial( mo_drop->pending( ) ).
  ENDMETHOD.
  METHOD wrong_target.
    cl_abap_unit_assert=>assert_initial( mo_drop->accept( iv_target = 'R:2' is_entry = ms_single ) ).
    cl_abap_unit_assert=>assert_initial( mo_drop->pending( ) ).
  ENDMETHOD.
  METHOD composite_refused.
    cl_abap_unit_assert=>assert_initial( mo_drop->source( 'R:3' ) ).
    cl_abap_unit_assert=>assert_initial( mo_drop->accept( iv_target = 'BASKET' is_entry = ms_composite ) ).
  ENDMETHOD.
  METHOD unknown_source.
    cl_abap_unit_assert=>assert_initial( mo_drop->source( 'R:UNKNOWN' ) ).
  ENDMETHOD.
  METHOD wrong_scope_payload.
    ms_single-role-client_id = '999'.
    cl_abap_unit_assert=>assert_initial( mo_drop->accept( iv_target = 'BASKET' is_entry = ms_single ) ).
  ENDMETHOD.
  METHOD duplicate_key.
    ms_other-node_key = ms_single-node_key.
    mo_drop = NEW zcl_bd_drop_selection( VALUE #( ( ms_single ) ( ms_other ) ) ).
    cl_abap_unit_assert=>assert_initial( mo_drop->source( 'R:1' ) ).
  ENDMETHOD.
  METHOD duplicate_identity.
    ms_other-role = ms_single-role.
    mo_drop = NEW zcl_bd_drop_selection( VALUE #( ( ms_single ) ( ms_other ) ) ).
    cl_abap_unit_assert=>assert_initial( mo_drop->source( 'R:1' ) ).
  ENDMETHOD.
  METHOD replace_pending.
    mo_drop->accept( iv_target = 'BASKET' is_entry = ms_single ).
    mo_drop->accept( iv_target = 'BASKET' is_entry = ms_other ).
    cl_abap_unit_assert=>assert_equals( act = mo_drop->pending( ) exp = ms_other ).
  ENDMETHOD.
  METHOD invalid_preserves_pending.
    mo_drop->accept( iv_target = 'BASKET' is_entry = ms_single ).
    mo_drop->accept( iv_target = 'R:1' is_entry = ms_other ).
    cl_abap_unit_assert=>assert_equals( act = mo_drop->pending( ) exp = ms_single ).
  ENDMETHOD.
  METHOD clear_pending.
    mo_drop->accept( iv_target = 'BASKET' is_entry = ms_single ).
    mo_drop->clear( ).
    cl_abap_unit_assert=>assert_initial( mo_drop->take( ) ).
  ENDMETHOD.
ENDCLASS.
