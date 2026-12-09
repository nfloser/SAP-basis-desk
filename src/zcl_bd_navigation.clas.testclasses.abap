CLASS ltc_navigation DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    DATA mo_nav TYPE REF TO zcl_bd_navigation.
    METHODS setup.
    METHODS back_forward FOR TESTING.
    METHODS duplicate_visit FOR TESTING.
    METHODS branch_truncation FOR TESTING.
    METHODS refused_move FOR TESTING.
    METHODS unknown_node FOR TESTING.
    METHODS bounded_history FOR TESTING.
    METHODS favorite_toggle FOR TESTING.
    METHODS favorite_role_only FOR TESTING.
    METHODS favorite_limit FOR TESTING.
    METHODS favorites_copy FOR TESTING.
ENDCLASS.
CLASS ltc_navigation IMPLEMENTATION.
  METHOD setup.
    mo_nav = NEW zcl_bd_navigation(
      it_nodes = VALUE #( ( 'ALL' ) ( 'S:DEV' ) ( 'C:DEV/100' ) ( 'R:1' ) ( 'R:2' ) )
      it_roles = VALUE #( ( 'R:1' ) ( 'R:2' ) ( 'R:UNKNOWN' ) ) ).
    mo_nav->record( 'ALL' ).
  ENDMETHOD.
  METHOD back_forward.
    mo_nav->record( 'R:1' ).
    mo_nav->record( 'R:2' ).
    cl_abap_unit_assert=>assert_equals( act = mo_nav->candidate( -1 ) exp = 'R:1' ).
    cl_abap_unit_assert=>assert_equals( act = mo_nav->move( iv_delta = -1 iv_key = 'R:1' ) exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = mo_nav->candidate( 1 ) exp = 'R:2' ).
    cl_abap_unit_assert=>assert_equals( act = mo_nav->move( iv_delta = 1 iv_key = 'R:2' ) exp = abap_true ).
    cl_abap_unit_assert=>assert_equals( act = mo_nav->current( ) exp = 'R:2' ).
  ENDMETHOD.
  METHOD duplicate_visit.
    mo_nav->record( 'R:1' ).
    mo_nav->record( 'R:1' ).
    cl_abap_unit_assert=>assert_equals( act = mo_nav->candidate( -1 ) exp = 'ALL' ).
  ENDMETHOD.
  METHOD branch_truncation.
    mo_nav->record( 'R:1' ).
    mo_nav->record( 'R:2' ).
    mo_nav->move( iv_delta = -1 iv_key = 'R:1' ).
    mo_nav->record( 'S:DEV' ).
    cl_abap_unit_assert=>assert_initial( mo_nav->candidate( 1 ) ).
    cl_abap_unit_assert=>assert_equals( act = mo_nav->candidate( -1 ) exp = 'R:1' ).
  ENDMETHOD.
  METHOD refused_move.
    mo_nav->record( 'R:1' ).
    cl_abap_unit_assert=>assert_initial( mo_nav->move( iv_delta = -1 iv_key = 'R:2' ) ).
    cl_abap_unit_assert=>assert_initial( mo_nav->move( iv_delta = 0 iv_key = 'R:1' ) ).
    cl_abap_unit_assert=>assert_equals( act = mo_nav->current( ) exp = 'R:1' ).
  ENDMETHOD.
  METHOD unknown_node.
    cl_abap_unit_assert=>assert_initial( mo_nav->record( 'R:UNKNOWN' ) ).
    cl_abap_unit_assert=>assert_equals( act = mo_nav->current( ) exp = 'ALL' ).
    cl_abap_unit_assert=>assert_initial( mo_nav->candidate( -1 ) ).
  ENDMETHOD.
  METHOD bounded_history.
    DO 120 TIMES.
      mo_nav->record( 'R:1' ).
      mo_nav->record( 'R:2' ).
    ENDDO.
    DATA lv_count TYPE i.
    DO 120 TIMES.
      DATA(lv_key) = mo_nav->candidate( -1 ).
      IF lv_key IS INITIAL.
        EXIT.
      ENDIF.
      mo_nav->move( iv_delta = -1 iv_key = lv_key ).
      lv_count = lv_count + 1.
    ENDDO.
    cl_abap_unit_assert=>assert_equals( act = lv_count exp = 99 ).
  ENDMETHOD.
  METHOD favorite_toggle.
    cl_abap_unit_assert=>assert_equals( act = mo_nav->toggle_favorite( 'R:1' ) exp = abap_true ).
    mo_nav->toggle_favorite( 'R:2' ).
    mo_nav->toggle_favorite( 'R:1' ).
    DATA(lt_keys) = mo_nav->favorites( ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_keys ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_keys[ 1 ] exp = 'R:2' ).
  ENDMETHOD.
  METHOD favorite_role_only.
    cl_abap_unit_assert=>assert_initial( mo_nav->toggle_favorite( 'ALL' ) ).
    cl_abap_unit_assert=>assert_initial( mo_nav->toggle_favorite( 'R:UNKNOWN' ) ).
    cl_abap_unit_assert=>assert_initial( mo_nav->favorites( ) ).
  ENDMETHOD.
  METHOD favorite_limit.
    DATA lt_keys TYPE zcl_bd_navigation=>ty_keys.
    DO 11 TIMES.
      APPEND CONV #( |R:{ sy-index }| ) TO lt_keys.
    ENDDO.
    DATA(lo_nav) = NEW zcl_bd_navigation( it_nodes = lt_keys it_roles = lt_keys ).
    LOOP AT lt_keys INTO DATA(lv_key).
      DATA(lv_index) = sy-tabix.
      DATA(lv_ok) = lo_nav->toggle_favorite( lv_key ).
      cl_abap_unit_assert=>assert_equals( act = lv_ok exp = xsdbool( lv_index <= 10 ) ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( act = lines( lo_nav->favorites( ) ) exp = 10 ).
  ENDMETHOD.
  METHOD favorites_copy.
    mo_nav->toggle_favorite( 'R:1' ).
    DATA(lt_keys) = mo_nav->favorites( ).
    CLEAR lt_keys.
    cl_abap_unit_assert=>assert_equals( act = lines( mo_nav->favorites( ) ) exp = 1 ).
  ENDMETHOD.
ENDCLASS.
