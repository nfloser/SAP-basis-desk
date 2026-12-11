REPORT zbd_local_check.

PARAMETERS p_role TYPE agr_define-agr_name OBLIGATORY.
PARAMETERS p_exact RADIOBUTTON GROUP md DEFAULT 'X'.
PARAMETERS p_usage RADIOBUTTON GROUP md.
PARAMETERS p_memb RADIOBUTTON GROUP md.
PARAMETERS p_assign RADIOBUTTON GROUP md.
PARAMETERS p_cmp RADIOBUTTON GROUP md.
PARAMETERS p_other TYPE agr_define-agr_name.
PARAMETERS p_user TYPE agr_users-uname.
PARAMETERS p_date TYPE d DEFAULT sy-datum.

START-OF-SELECTION.
  DATA ls_anchor TYPE zif_bd_role_reader=>ty_query.
  ls_anchor-system_id = sy-sysid.
  ls_anchor-client_id = sy-mandt.
  ls_anchor-role_name = p_role.

  IF p_cmp = abap_true.
    PERFORM compare_parents USING ls_anchor.
  ELSEIF p_exact = abap_true.
    DATA(lo_role) = NEW zcl_bd_local_role_reader( ).
    DATA(ls_role) = lo_role->zif_bd_role_reader~read_role( ls_anchor ).
    PERFORM check_status USING ls_role-status.
    LOOP AT ls_role-roles INTO DATA(ls_role_row).
      WRITE: / ls_role_row-system_id, ls_role_row-client_id,
               ls_role_row-role_name, ls_role_row-role_kind.
    ENDLOOP.
  ELSEIF p_assign = abap_true.
    IF p_user IS INITIAL.
      MESSAGE 'Enter an exact user name for the assignment check' TYPE 'E'.
    ENDIF.
    DATA ls_assignment_query TYPE zif_bd_assignment_reader=>ty_query.
    ls_assignment_query-anchor = ls_anchor.
    ls_assignment_query-user_name = p_user.
    ls_assignment_query-key_date = p_date.
    DATA(lo_assignment) = NEW zcl_bd_local_assign_reader( ).
    DATA(ls_assignment) = lo_assignment->zif_bd_assignment_reader~read_assignments(
      ls_assignment_query ).
    PERFORM check_status USING ls_assignment-status.
    LOOP AT ls_assignment-rows INTO DATA(ls_assignment_row).
      WRITE: / ls_assignment_row-system_id, ls_assignment_row-client_id,
               ls_assignment_row-role_name, ls_assignment_row-user_name,
               ls_assignment_row-valid_from, ls_assignment_row-valid_to,
               ls_assignment_row-validity.
    ENDLOOP.
  ELSE.
    DATA ls_membership_query TYPE zif_bd_membership_reader=>ty_query.
    ls_membership_query-anchor = ls_anchor.
    ls_membership_query-direction = zif_bd_membership_reader=>c_usage.
    IF p_memb = abap_true.
      ls_membership_query-direction = zif_bd_membership_reader=>c_members.
    ENDIF.
    DATA(lo_membership) = NEW zcl_bd_local_member_reader( ).
    DATA(ls_membership) = lo_membership->zif_bd_membership_reader~read_links(
      ls_membership_query ).
    PERFORM check_status USING ls_membership-status.
    TYPES: BEGIN OF ty_display,
             mandt TYPE agr_agrs-mandt,
             agr_name TYPE agr_agrs-agr_name,
             child_agr TYPE agr_agrs-child_agr,
           END OF ty_display.
    DATA lt_display TYPE STANDARD TABLE OF ty_display WITH EMPTY KEY.
    LOOP AT ls_membership-links INTO DATA(ls_link).
      APPEND VALUE #( mandt = ls_link-client_id
                      agr_name = ls_link-composite_name
                      child_agr = ls_link-member_name ) TO lt_display.
    ENDLOOP.
    zcl_bd_alv=>show( EXPORTING iv_title = 'BasisDesk: local composite role relationships'
                      CHANGING ct_table = lt_display ).
  ENDIF.

FORM compare_parents USING is_left TYPE zif_bd_role_reader=>ty_query.
  IF p_other IS INITIAL OR p_other = is_left-role_name.
    MESSAGE 'Enter a second, distinct single role for comparison' TYPE 'E'.
  ENDIF.

  DATA(ls_right) = is_left.
  ls_right-role_name = p_other.
  DATA lo_role TYPE REF TO zif_bd_role_reader.
  lo_role = NEW zcl_bd_local_role_reader( ).
  DATA(ls_left_role) = lo_role->read_role( is_left ).
  PERFORM check_status USING ls_left_role-status.
  DATA(ls_right_role) = lo_role->read_role( ls_right ).
  PERFORM check_status USING ls_right_role-status.
  IF ls_left_role-roles[ 1 ]-role_kind <> 'SINGLE'
     OR ls_right_role-roles[ 1 ]-role_kind <> 'SINGLE'.
    MESSAGE 'Both roles must be single roles' TYPE 'E'.
  ENDIF.

  DATA lo_membership TYPE REF TO zif_bd_membership_reader.
  lo_membership = NEW zcl_bd_local_member_reader( ).
  DATA(ls_left) = lo_membership->read_links( VALUE #(
    anchor = is_left direction = zif_bd_membership_reader=>c_usage ) ).
  IF ls_left-status <> zif_bd_role_reader=>c_empty.
    PERFORM check_status USING ls_left-status.
  ENDIF.
  DATA(ls_right_links) = lo_membership->read_links( VALUE #(
    anchor = ls_right direction = zif_bd_membership_reader=>c_usage ) ).
  IF ls_right_links-status <> zif_bd_role_reader=>c_empty.
    PERFORM check_status USING ls_right_links-status.
  ENDIF.

  DATA(lt_rows) = zcl_bd_local_member_policy=>compare_parents(
    it_left = ls_left-links it_right = ls_right_links-links ).
  IF lt_rows IS INITIAL.
    MESSAGE 'Neither role belongs to a composite role in this client' TYPE 'S'.
    RETURN.
  ENDIF.
  WRITE: / 'System:', is_left-system_id, 'Client:', is_left-client_id,
         / 'Left role:', is_left-role_name,
         / 'Right role:', ls_right-role_name.
  ULINE.
  WRITE: / 'Composite role', 35 'Membership'.
  LOOP AT lt_rows INTO DATA(ls_row).
    WRITE: / ls_row-role_name, 35 ls_row-status.
  ENDLOOP.
ENDFORM.

FORM check_status USING iv_status TYPE zif_bd_role_reader=>ty_status.
  CASE iv_status.
    WHEN zif_bd_role_reader=>c_found.
      RETURN.
    WHEN zif_bd_role_reader=>c_empty.
      MESSAGE 'No matching records in the current client' TYPE 'E'.
    WHEN zif_bd_role_reader=>c_denied.
      MESSAGE 'Display authorization denied for this query' TYPE 'E'.
    WHEN zif_bd_role_reader=>c_invalid.
      MESSAGE 'Enter exact names and a valid key date for this query' TYPE 'E'.
    WHEN zif_bd_role_reader=>c_unavailable.
      MESSAGE 'The requested system or client is unavailable' TYPE 'E'.
    WHEN OTHERS.
      MESSAGE 'The local SAP reader failed' TYPE 'E'.
  ENDCASE.
ENDFORM.
