CLASS ltc_change_basket DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA mo_basket TYPE REF TO zcl_bd_change_basket.
    DATA ms_item TYPE zcl_bd_change_basket=>ty_item.
    DATA mo_demo TYPE REF TO zcl_bd_demo_provider.
    METHODS setup.
    METHODS duplicate_is_idempotent FOR TESTING.
    METHODS overlapping_names FOR TESTING.
    METHODS different_scope FOR TESTING.
    METHODS invalid_item FOR TESTING.
    METHODS remove_and_restage FOR TESTING.
    METHODS clear_preserves_identity FOR TESTING.
    METHODS multiple_previews FOR TESTING.
    METHODS blocked_holds_all FOR TESTING.
    METHODS missing_source FOR TESTING.
    METHODS empty_basket FOR TESTING.
    METHODS limit FOR TESTING.
    METHODS defensive_copy FOR TESTING.
    METHODS preview RETURNING VALUE(rt_rows) TYPE zcl_bd_change_basket=>ty_rows.
ENDCLASS.
CLASS ltc_change_basket IMPLEMENTATION.
  METHOD setup.
    mo_basket = NEW zcl_bd_change_basket( ).
    mo_demo = NEW zcl_bd_demo_provider( ).
    ms_item = VALUE #( system_id = 'DEV' client_id = '100' old_role = 'DEMO_READER'
      new_role = 'DEMO_NEW' key_date = '20260101' ).
  ENDMETHOD.
  METHOD preview.
    rt_rows = mo_basket->preview( it_roles = mo_demo->zif_bd_inventory~list_roles( )
      it_links = mo_demo->zif_bd_inventory~list_memberships( )
      it_assignments = mo_demo->zif_bd_inventory~list_assignments( ) ).
  ENDMETHOD.
  METHOD duplicate_is_idempotent.
    cl_abap_unit_assert=>assert_equals( act = mo_basket->stage( ms_item ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = mo_basket->stage( ms_item ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lines( mo_basket->entries( ) ) exp = 1 ).
  ENDMETHOD.
  METHOD overlapping_names.
    mo_basket->stage( ms_item ).
    DATA(ls_other) = ms_item.
    ls_other-old_role = 'OTHER'.
    cl_abap_unit_assert=>assert_initial( mo_basket->stage( ls_other ) ).
    ls_other-old_role = 'DEMO_NEW'.
    ls_other-new_role = 'OTHER'.
    cl_abap_unit_assert=>assert_initial( mo_basket->stage( ls_other ) ).
    ls_other = ms_item.
    ls_other-new_role = 'OTHER'.
    cl_abap_unit_assert=>assert_initial( mo_basket->stage( ls_other ) ).
    ls_other = ms_item.
    ls_other-key_date = '20260102'.
    cl_abap_unit_assert=>assert_initial( mo_basket->stage( ls_other ) ).
  ENDMETHOD.
  METHOD different_scope.
    mo_basket->stage( ms_item ).
    ms_item-client_id = '200'.
    cl_abap_unit_assert=>assert_equals( act = mo_basket->stage( ms_item ) exp = 2 ).
  ENDMETHOD.
  METHOD invalid_item.
    ms_item-new_role = '*'.
    cl_abap_unit_assert=>assert_initial( mo_basket->stage( ms_item ) ).
    ms_item-new_role = 'DEMO_READER'.
    cl_abap_unit_assert=>assert_initial( mo_basket->stage( ms_item ) ).
    ms_item-new_role = 'DEMO_NEW'.
    ms_item-key_date = '20260230'.
    cl_abap_unit_assert=>assert_initial( mo_basket->stage( ms_item ) ).
    cl_abap_unit_assert=>assert_initial( mo_basket->entries( ) ).
  ENDMETHOD.
  METHOD remove_and_restage.
    mo_basket->stage( ms_item ).
    cl_abap_unit_assert=>assert_initial( mo_basket->remove( iv_system = 'DEV' iv_client = '200' iv_old = 'DEMO_READER' ) ).
    cl_abap_unit_assert=>assert_equals( act = mo_basket->remove( iv_system = 'DEV' iv_client = '100' iv_old = 'DEMO_READER' ) exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = mo_basket->stage( ms_item ) exp = 2 ).
  ENDMETHOD.
  METHOD clear_preserves_identity.
    mo_basket->stage( ms_item ).
    mo_basket->clear( ).
    cl_abap_unit_assert=>assert_initial( mo_basket->entries( ) ).
    cl_abap_unit_assert=>assert_equals( act = mo_basket->stage( ms_item ) exp = 2 ).
  ENDMETHOD.
  METHOD multiple_previews.
    mo_basket->stage( ms_item ).
    ms_item-client_id = '200'.
    mo_basket->stage( ms_item ).
    DATA(lt_rows) = preview( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ item_id = 1 action = 'COPY_ROLE' ]-client_id exp = '100' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ item_id = 2 action = 'COPY_ROLE' ]-client_id exp = '200' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ item_id = 2 action = 'REVIEW_HISTORY' ]-status exp = 'REVIEW' ).
  ENDMETHOD.
  METHOD blocked_holds_all.
    mo_basket->stage( ms_item ).
    ms_item-system_id = 'QAS'.
    ms_item-new_role = 'DEMO_REVIEW'.
    mo_basket->stage( ms_item ).
    DATA(lt_rows) = preview( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ item_id = 1 ]-status exp = 'HELD' ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ item_id = 2 ]-status exp = 'BLOCKED' ).
    LOOP AT lt_rows INTO DATA(ls_row).
      cl_abap_unit_assert=>assert_equals( act = xsdbool( ls_row-status = 'HELD' OR ls_row-status = 'BLOCKED' ) exp = abap_true ).
    ENDLOOP.
  ENDMETHOD.
  METHOD missing_source.
    ms_item-old_role = 'MISSING'.
    mo_basket->stage( ms_item ).
    DATA(lt_rows) = preview( ).
    cl_abap_unit_assert=>assert_equals( act = lt_rows[ 1 ]-status exp = 'BLOCKED' ).
  ENDMETHOD.
  METHOD empty_basket.
    cl_abap_unit_assert=>assert_initial( preview( ) ).
  ENDMETHOD.
  METHOD limit.
    DO 50 TIMES.
      ms_item-old_role = |DEMO_OLD_{ sy-index }|.
      ms_item-new_role = |DEMO_NEW_{ sy-index }|.
      cl_abap_unit_assert=>assert_not_initial( mo_basket->stage( ms_item ) ).
    ENDDO.
    ms_item-old_role = 'ANOTHER'.
    ms_item-new_role = 'ANOTHER_NEW'.
    cl_abap_unit_assert=>assert_initial( mo_basket->stage( ms_item ) ).
    cl_abap_unit_assert=>assert_equals( act = lines( mo_basket->entries( ) ) exp = 50 ).
  ENDMETHOD.
  METHOD defensive_copy.
    mo_basket->stage( ms_item ).
    DATA(lt_copy) = mo_basket->entries( ).
    CLEAR lt_copy.
    cl_abap_unit_assert=>assert_equals( act = lines( mo_basket->entries( ) ) exp = 1 ).
  ENDMETHOD.
ENDCLASS.
