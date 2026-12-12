CLASS zcl_bd_local_member_policy DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    CONSTANTS c_max_rows TYPE i VALUE 1000.
    CONSTANTS c_not_single TYPE zif_bd_role_reader=>ty_status VALUE 'NOT_SINGLE'.
    TYPES: BEGIN OF ty_comparison,
             status TYPE zif_bd_role_reader=>ty_status,
             rows TYPE zcl_bd_role_compare=>ty_rows,
           END OF ty_comparison.
    TYPES: BEGIN OF ty_raw,
             composite_name TYPE zif_bd_types=>ty_role-role_name,
             member_name TYPE zif_bd_types=>ty_role-role_name,
           END OF ty_raw,
           ty_raw_rows TYPE STANDARD TABLE OF ty_raw WITH EMPTY KEY.
    CLASS-METHODS valid_query IMPORTING is_query TYPE zif_bd_membership_reader=>ty_query
                              RETURNING VALUE(rv_valid) TYPE abap_bool.
    CLASS-METHODS map_rows IMPORTING is_query TYPE zif_bd_membership_reader=>ty_query
                                     it_rows TYPE ty_raw_rows
                           RETURNING VALUE(rs_result) TYPE zif_bd_membership_reader=>ty_result.
    CLASS-METHODS compare_parents
      IMPORTING it_left TYPE zif_bd_types=>ty_memberships
                it_right TYPE zif_bd_types=>ty_memberships
      RETURNING VALUE(rt_rows) TYPE zcl_bd_role_compare=>ty_rows.
    CLASS-METHODS read_parent_comparison
      IMPORTING io_roles TYPE REF TO zif_bd_role_reader
                io_memberships TYPE REF TO zif_bd_membership_reader
                is_left TYPE zif_bd_role_reader=>ty_query
                iv_other TYPE zif_bd_role_reader=>ty_query-role_name
      RETURNING VALUE(rs_result) TYPE ty_comparison.
    CLASS-METHODS validate_response
      IMPORTING is_query TYPE zif_bd_membership_reader=>ty_query
                is_response TYPE zif_bd_membership_reader=>ty_result
      RETURNING VALUE(rs_result) TYPE zif_bd_membership_reader=>ty_result.
  PRIVATE SECTION.
    CLASS-METHODS read_usage
      IMPORTING io_reader TYPE REF TO zif_bd_membership_reader
                is_role TYPE zif_bd_role_reader=>ty_query
      RETURNING VALUE(rs_result) TYPE zif_bd_membership_reader=>ty_result.
ENDCLASS.

CLASS zcl_bd_local_member_policy IMPLEMENTATION.
  METHOD valid_query.
    rv_valid = xsdbool(
      zcl_bd_scoped_read=>valid_query( is_query-anchor ) = abap_true
      AND ( is_query-direction = zif_bd_membership_reader=>c_members
         OR is_query-direction = zif_bd_membership_reader=>c_usage ) ).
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
    DATA lt_links TYPE zif_bd_types=>ty_memberships.
    LOOP AT it_rows INTO DATA(ls_raw).
      IF ls_raw-composite_name IS INITIAL OR ls_raw-member_name IS INITIAL
         OR ls_raw-composite_name CA '*+?' OR ls_raw-member_name CA '*+?'
         OR ls_raw-composite_name = ls_raw-member_name
         OR ( is_query-direction = zif_bd_membership_reader=>c_members
              AND ls_raw-composite_name <> is_query-anchor-role_name )
         OR ( is_query-direction = zif_bd_membership_reader=>c_usage
              AND ls_raw-member_name <> is_query-anchor-role_name ).
        RETURN.
      ENDIF.
      INSERT VALUE #( system_id = is_query-anchor-system_id
        client_id = is_query-anchor-client_id composite_name = ls_raw-composite_name
        member_name = ls_raw-member_name ) INTO TABLE lt_links.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
    ENDLOOP.
    rs_result-links = lt_links.
    IF lt_links IS INITIAL.
      rs_result-status = zif_bd_role_reader=>c_empty.
    ELSE.
      rs_result-status = zif_bd_role_reader=>c_found.
    ENDIF.
  ENDMETHOD.

  METHOD compare_parents.
    DATA(lt_left) = VALUE zif_bd_types=>ty_roles(
      FOR ls_left IN it_left ( role_name = ls_left-composite_name role_kind = 'COMPOSITE' ) ).
    DATA(lt_right) = VALUE zif_bd_types=>ty_roles(
      FOR ls_right IN it_right ( role_name = ls_right-composite_name role_kind = 'COMPOSITE' ) ).
    rt_rows = zcl_bd_role_compare=>compare( it_left = lt_left it_right = lt_right ).
  ENDMETHOD.

  METHOD read_parent_comparison.
    DATA(ls_right) = is_left.
    ls_right-role_name = iv_other.
    rs_result-status = zif_bd_role_reader=>c_invalid.
    IF is_left-role_name = iv_other
       OR zcl_bd_scoped_read=>valid_query( is_left ) = abap_false
       OR zcl_bd_scoped_read=>valid_query( ls_right ) = abap_false.
      RETURN.
    ENDIF.
    IF io_memberships IS NOT BOUND.
      rs_result-status = zif_bd_role_reader=>c_error.
      RETURN.
    ENDIF.

    DATA(ls_left_role) = zcl_bd_scoped_read=>read( io_reader = io_roles is_query = is_left ).
    rs_result-status = ls_left_role-status.
    IF rs_result-status <> zif_bd_role_reader=>c_found.
      RETURN.
    ENDIF.
    DATA(ls_right_role) = zcl_bd_scoped_read=>read( io_reader = io_roles is_query = ls_right ).
    rs_result-status = ls_right_role-status.
    IF rs_result-status <> zif_bd_role_reader=>c_found.
      RETURN.
    ENDIF.
    IF ls_left_role-roles[ 1 ]-role_kind <> 'SINGLE'
       OR ls_right_role-roles[ 1 ]-role_kind <> 'SINGLE'.
      rs_result-status = c_not_single.
      RETURN.
    ENDIF.

    DATA(ls_left_links) = read_usage( io_reader = io_memberships is_role = is_left ).
    rs_result-status = ls_left_links-status.
    IF rs_result-status <> zif_bd_role_reader=>c_found
       AND rs_result-status <> zif_bd_role_reader=>c_empty.
      RETURN.
    ENDIF.
    DATA(ls_right_links) = read_usage( io_reader = io_memberships is_role = ls_right ).
    rs_result-status = ls_right_links-status.
    IF rs_result-status <> zif_bd_role_reader=>c_found
       AND rs_result-status <> zif_bd_role_reader=>c_empty.
      RETURN.
    ENDIF.
    rs_result-rows = compare_parents(
      it_left = ls_left_links-links it_right = ls_right_links-links ).
    rs_result-status = zif_bd_role_reader=>c_found.
  ENDMETHOD.

  METHOD read_usage.
    DATA ls_query TYPE zif_bd_membership_reader=>ty_query.
    ls_query-anchor = is_role.
    ls_query-direction = zif_bd_membership_reader=>c_usage.
    TRY.
        DATA(ls_reply) = io_reader->read_links( ls_query ).
        rs_result = validate_response( is_query = ls_query is_response = ls_reply ).
      CATCH cx_root.
        rs_result-query = ls_query.
        rs_result-status = zif_bd_role_reader=>c_error.
    ENDTRY.
  ENDMETHOD.

  METHOD validate_response.
    rs_result-query = is_query.
    rs_result-status = zif_bd_role_reader=>c_invalid.
    IF valid_query( is_query ) = abap_false.
      RETURN.
    ENDIF.
    rs_result-status = zif_bd_role_reader=>c_error.
    IF is_response-query <> is_query.
      RETURN.
    ENDIF.
    CASE is_response-status.
      WHEN zif_bd_role_reader=>c_found.
        IF is_response-links IS INITIAL OR lines( is_response-links ) > c_max_rows.
          RETURN.
        ENDIF.
        DATA lt_raw TYPE ty_raw_rows.
        LOOP AT is_response-links INTO DATA(ls_link).
          IF ls_link-system_id <> is_query-anchor-system_id
             OR ls_link-client_id <> is_query-anchor-client_id.
            RETURN.
          ENDIF.
          APPEND VALUE #( composite_name = ls_link-composite_name
                          member_name = ls_link-member_name ) TO lt_raw.
        ENDLOOP.
        rs_result = map_rows( is_query = is_query it_rows = lt_raw ).
      WHEN zif_bd_role_reader=>c_empty OR zif_bd_role_reader=>c_denied
        OR zif_bd_role_reader=>c_unavailable OR zif_bd_role_reader=>c_invalid
        OR zif_bd_role_reader=>c_error.
        IF is_response-links IS INITIAL.
          rs_result = is_response.
        ENDIF.
      WHEN OTHERS.
        RETURN.
    ENDCASE.
  ENDMETHOD.
ENDCLASS.
