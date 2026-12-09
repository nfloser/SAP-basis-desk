CLASS zcl_bd_gui_basket DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS show IMPORTING io_container TYPE REF TO cl_gui_container
                           it_roles TYPE zif_bd_types=>ty_roles
                           it_links TYPE zif_bd_types=>ty_memberships
                           it_assignments TYPE zif_bd_types=>ty_assignments
                           iv_date TYPE d
                 RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS stage IMPORTING is_role TYPE zif_bd_types=>ty_role.
    METHODS remove IMPORTING is_role TYPE zif_bd_types=>ty_role.
    METHODS clear.
  PRIVATE SECTION.
    DATA mo_basket TYPE REF TO zcl_bd_change_basket.
    DATA mo_alv TYPE REF TO cl_salv_table.
    DATA mt_rows TYPE zcl_bd_change_basket=>ty_rows.
    DATA mt_roles TYPE zif_bd_types=>ty_roles.
    DATA mt_links TYPE zif_bd_types=>ty_memberships.
    DATA mt_assign TYPE zif_bd_types=>ty_assignments.
    DATA mv_date TYPE d.
    METHODS refresh.
ENDCLASS.
CLASS zcl_bd_gui_basket IMPLEMENTATION.
  METHOD show.
    mo_basket = NEW zcl_bd_change_basket( ).
    mt_roles = it_roles.
    mt_links = it_links.
    mt_assign = it_assignments.
    mv_date = iv_date.
    TRY.
        cl_salv_table=>factory( EXPORTING r_container = io_container
          IMPORTING r_salv_table = mo_alv CHANGING t_table = mt_rows ).
        mo_alv->get_display_settings( )->set_list_header( 'Demo change basket - no execution' ).
        mo_alv->display( ).
        rv_ok = abap_true.
      CATCH cx_root.
        rv_ok = abap_false.
    ENDTRY.
  ENDMETHOD.
  METHOD stage.
    IF mo_basket IS NOT BOUND OR is_role-role_kind <> 'SINGLE'.
      MESSAGE 'Select a single role for simulated migration' TYPE 'S' DISPLAY LIKE 'W'.
      RETURN.
    ENDIF.
    DATA lt_fields TYPE STANDARD TABLE OF sval WITH EMPTY KEY.
    APPEND VALUE #( tabname = 'SVAL' fieldname = 'VALUE' fieldtext = 'New fictional role name'
      field_obl = abap_true ) TO lt_fields.
    DATA lv_return TYPE c LENGTH 1.
    CALL FUNCTION 'POPUP_GET_VALUES'
      EXPORTING popup_title = 'Stage demo role migration' no_value_check = abap_true
      IMPORTING returncode = lv_return
      TABLES fields = lt_fields
      EXCEPTIONS OTHERS = 1.
    IF sy-subrc <> 0 OR lv_return IS NOT INITIAL.
      RETURN.
    ENDIF.
    READ TABLE lt_fields INDEX 1 INTO DATA(ls_field).
    IF sy-subrc <> 0 OR strlen( ls_field-value ) > 30 OR ls_field-value IS INITIAL.
      MESSAGE 'Enter an exact role name of up to 30 characters' TYPE 'S' DISPLAY LIKE 'W'.
      RETURN.
    ENDIF.
    TRANSLATE ls_field-value TO UPPER CASE.
    IF mo_basket->stage( VALUE #( system_id = is_role-system_id client_id = is_role-client_id
      old_role = is_role-role_name new_role = ls_field-value key_date = mv_date ) ) = 0.
      MESSAGE 'Basket entry invalid, overlapping or over limit' TYPE 'S' DISPLAY LIKE 'W'.
      RETURN.
    ENDIF.
    refresh( ).
  ENDMETHOD.
  METHOD remove.
    IF mo_basket IS BOUND.
      IF mo_basket->remove( iv_system = is_role-system_id iv_client = is_role-client_id
                            iv_old = is_role-role_name ) = abap_true.
        refresh( ).
      ENDIF.
    ENDIF.
  ENDMETHOD.
  METHOD clear.
    IF mo_basket IS BOUND.
      mo_basket->clear( ).
      refresh( ).
    ENDIF.
  ENDMETHOD.
  METHOD refresh.
    mt_rows = mo_basket->preview( it_roles = mt_roles it_links = mt_links it_assignments = mt_assign ).
    mo_alv->refresh( ).
  ENDMETHOD.
ENDCLASS.
