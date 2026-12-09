CLASS zcl_bd_role_workspace DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    CONSTANTS c_limit TYPE i VALUE 5.
    TYPES ty_key TYPE c LENGTH 12.
    TYPES: BEGIN OF ty_entry,
             node_key TYPE ty_key,
             role TYPE zif_bd_types=>ty_role,
           END OF ty_entry,
           ty_entries TYPE STANDARD TABLE OF ty_entry WITH EMPTY KEY.
    METHODS open_role IMPORTING is_entry TYPE ty_entry
                       RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS activate IMPORTING iv_key TYPE ty_key
                     RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS close_role IMPORTING iv_key TYPE ty_key
                        RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS clear_active.
    METHODS active_key RETURNING VALUE(rv_key) TYPE ty_key.
    METHODS entries RETURNING VALUE(rt_entries) TYPE ty_entries.
    METHODS pair RETURNING VALUE(rt_entries) TYPE ty_entries.
  PRIVATE SECTION.
    DATA mt_entries TYPE ty_entries.
    DATA mv_active TYPE ty_key.
ENDCLASS.

CLASS zcl_bd_role_workspace IMPLEMENTATION.
  METHOD open_role.
    IF is_entry-node_key NP 'R:*' OR is_entry-role-system_id IS INITIAL
       OR is_entry-role-role_name IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT mt_entries INTO DATA(ls_entry).
      IF ls_entry-node_key = is_entry-node_key.
        IF ls_entry-role = is_entry-role.
          mv_active = is_entry-node_key.
          rv_ok = abap_true.
        ENDIF.
        RETURN.
      ENDIF.
      IF ls_entry-role-system_id = is_entry-role-system_id
         AND ls_entry-role-client_id = is_entry-role-client_id
         AND ls_entry-role-role_name = is_entry-role-role_name.
        RETURN.
      ENDIF.
    ENDLOOP.
    IF lines( mt_entries ) >= c_limit.
      RETURN.
    ENDIF.
    APPEND is_entry TO mt_entries.
    mv_active = is_entry-node_key.
    rv_ok = abap_true.
  ENDMETHOD.

  METHOD activate.
    READ TABLE mt_entries TRANSPORTING NO FIELDS WITH KEY node_key = iv_key.
    IF sy-subrc = 0.
      mv_active = iv_key.
      rv_ok = abap_true.
    ENDIF.
  ENDMETHOD.

  METHOD close_role.
    DELETE mt_entries WHERE node_key = iv_key.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF mv_active = iv_key.
      CLEAR mv_active.
    ENDIF.
    rv_ok = abap_true.
  ENDMETHOD.

  METHOD clear_active.
    CLEAR mv_active.
  ENDMETHOD.

  METHOD active_key.
    rv_key = mv_active.
  ENDMETHOD.

  METHOD entries.
    rt_entries = mt_entries.
  ENDMETHOD.

  METHOD pair.
    IF lines( mt_entries ) = 2.
      rt_entries = mt_entries.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
