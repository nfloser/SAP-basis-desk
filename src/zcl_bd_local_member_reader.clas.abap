CLASS zcl_bd_local_member_reader DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_bd_membership_reader.
  PRIVATE SECTION.
    CLASS-METHODS can_display_role
      IMPORTING iv_role TYPE zif_bd_types=>ty_role-role_name
      RETURNING VALUE(rv_allowed) TYPE abap_bool.
    CLASS-METHODS check_membership_table
      RETURNING VALUE(rv_status) TYPE zif_bd_role_reader=>ty_status.
ENDCLASS.

CLASS zcl_bd_local_member_reader IMPLEMENTATION.
  METHOD can_display_role.
    AUTHORITY-CHECK OBJECT 'S_USER_AGR'
      ID 'ACTVT' FIELD '03'
      ID 'ACT_GROUP' FIELD iv_role.
    rv_allowed = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.

  METHOD check_membership_table.
    CALL FUNCTION 'VIEW_AUTHORITY_CHECK'
      EXPORTING
        view_action = 'S'
        view_name = 'AGR_AGRS'
      EXCEPTIONS
        invalid_action = 1
        no_authority = 2
        no_clientindependent_authority = 3
        table_not_found = 4
        no_linedependent_authority = 5
        OTHERS = 6.
    rv_status = zcl_bd_local_role_policy=>table_check_status( sy-subrc ).
  ENDMETHOD.

  METHOD zif_bd_membership_reader~read_links.
    rs_result-query = is_query.
    rs_result-status = zif_bd_role_reader=>c_invalid.
    IF zcl_bd_local_member_policy=>valid_query( is_query ) = abap_false.
      RETURN.
    ENDIF.
    rs_result-status = zcl_bd_local_role_policy=>check_scope(
      is_query = is_query-anchor iv_system = CONV #( sy-sysid )
      iv_client = CONV #( sy-mandt ) ).
    IF rs_result-status IS NOT INITIAL.
      RETURN.
    ENDIF.
    TRY.
        IF can_display_role( is_query-anchor-role_name ) = abap_false.
          rs_result-status = zif_bd_role_reader=>c_denied.
          RETURN.
        ENDIF.
        rs_result-status = check_membership_table( ).
        IF rs_result-status IS NOT INITIAL.
          RETURN.
        ENDIF.
        DATA lt_raw TYPE zcl_bd_local_member_policy=>ty_raw_rows.
        DATA(lv_limit) = zcl_bd_local_member_policy=>c_max_rows + 1.
        rs_result-status = zif_bd_role_reader=>c_error.
        IF is_query-direction = zif_bd_membership_reader=>c_members.
          SELECT agr_name child_agr FROM agr_agrs
            INTO TABLE lt_raw UP TO lv_limit ROWS
            WHERE agr_name = is_query-anchor-role_name.
        ELSE.
          SELECT agr_name child_agr FROM agr_agrs
            INTO TABLE lt_raw UP TO lv_limit ROWS
            WHERE child_agr = is_query-anchor-role_name.
        ENDIF.
        DATA(ls_checked) = zcl_bd_local_member_policy=>map_rows(
          is_query = is_query it_rows = lt_raw ).
        IF ls_checked-status <> zif_bd_role_reader=>c_found
           AND ls_checked-status <> zif_bd_role_reader=>c_empty.
          rs_result-status = ls_checked-status.
          RETURN.
        ENDIF.
        " Do not return or partially expose any relationship before all checks pass.
        LOOP AT ls_checked-links INTO DATA(ls_link).
          IF can_display_role( ls_link-composite_name ) = abap_false
             OR can_display_role( ls_link-member_name ) = abap_false.
            rs_result-status = zif_bd_role_reader=>c_denied.
            RETURN.
          ENDIF.
        ENDLOOP.
        rs_result = zcl_bd_local_member_policy=>validate_response(
          is_query = is_query is_response = ls_checked ).
      CATCH cx_root.
        CLEAR rs_result-links.
        rs_result-status = zif_bd_role_reader=>c_error.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
