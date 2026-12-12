CLASS zcl_bd_local_role_reader DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_bd_role_reader.
  PRIVATE SECTION.
    CLASS-METHODS check_table
      IMPORTING iv_table TYPE dd25v-viewname
      RETURNING VALUE(rv_status) TYPE zif_bd_role_reader=>ty_status.
ENDCLASS.

CLASS zcl_bd_local_role_reader IMPLEMENTATION.
  METHOD check_table.
    " Fixed allowlist; never accept arbitrary table names from callers.
    IF iv_table <> 'AGR_DEFINE' AND iv_table <> 'AGR_FLAGS'.
      rv_status = zif_bd_role_reader=>c_error.
      RETURN.
    ENDIF.
    CALL FUNCTION 'VIEW_AUTHORITY_CHECK'
      EXPORTING
        view_action = 'S'
        view_name = iv_table
      EXCEPTIONS
        invalid_action = 1
        no_authority = 2
        no_clientindependent_authority = 3
        table_not_found = 4
        no_linedependent_authority = 5
        OTHERS = 6.
    rv_status = zcl_bd_local_role_policy=>table_check_status( sy-subrc ).
  ENDMETHOD.

  METHOD zif_bd_role_reader~read_role.
    rs_result-query = is_query.
    rs_result-status = zcl_bd_local_role_policy=>check_scope(
      is_query = is_query iv_system = CONV #( sy-sysid )
      iv_client = CONV #( sy-mandt ) ).
    IF rs_result-status IS NOT INITIAL.
      RETURN.
    ENDIF.

    TRY.
        " Role-level display permission must be checked before checking existence.
        AUTHORITY-CHECK OBJECT 'S_USER_AGR'
          ID 'ACTVT' FIELD '03'
          ID 'ACT_GROUP' FIELD is_query-role_name.
        IF sy-subrc <> 0.
          rs_result-status = zif_bd_role_reader=>c_denied.
          RETURN.
        ENDIF.

        rs_result-status = check_table( 'AGR_DEFINE' ).
        IF rs_result-status IS NOT INITIAL.
          RETURN.
        ENDIF.
        rs_result-status = check_table( 'AGR_FLAGS' ).
        IF rs_result-status IS NOT INITIAL.
          RETURN.
        ENDIF.

        " One exact lookup, automatic Open SQL client handling, no cross-client access.
        " Select the flag key to distinguish a missing row from a stored blank value.
        DATA lt_raw TYPE zcl_bd_local_role_policy=>ty_raw_roles.
        rs_result-status = zif_bd_role_reader=>c_error.
        SELECT d~agr_name, f~flag_value, f~flag_type
          FROM agr_define AS d
          LEFT OUTER JOIN agr_flags AS f
            ON f~agr_name = d~agr_name AND f~flag_type = 'COLL_AGR'
          WHERE d~agr_name = @is_query-role_name
          INTO TABLE @lt_raw.
        rs_result = zcl_bd_local_role_policy=>map_rows(
          is_query = is_query it_rows = lt_raw ).
      CATCH cx_root.
        CLEAR rs_result-roles.
        rs_result-status = zif_bd_role_reader=>c_error.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
