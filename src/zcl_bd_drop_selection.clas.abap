CLASS zcl_bd_drop_selection DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    CONSTANTS c_target TYPE zcl_bd_role_workspace=>ty_key VALUE 'BASKET'.
    METHODS constructor IMPORTING it_roles TYPE zcl_bd_role_workspace=>ty_entries.
    METHODS source IMPORTING iv_key TYPE zcl_bd_role_workspace=>ty_key
                   RETURNING VALUE(rs_entry) TYPE zcl_bd_role_workspace=>ty_entry.
    METHODS accept IMPORTING iv_target TYPE zcl_bd_role_workspace=>ty_key
                             is_entry TYPE zcl_bd_role_workspace=>ty_entry
                   RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS pending RETURNING VALUE(rs_entry) TYPE zcl_bd_role_workspace=>ty_entry.
    METHODS take RETURNING VALUE(rs_entry) TYPE zcl_bd_role_workspace=>ty_entry.
    METHODS clear.
  PRIVATE SECTION.
    DATA mt_roles TYPE zcl_bd_role_workspace=>ty_entries.
    DATA ms_pending TYPE zcl_bd_role_workspace=>ty_entry.
ENDCLASS.
CLASS zcl_bd_drop_selection IMPLEMENTATION.
  METHOD constructor.
    mt_roles = it_roles.
  ENDMETHOD.
  METHOD source.
    DATA lv_count TYPE i.
    LOOP AT mt_roles INTO DATA(ls_entry) WHERE node_key = iv_key.
      lv_count = lv_count + 1.
      rs_entry = ls_entry.
    ENDLOOP.
    IF lv_count <> 1 OR rs_entry-node_key NP 'R:*'
       OR rs_entry-role-role_kind <> 'SINGLE' OR rs_entry-role-system_id IS INITIAL
       OR rs_entry-role-role_name IS INITIAL.
      CLEAR rs_entry.
      RETURN.
    ENDIF.
    CLEAR lv_count.
    LOOP AT mt_roles INTO ls_entry WHERE role-system_id = rs_entry-role-system_id
      AND role-client_id = rs_entry-role-client_id AND role-role_name = rs_entry-role-role_name.
      lv_count = lv_count + 1.
    ENDLOOP.
    IF lv_count <> 1.
      CLEAR rs_entry.
    ENDIF.
  ENDMETHOD.
  METHOD accept.
    IF iv_target <> c_target OR is_entry IS INITIAL.
      RETURN.
    ENDIF.
    DATA(ls_expected) = source( is_entry-node_key ).
    IF ls_expected IS INITIAL OR ls_expected <> is_entry.
      RETURN.
    ENDIF.
    ms_pending = ls_expected.
    rv_ok = abap_true.
  ENDMETHOD.
  METHOD pending.
    rs_entry = ms_pending.
  ENDMETHOD.
  METHOD take.
    rs_entry = ms_pending.
    CLEAR ms_pending.
  ENDMETHOD.
  METHOD clear.
    CLEAR ms_pending.
  ENDMETHOD.
ENDCLASS.
