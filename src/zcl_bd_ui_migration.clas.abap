CLASS zcl_bd_ui_migration DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    CLASS-METHODS single IMPORTING io_provider TYPE REF TO zif_bd_inventory
                                    is_options TYPE zcl_bd_selection=>ty_options.
    CLASS-METHODS batch IMPORTING io_provider TYPE REF TO zif_bd_inventory
                                    is_options TYPE zcl_bd_selection=>ty_options.
ENDCLASS.

CLASS zcl_bd_ui_migration IMPLEMENTATION.
  METHOD single.
    IF is_options-system_id IS INITIAL OR strlen( is_options-client_input ) <> 3 OR is_options-client_input CN '0123456789'
       OR is_options-role_name IS INITIAL OR is_options-target_role IS INITIAL
       OR zcl_bd_assignments=>valid_date( is_options-key_date ) = abap_false.
      MESSAGE 'Enter explicit system/client, old/new role and valid key date' TYPE 'E'.
    ENDIF.
    DATA(lt_plan) = zcl_bd_migration=>preview(
      it_roles = io_provider->list_roles( )
      it_links = io_provider->list_memberships( )
      it_assignments = io_provider->list_assignments( )
      iv_system = is_options-system_id iv_client = CONV #( is_options-client_input )
      iv_old = is_options-role_name iv_new = is_options-target_role iv_date = is_options-key_date ).
    DATA lo_audit TYPE REF TO zcl_bd_demo_audit.
    IF is_options-demo_audit = abap_true.
      lo_audit = NEW zcl_bd_demo_audit( lt_plan ).
    ENDIF.
    zcl_bd_alv=>show( EXPORTING iv_title = 'BasisDesk - migration PREVIEW only' iv_optimize = abap_true
                      CHANGING ct_table = lt_plan ).
    IF lo_audit IS BOUND.
      IF is_options-decision IS NOT INITIAL.
        DATA(lv_actor) = zcl_bd_demo_audit=>c_reviewer.
        IF is_options-self_review = abap_true.
          lv_actor = zcl_bd_demo_audit=>c_author.
        ENDIF.
        DATA(lt_current_plan) = zcl_bd_migration=>preview(
          it_roles = io_provider->list_roles( )
          it_links = io_provider->list_memberships( )
          it_assignments = io_provider->list_assignments( )
          iv_system = is_options-system_id iv_client = CONV #( is_options-client_input )
          iv_old = is_options-role_name iv_new = is_options-target_role iv_date = is_options-key_date ).
        DATA(lv_decision_ok) = lo_audit->decide(
          it_current = lt_current_plan iv_actor = lv_actor
          iv_decision = is_options-decision iv_reason = is_options-reason ).
        IF lv_decision_ok = abap_false.
          MESSAGE 'Demo decision refused; see history' TYPE 'S' DISPLAY LIKE 'W'.
        ENDIF.
      ENDIF.
      DATA(lt_history) = lo_audit->history( ).
      zcl_bd_alv=>show( EXPORTING iv_title = 'BasisDesk - DEMO audit, not SAP approval' iv_optimize = abap_true
                        CHANGING ct_table = lt_history ).
    ENDIF.
  ENDMETHOD.

  METHOD batch.
    IF is_options-system_id IS NOT INITIAL OR is_options-client_input IS NOT INITIAL.
      MESSAGE 'Use S_SCOPE only for batch system/client selection' TYPE 'E'.
    ENDIF.
    IF is_options-role_name IS INITIAL OR is_options-target_role IS INITIAL
       OR zcl_bd_assignments=>valid_date( is_options-key_date ) = abap_false.
      MESSAGE 'Enter old/new role and valid key date' TYPE 'E'.
    ENDIF.
    DATA lt_batch_scopes TYPE zcl_bd_batch_migration=>ty_scopes.
    DATA lv_scope_error TYPE string.
    zcl_bd_batch_migration=>validate_selection(
      EXPORTING it_selection = is_options-scopes
      IMPORTING et_scopes = lt_batch_scopes ev_error = lv_scope_error ).
    IF lv_scope_error IS NOT INITIAL.
      MESSAGE lv_scope_error TYPE 'E'.
    ENDIF.
    DATA(lt_batch_steps) = zcl_bd_batch_migration=>preview(
      it_roles = io_provider->list_roles( )
      it_links = io_provider->list_memberships( )
      it_assignments = io_provider->list_assignments( )
      it_scopes = lt_batch_scopes iv_old = is_options-role_name iv_new = is_options-target_role iv_date = is_options-key_date ).
    zcl_bd_alv=>show( EXPORTING iv_title = 'BasisDesk - batch PREVIEW only' iv_optimize = abap_true
                      CHANGING ct_table = lt_batch_steps ).
  ENDMETHOD.
ENDCLASS.
