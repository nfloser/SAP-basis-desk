CLASS zcl_bd_local_assign_policy DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    CONSTANTS c_max_rows TYPE i VALUE 1000.
    TYPES: BEGIN OF ty_raw,
             role_name TYPE zif_bd_types=>ty_role-role_name,
             user_name TYPE zif_bd_types=>ty_assignment-user_name,
             valid_from TYPE d,
             valid_to TYPE d,
             col_flag TYPE c LENGTH 1,
             org_flag TYPE c LENGTH 1,
             exclude_flag TYPE c LENGTH 1,
           END OF ty_raw,
           ty_raw_rows TYPE STANDARD TABLE OF ty_raw WITH EMPTY KEY.
    CLASS-METHODS valid_query IMPORTING is_query TYPE zif_bd_assignment_reader=>ty_query
                              RETURNING VALUE(rv_valid) TYPE abap_bool.
    CLASS-METHODS group_is_usable IMPORTING iv_group TYPE c
                                             iv_subrc TYPE i
                                    RETURNING VALUE(rv_valid) TYPE abap_bool.
    CLASS-METHODS map_rows IMPORTING is_query TYPE zif_bd_assignment_reader=>ty_query
                                     it_rows TYPE ty_raw_rows
                           RETURNING VALUE(rs_result) TYPE zif_bd_assignment_reader=>ty_result.
ENDCLASS.

CLASS zcl_bd_local_assign_policy IMPLEMENTATION.
  METHOD valid_query.
    rv_valid = xsdbool(
      zcl_bd_scoped_read=>valid_query( is_query-anchor ) = abap_true
      AND is_query-user_name IS NOT INITIAL
      AND is_query-user_name NA '*+?'
      AND zcl_bd_assignments=>valid_date( is_query-key_date ) = abap_true ).
  ENDMETHOD.

  METHOD group_is_usable.
    rv_valid = xsdbool( iv_subrc = 0 AND iv_group IS NOT INITIAL
      AND iv_group NA '*+?' ).
  ENDMETHOD.

  METHOD map_rows.
    rs_result-query = is_query.
    rs_result-status = zif_bd_role_reader=>c_invalid.
    IF valid_query( is_query ) = abap_false.
      RETURN.
    ENDIF.
    rs_result-status = zif_bd_role_reader=>c_error.
    IF lines( it_rows ) > c_max_rows.
      RETURN.
    ENDIF.
    DATA lt_rows TYPE zif_bd_assignment_reader=>ty_rows.
    LOOP AT it_rows INTO DATA(ls_raw).
      IF ls_raw-role_name <> is_query-anchor-role_name
         OR ls_raw-user_name <> is_query-user_name.
        RETURN.
      ENDIF.
      DATA(ls_row) = CORRESPONDING zif_bd_assignment_reader=>ty_row( ls_raw ).
      ls_row-system_id = is_query-anchor-system_id.
      ls_row-client_id = is_query-anchor-client_id.
      IF zcl_bd_assignments=>valid_date( ls_row-valid_from ) = abap_false
         OR zcl_bd_assignments=>valid_date( ls_row-valid_to ) = abap_false
         OR ls_row-valid_from > ls_row-valid_to.
        ls_row-validity = 'INVALID'.
      ELSEIF is_query-key_date < ls_row-valid_from.
        ls_row-validity = 'FUTURE'.
      ELSEIF is_query-key_date > ls_row-valid_to.
        ls_row-validity = 'EXPIRED'.
      ELSE.
        ls_row-validity = 'IN_INTERVAL'.
      ENDIF.
      INSERT ls_row INTO TABLE lt_rows.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
    ENDLOOP.
    rs_result-rows = lt_rows.
    IF lt_rows IS INITIAL.
      rs_result-status = zif_bd_role_reader=>c_empty.
    ELSE.
      rs_result-status = zif_bd_role_reader=>c_found.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
