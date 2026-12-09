CLASS zcl_bd_ui_inventory DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    CLASS-METHODS assignments IMPORTING io_provider TYPE REF TO zif_bd_inventory
                                    is_options TYPE zcl_bd_selection=>ty_options.
    CLASS-METHODS compare IMPORTING io_provider TYPE REF TO zif_bd_inventory
                                    is_options TYPE zcl_bd_selection=>ty_options.
    CLASS-METHODS memberships IMPORTING io_provider TYPE REF TO zif_bd_inventory
                                    is_options TYPE zcl_bd_selection=>ty_options.
    CLASS-METHODS list_roles IMPORTING io_provider TYPE REF TO zif_bd_inventory
                                    io_reader TYPE REF TO zif_bd_role_reader
                                    is_options TYPE zcl_bd_selection=>ty_options
                         RETURNING VALUE(rt_roles) TYPE zif_bd_types=>ty_roles.
ENDCLASS.

CLASS zcl_bd_ui_inventory IMPLEMENTATION.
  METHOD assignments.
    IF is_options-role_name IS INITIAL AND is_options-user_name IS INITIAL.
      MESSAGE 'Enter an exact role or user name for assignment analysis' TYPE 'E'.
    ENDIF.
    IF zcl_bd_assignments=>valid_date( is_options-key_date ) = abap_false.
      MESSAGE 'Enter a valid reference date' TYPE 'E'.
    ENDIF.
    IF ( is_options-system_id IS INITIAL AND is_options-client_input IS NOT INITIAL )
       OR ( is_options-system_id IS NOT INITIAL AND is_options-client_input IS INITIAL ).
      MESSAGE 'Enter both system and client or leave both empty' TYPE 'E'.
    ENDIF.
    DATA(lt_assignment_roles) = io_provider->list_roles( ).
    DATA(lt_assignments) = io_provider->list_assignments( ).
    DATA lt_assignment_rows TYPE zcl_bd_assignments=>ty_rows.
    DATA lv_assignment_scope TYPE string.
    IF is_options-system_id IS INITIAL.
      lv_assignment_scope = 'all demo scopes'.
      lt_assignment_rows = zcl_bd_assignments=>find(
        it_roles = lt_assignment_roles it_assignments = lt_assignments
        iv_as_of = is_options-key_date iv_user = is_options-user_name iv_role = is_options-role_name ).
    ELSE.
      IF strlen( is_options-client_input ) <> 3 OR is_options-client_input CN '0123456789'.
        MESSAGE 'Enter a three-digit client' TYPE 'E'.
      ENDIF.
      DATA lv_assignment_client TYPE zif_bd_types=>ty_role-client_id.
      lv_assignment_client = is_options-client_input.
      READ TABLE lt_assignment_roles TRANSPORTING NO FIELDS
        WITH KEY system_id = is_options-system_id client_id = lv_assignment_client.
      IF sy-subrc <> 0.
        MESSAGE 'Unknown system/client in synthetic inventory' TYPE 'E'.
      ENDIF.
      lv_assignment_scope = |{ is_options-system_id }/{ is_options-client_input }|.
      lt_assignment_rows = zcl_bd_assignments=>find(
        it_roles = lt_assignment_roles it_assignments = lt_assignments
        iv_as_of = is_options-key_date iv_user = is_options-user_name iv_role = is_options-role_name
        iv_system = is_options-system_id iv_client = lv_assignment_client ).
    ENDIF.
    IF lt_assignment_rows IS INITIAL.
      MESSAGE 'No matching demo assignment records' TYPE 'S'.
    ENDIF.
    DATA(lv_assign_title) = CONV lvc_title( |Demo assignments: { lv_assignment_scope } @ { is_options-key_date DATE = ISO }| ).
    zcl_bd_alv=>show( EXPORTING iv_title = lv_assign_title iv_optimize = abap_true
                      CHANGING ct_table = lt_assignment_rows ).
  ENDMETHOD.

  METHOD compare.
    DATA(lo_search) = NEW zcl_bd_role_search( io_provider ).
    IF is_options-system_id IS INITIAL OR is_options-right_system IS INITIAL
       OR strlen( is_options-client_input ) <> 3 OR is_options-client_input CN '0123456789'
       OR strlen( is_options-right_client ) <> 3 OR is_options-right_client CN '0123456789'.
      MESSAGE 'Enter both systems and three-digit clients' TYPE 'E'.
    ENDIF.
    DATA(lt_left) = lo_search->find( iv_system = is_options-system_id iv_client = CONV #( is_options-client_input ) ).
    DATA(lt_right) = lo_search->find( iv_system = is_options-right_system iv_client = CONV #( is_options-right_client ) ).
    IF lt_left IS INITIAL OR lt_right IS INITIAL.
      MESSAGE 'Unknown system/client in synthetic inventory' TYPE 'E'.
    ENDIF.
    IF is_options-role_name IS NOT INITIAL.
      DELETE lt_left WHERE role_name <> is_options-role_name.
      DELETE lt_right WHERE role_name <> is_options-role_name.
    ENDIF.
    DATA lt_rows TYPE STANDARD TABLE OF zcl_bd_role_compare=>ty_row WITH EMPTY KEY.
    lt_rows = zcl_bd_role_compare=>compare( it_left = lt_left it_right = lt_right ).
    DATA(lv_header) = CONV lvc_title(
    |Demo roles: { is_options-system_id }/{ is_options-client_input } vs { is_options-right_system }/{ is_options-right_client }| ).
    zcl_bd_alv=>show( EXPORTING iv_title = lv_header
                      CHANGING ct_table = lt_rows ).
  ENDMETHOD.

  METHOD memberships.
    IF is_options-role_name IS INITIAL.
      MESSAGE 'Enter an exact role name for membership analysis' TYPE 'E'.
    ENDIF.
    IF ( is_options-system_id IS INITIAL AND is_options-client_input IS NOT INITIAL )
       OR ( is_options-system_id IS NOT INITIAL AND is_options-client_input IS INITIAL ).
      MESSAGE 'Enter both system and client or leave both empty' TYPE 'E'.
    ENDIF.
    DATA(lt_inventory) = io_provider->list_roles( ).
    DATA(lt_links) = io_provider->list_memberships( ).
    DATA lt_members TYPE zcl_bd_memberships=>ty_rows.
    IF is_options-system_id IS INITIAL.
      lt_members = zcl_bd_memberships=>find(
        it_roles = lt_inventory it_links = lt_links iv_role = is_options-role_name iv_reverse = xsdbool( is_options-mode = 'USAGE' ) ).
    ELSE.
      IF strlen( is_options-client_input ) <> 3 OR is_options-client_input CN '0123456789'.
        MESSAGE 'Enter a three-digit client' TYPE 'E'.
      ENDIF.
      DATA lv_client TYPE zif_bd_types=>ty_role-client_id.
      lv_client = is_options-client_input.
      READ TABLE lt_inventory TRANSPORTING NO FIELDS
        WITH KEY system_id = is_options-system_id client_id = lv_client.
      IF sy-subrc <> 0.
        MESSAGE 'Unknown system/client in synthetic inventory' TYPE 'E'.
      ENDIF.
      lt_members = zcl_bd_memberships=>find(
        it_roles = lt_inventory it_links = lt_links iv_role = is_options-role_name iv_reverse = xsdbool( is_options-mode = 'USAGE' )
        iv_system = is_options-system_id iv_client = lv_client ).
    ENDIF.
    DATA lv_scope TYPE string.
    IF is_options-system_id IS INITIAL.
      lv_scope = 'all demo scopes'.
    ELSE.
      lv_scope = |{ is_options-system_id }/{ is_options-client_input }|.
    ENDIF.
    DATA lv_mode TYPE string.
    IF is_options-mode = 'USAGE'.
      lv_mode = 'Where-used'.
    ELSE.
      lv_mode = 'Members'.
    ENDIF.
    DATA(lv_members_header) = CONV lvc_title( |{ lv_mode }: { is_options-role_name } ({ lv_scope })| ).
    IF lt_members IS INITIAL.
      MESSAGE 'No matching demo membership links' TYPE 'S'.
    ENDIF.
    zcl_bd_alv=>show( EXPORTING iv_title = lv_members_header iv_optimize = abap_true
                      CHANGING ct_table = lt_members ).
  ENDMETHOD.

  METHOD list_roles.
    IF is_options-system_id IS NOT INITIAL AND is_options-client_input IS NOT INITIAL
       AND is_options-role_name IS NOT INITIAL.
      DATA(ls_result) = zcl_bd_scoped_read=>read(
        io_reader = io_reader
        is_query = VALUE #( system_id = is_options-system_id
          client_id = is_options-client_input role_name = is_options-role_name ) ).
      CASE ls_result-status.
        WHEN zif_bd_role_reader=>c_found.
          rt_roles = ls_result-roles.
        WHEN zif_bd_role_reader=>c_empty.
          MESSAGE 'No matching role in the selected demo scope' TYPE 'S'.
        WHEN zif_bd_role_reader=>c_denied.
          MESSAGE 'Role read denied; no result returned' TYPE 'E'.
        WHEN zif_bd_role_reader=>c_unavailable.
          MESSAGE 'Selected scope unavailable; role existence unknown' TYPE 'E'.
        WHEN zif_bd_role_reader=>c_invalid.
          MESSAGE 'Enter exact system, three-digit client and role' TYPE 'E'.
        WHEN OTHERS.
          MESSAGE 'Role read failed; role existence unknown' TYPE 'E'.
      ENDCASE.
      RETURN.
    ENDIF.
    DATA(lo_search) = NEW zcl_bd_role_search( io_provider ).
    IF is_options-client_input IS INITIAL.
      rt_roles = lo_search->find( iv_system = is_options-system_id iv_role = is_options-role_name ).
    ELSE.
      IF strlen( is_options-client_input ) <> 3 OR is_options-client_input CN '0123456789'.
        MESSAGE 'Enter a three-digit client' TYPE 'E'.
      ENDIF.
      rt_roles = lo_search->find( iv_system = is_options-system_id iv_client = CONV #( is_options-client_input ) iv_role = is_options-role_name ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.
