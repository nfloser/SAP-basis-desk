CLASS zcl_bd_local_assign_reader DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_bd_assignment_reader.
  PRIVATE SECTION.
    CLASS-METHODS check_table IMPORTING iv_table TYPE dd25v-viewname
                             RETURNING VALUE(rv_status) TYPE zif_bd_role_reader=>ty_status.
ENDCLASS.

CLASS zcl_bd_local_assign_reader IMPLEMENTATION.
  METHOD check_table.
    IF iv_table <> 'AGR_USERS' AND iv_table <> 'USR02'.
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

  METHOD zif_bd_assignment_reader~read_assignments.
    rs_result-query = is_query.
    rs_result-status = zif_bd_role_reader=>c_invalid.
    IF zcl_bd_local_assign_policy=>valid_query( is_query ) = abap_false.
      RETURN.
    ENDIF.
    rs_result-status = zcl_bd_local_role_policy=>check_scope(
      is_query = is_query-anchor iv_system = CONV #( sy-sysid )
      iv_client = CONV #( sy-mandt ) ).
    IF rs_result-status IS NOT INITIAL.
      RETURN.
    ENDIF.
    TRY.
        AUTHORITY-CHECK OBJECT 'S_USER_AGR'
          ID 'ACTVT' FIELD '03'
          ID 'ACT_GROUP' FIELD is_query-anchor-role_name.
        IF sy-subrc <> 0.
          rs_result-status = zif_bd_role_reader=>c_denied.
          RETURN.
        ENDIF.
        rs_result-status = check_table( 'AGR_USERS' ).
        IF rs_result-status IS NOT INITIAL.
          RETURN.
        ENDIF.
        rs_result-status = check_table( 'USR02' ).
        IF rs_result-status IS NOT INITIAL.
          RETURN.
        ENDIF.
        " Read only the exact user's administrative group, never logon credentials.
        DATA lv_group TYPE usr02-class.
        SELECT SINGLE class FROM usr02 INTO lv_group
          WHERE bname = is_query-user_name.
        IF zcl_bd_local_assign_policy=>group_is_usable(
             iv_group = lv_group iv_subrc = sy-subrc ) = abap_false.
          rs_result-status = zif_bd_role_reader=>c_denied.
          RETURN.
        ENDIF.
        AUTHORITY-CHECK OBJECT 'S_USER_GRP'
          ID 'ACTVT' FIELD '03'
          ID 'CLASS' FIELD lv_group.
        IF sy-subrc <> 0.
          rs_result-status = zif_bd_role_reader=>c_denied.
          RETURN.
        ENDIF.
        DATA lt_raw TYPE zcl_bd_local_assign_policy=>ty_raw_rows.
        DATA(lv_limit) = zcl_bd_local_assign_policy=>c_max_rows + 1.
        rs_result-status = zif_bd_role_reader=>c_error.
        SELECT agr_name uname from_dat to_dat col_flag org_flag exclude
          FROM agr_users INTO TABLE lt_raw UP TO lv_limit ROWS
          WHERE agr_name = is_query-anchor-role_name AND uname = is_query-user_name.
        rs_result = zcl_bd_local_assign_policy=>map_rows(
          is_query = is_query it_rows = lt_raw ).
      CATCH cx_root.
        CLEAR rs_result-rows.
        rs_result-status = zif_bd_role_reader=>c_error.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
