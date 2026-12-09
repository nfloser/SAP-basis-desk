CLASS zcl_bd_scoped_read DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    CLASS-METHODS valid_query IMPORTING is_query TYPE zif_bd_role_reader=>ty_query
                              RETURNING VALUE(rv_valid) TYPE abap_bool.
    CLASS-METHODS read IMPORTING io_reader TYPE REF TO zif_bd_role_reader
                                 is_query TYPE zif_bd_role_reader=>ty_query
                       RETURNING VALUE(rs_result) TYPE zif_bd_role_reader=>ty_result.
ENDCLASS.

CLASS zcl_bd_scoped_read IMPLEMENTATION.
  METHOD valid_query.
    rv_valid = abap_false.
    IF strlen( is_query-system_id ) <> 3
       OR is_query-system_id(1) CN 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
       OR is_query-system_id+1(2) CN 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
       OR strlen( is_query-client_id ) <> 3
       OR is_query-client_id CN '0123456789'
       OR is_query-role_name IS INITIAL
       OR is_query-role_name CA '*+?'.
      RETURN.
    ENDIF.
    rv_valid = abap_true.
  ENDMETHOD.

  METHOD read.
    rs_result-query = is_query.
    rs_result-status = zif_bd_role_reader=>c_invalid.
    IF valid_query( is_query ) = abap_false.
      RETURN.
    ENDIF.
    rs_result-status = zif_bd_role_reader=>c_error.
    IF io_reader IS NOT BOUND.
      RETURN.
    ENDIF.
    TRY.
        DATA(ls_response) = io_reader->read_role( is_query ).
      CATCH cx_root.
        RETURN.
    ENDTRY.
    IF ls_response-query <> is_query.
      RETURN.
    ENDIF.
    CASE ls_response-status.
      WHEN zif_bd_role_reader=>c_found.
        IF lines( ls_response-roles ) <> 1.
          RETURN.
        ENDIF.
        READ TABLE ls_response-roles INDEX 1 INTO DATA(ls_role).
        IF ls_role-system_id <> is_query-system_id
           OR ls_role-client_id <> is_query-client_id
           OR ls_role-role_name <> is_query-role_name
           OR ( ls_role-role_kind <> 'SINGLE' AND ls_role-role_kind <> 'COMPOSITE' ).
          RETURN.
        ENDIF.
      WHEN zif_bd_role_reader=>c_empty OR zif_bd_role_reader=>c_denied
        OR zif_bd_role_reader=>c_unavailable OR zif_bd_role_reader=>c_error
        OR zif_bd_role_reader=>c_invalid.
        IF ls_response-roles IS NOT INITIAL.
          RETURN.
        ENDIF.
      WHEN OTHERS.
        RETURN.
    ENDCASE.
    rs_result = ls_response.
  ENDMETHOD.
ENDCLASS.
