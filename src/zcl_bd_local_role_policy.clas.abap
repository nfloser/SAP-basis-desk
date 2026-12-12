CLASS zcl_bd_local_role_policy DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_raw_role,
             role_name TYPE zif_bd_types=>ty_role-role_name,
             composite_flag TYPE c LENGTH 32,
             flag_type TYPE c LENGTH 10,
           END OF ty_raw_role,
           ty_raw_roles TYPE STANDARD TABLE OF ty_raw_role WITH EMPTY KEY.

    CLASS-METHODS check_scope
      IMPORTING is_query TYPE zif_bd_role_reader=>ty_query
                iv_system TYPE zif_bd_types=>ty_role-system_id
                iv_client TYPE zif_bd_role_reader=>ty_query-client_id
      RETURNING VALUE(rv_status) TYPE zif_bd_role_reader=>ty_status.

    CLASS-METHODS table_check_status
      IMPORTING iv_subrc TYPE i
      RETURNING VALUE(rv_status) TYPE zif_bd_role_reader=>ty_status.

    CLASS-METHODS map_rows
      IMPORTING is_query TYPE zif_bd_role_reader=>ty_query
                it_rows TYPE ty_raw_roles
      RETURNING VALUE(rs_result) TYPE zif_bd_role_reader=>ty_result.
ENDCLASS.

CLASS zcl_bd_local_role_policy IMPLEMENTATION.
  METHOD check_scope.
    IF zcl_bd_scoped_read=>valid_query( is_query ) = abap_false.
      rv_status = zif_bd_role_reader=>c_invalid.
    ELSEIF is_query-system_id <> iv_system OR is_query-client_id <> iv_client.
      rv_status = zif_bd_role_reader=>c_unavailable.
    ENDIF.
  ENDMETHOD.

  METHOD table_check_status.
    CASE iv_subrc.
      WHEN 0.
        CLEAR rv_status.
      WHEN 2 OR 3 OR 5.
        rv_status = zif_bd_role_reader=>c_denied.
      WHEN OTHERS.
        rv_status = zif_bd_role_reader=>c_error.
    ENDCASE.
  ENDMETHOD.

  METHOD map_rows.
    rs_result-query = is_query.
    rs_result-status = zif_bd_role_reader=>c_error.
    IF zcl_bd_scoped_read=>valid_query( is_query ) = abap_false.
      rs_result-status = zif_bd_role_reader=>c_invalid.
      RETURN.
    ENDIF.
    IF it_rows IS INITIAL.
      rs_result-status = zif_bd_role_reader=>c_empty.
      RETURN.
    ENDIF.
    IF lines( it_rows ) <> 1.
      RETURN.
    ENDIF.
    READ TABLE it_rows INDEX 1 INTO DATA(ls_raw).
    IF ls_raw-role_name <> is_query-role_name OR ls_raw-flag_type <> 'COLL_AGR'.
      RETURN.
    ENDIF.
    DATA lv_kind TYPE zif_bd_types=>ty_role-role_kind.
    CASE ls_raw-composite_flag.
      WHEN 'X'.
        lv_kind = 'COMPOSITE'.
      WHEN space.
        lv_kind = 'SINGLE'.
      WHEN OTHERS.
        RETURN.
    ENDCASE.
    APPEND VALUE #( system_id = is_query-system_id
      client_id = is_query-client_id role_name = ls_raw-role_name
      role_kind = lv_kind ) TO rs_result-roles.
    rs_result-status = zif_bd_role_reader=>c_found.
  ENDMETHOD.
ENDCLASS.
