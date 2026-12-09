CLASS zcl_bd_role_compare DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_row,
             role_name TYPE zif_bd_types=>ty_role-role_name,
             left_kind TYPE zif_bd_types=>ty_role-role_kind,
             right_kind TYPE zif_bd_types=>ty_role-role_kind,
             status TYPE c LENGTH 10,
           END OF ty_row,
           ty_rows TYPE SORTED TABLE OF ty_row WITH UNIQUE KEY role_name.
    CLASS-METHODS compare IMPORTING it_left TYPE zif_bd_types=>ty_roles it_right TYPE zif_bd_types=>ty_roles
                          RETURNING VALUE(rt_rows) TYPE ty_rows.
ENDCLASS.

CLASS zcl_bd_role_compare IMPLEMENTATION.
  METHOD compare.
    LOOP AT it_left INTO DATA(ls_left).
      INSERT VALUE #( role_name = ls_left-role_name left_kind = ls_left-role_kind
                      status = 'LEFT ONLY' ) INTO TABLE rt_rows.
    ENDLOOP.
    LOOP AT it_right INTO DATA(ls_right).
      READ TABLE rt_rows ASSIGNING FIELD-SYMBOL(<ls_row>)
        WITH TABLE KEY role_name = ls_right-role_name.
      IF sy-subrc <> 0.
        INSERT VALUE #( role_name = ls_right-role_name right_kind = ls_right-role_kind
                        status = 'RIGHT ONLY' ) INTO TABLE rt_rows.
        CONTINUE.
      ENDIF.
      <ls_row>-right_kind = ls_right-role_kind.
      IF <ls_row>-left_kind = <ls_row>-right_kind.
        <ls_row>-status = 'MATCH'.
      ELSE.
        <ls_row>-status = 'DIFFERENT'.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
