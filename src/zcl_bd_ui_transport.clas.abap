CLASS zcl_bd_ui_transport DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    CLASS-METHODS run IMPORTING io_provider TYPE REF TO zif_bd_inventory
                                    is_options TYPE zcl_bd_selection=>ty_options.
ENDCLASS.

CLASS zcl_bd_ui_transport IMPLEMENTATION.
  METHOD run.
    IF ( is_options-system_id IS INITIAL AND is_options-client_input IS NOT INITIAL )
       OR ( is_options-system_id IS NOT INITIAL AND is_options-client_input IS INITIAL ).
      MESSAGE 'Enter both source system and client or leave both empty' TYPE 'E'.
    ENDIF.
    DATA lv_ct_client TYPE zif_bd_types=>ty_role-client_id.
    IF is_options-system_id IS NOT INITIAL.
      IF strlen( is_options-client_input ) <> 3 OR is_options-client_input CN '0123456789'.
        MESSAGE 'Enter a three-digit client' TYPE 'E'.
      ENDIF.
      lv_ct_client = is_options-client_input.
    ENDIF.
    DATA(lt_requests) = io_provider->list_requests( ).
    DATA(lt_ct_objects) = io_provider->list_cts_objects( ).
    DATA(lt_imports) = io_provider->list_imports( ).
    IF is_options-mode = 'CTS'.
      IF is_options-role_name IS NOT INITIAL.
        MESSAGE 'Role filter is available in transport object or check mode' TYPE 'E'.
      ENDIF.
      DATA lt_overview TYPE zcl_bd_transport=>ty_overviews.
      IF is_options-system_id IS INITIAL.
        lt_overview = zcl_bd_transport=>overview(
          it_requests = lt_requests it_imports = lt_imports iv_request = is_options-request_id ).
      ELSE.
        lt_overview = zcl_bd_transport=>overview(
          it_requests = lt_requests it_imports = lt_imports iv_request = is_options-request_id
          iv_system = is_options-system_id iv_client = lv_ct_client ).
      ENDIF.
      IF lt_overview IS INITIAL.
        MESSAGE 'No matching synthetic transport requests' TYPE 'S'.
      ENDIF.
      zcl_bd_alv=>show( EXPORTING iv_title = 'BasisDesk - DEMO transport inventory' iv_optimize = abap_true
                        CHANGING ct_table = lt_overview ).
    ELSEIF is_options-mode = 'CTOBJ'.
      DATA lt_object_rows TYPE STANDARD TABLE OF zif_bd_types=>ty_cts_object WITH EMPTY KEY.
      IF is_options-system_id IS INITIAL.
        lt_object_rows = zcl_bd_transport=>objects(
          it_objects = lt_ct_objects iv_request = is_options-request_id iv_role = is_options-role_name ).
      ELSE.
        lt_object_rows = zcl_bd_transport=>objects(
          it_objects = lt_ct_objects iv_request = is_options-request_id iv_role = is_options-role_name
          iv_system = is_options-system_id iv_client = lv_ct_client ).
      ENDIF.
      IF lt_object_rows IS INITIAL.
        MESSAGE 'No matching synthetic transport objects' TYPE 'S'.
      ENDIF.
      zcl_bd_alv=>show( EXPORTING iv_title = 'BasisDesk - DEMO transport objects' iv_optimize = abap_true
                        CHANGING ct_table = lt_object_rows ).
    ELSE.
      IF is_options-system_id IS INITIAL OR is_options-request_id IS INITIAL OR is_options-role_name IS INITIAL OR is_options-target_role IS INITIAL.
        MESSAGE 'Enter source scope, deletion request and old/new role' TYPE 'E'.
      ENDIF.
      DATA(lt_ct_checks) = zcl_bd_transport=>check_delete(
        it_requests = lt_requests it_objects = lt_ct_objects it_imports = lt_imports
        iv_system = is_options-system_id iv_client = lv_ct_client iv_request = is_options-request_id
        iv_old = is_options-role_name iv_new = is_options-target_role ).
      zcl_bd_alv=>show( EXPORTING iv_title = 'BasisDesk - DEMO import evidence only' iv_optimize = abap_true
                        CHANGING ct_table = lt_ct_checks ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.
