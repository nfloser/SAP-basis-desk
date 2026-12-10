REPORT zbd_membership_check.

PARAMETERS p_role TYPE agr_agrs-child_agr OBLIGATORY.
PARAMETERS p_usage RADIOBUTTON GROUP md DEFAULT 'X'.
PARAMETERS p_memb RADIOBUTTON GROUP md.

START-OF-SELECTION.
  DATA ls_query TYPE zif_bd_membership_reader=>ty_query.
  ls_query-anchor-system_id = sy-sysid.
  ls_query-anchor-client_id = sy-mandt.
  ls_query-anchor-role_name = p_role.
  ls_query-direction = zif_bd_membership_reader=>c_usage.
  IF p_memb = abap_true.
    ls_query-direction = zif_bd_membership_reader=>c_members.
  ENDIF.

  DATA lo_reader TYPE REF TO zif_bd_membership_reader.
  lo_reader = NEW zcl_bd_local_member_reader( ).
  DATA(ls_result) = lo_reader->read_links( ls_query ).

  TYPES: BEGIN OF ty_display,
           mandt TYPE agr_agrs-mandt,
           agr_name TYPE agr_agrs-agr_name,
           child_agr TYPE agr_agrs-child_agr,
         END OF ty_display.

  CASE ls_result-status.
    WHEN zif_bd_role_reader=>c_found.
      DATA lt_display TYPE STANDARD TABLE OF ty_display WITH EMPTY KEY.
      LOOP AT ls_result-links INTO DATA(ls_link).
        APPEND VALUE #( mandt = ls_link-client_id
                        agr_name = ls_link-composite_name
                        child_agr = ls_link-member_name ) TO lt_display.
      ENDLOOP.
      zcl_bd_alv=>show( EXPORTING iv_title = 'BasisDesk: local composite role relationships'
                        CHANGING ct_table = lt_display ).
    WHEN zif_bd_role_reader=>c_empty.
      MESSAGE 'No role relationships were found in this client' TYPE 'S'.
    WHEN zif_bd_role_reader=>c_denied.
      MESSAGE 'Display authorization for the table or a role is missing' TYPE 'E'.
    WHEN zif_bd_role_reader=>c_invalid.
      MESSAGE 'Enter an exact role name supported by the local reader' TYPE 'E'.
    WHEN zif_bd_role_reader=>c_unavailable.
      MESSAGE 'The requested system or client is unavailable' TYPE 'E'.
    WHEN OTHERS.
      MESSAGE 'Local role read failed. Check the reader in the sandbox' TYPE 'E'.
  ENDCASE.
