CLASS zcl_bd_batch_migration DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES ty_scope_key TYPE c LENGTH 7.
    TYPES ty_selection TYPE RANGE OF ty_scope_key.
    TYPES ty_scopes TYPE SORTED TABLE OF ty_scope_key WITH UNIQUE KEY table_line.
    CLASS-METHODS validate_selection
      IMPORTING it_selection TYPE ty_selection
      EXPORTING et_scopes TYPE ty_scopes ev_error TYPE string.
    CLASS-METHODS preview
      IMPORTING it_roles TYPE zif_bd_types=>ty_roles
                it_links TYPE zif_bd_types=>ty_memberships
                it_assignments TYPE zif_bd_types=>ty_assignments
                it_scopes TYPE ty_scopes
                iv_old TYPE zif_bd_types=>ty_role-role_name
                iv_new TYPE zif_bd_types=>ty_role-role_name
                iv_date TYPE d
      RETURNING VALUE(rt_steps) TYPE zcl_bd_migration=>ty_steps.
  PRIVATE SECTION.
    CLASS-METHODS valid_scope
      IMPORTING iv_scope TYPE ty_scope_key
      RETURNING VALUE(rv_valid) TYPE abap_bool.
ENDCLASS.

CLASS zcl_bd_batch_migration IMPLEMENTATION.
  METHOD valid_scope.
    rv_valid = abap_false.
    IF strlen( iv_scope ) <> 7 OR iv_scope+3(1) <> '/'
       OR iv_scope(1) CN 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
       OR iv_scope+1(2) CN 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
       OR iv_scope+4(3) CN '0123456789'.
      RETURN.
    ENDIF.
    rv_valid = abap_true.
  ENDMETHOD.

  METHOD validate_selection.
    CLEAR: et_scopes, ev_error.
    IF it_selection IS INITIAL.
      ev_error = 'Select at least one exact SID/client pair.'.
      RETURN.
    ENDIF.
    LOOP AT it_selection INTO DATA(ls_selection).
      IF ls_selection-sign <> 'I' OR ls_selection-option <> 'EQ'
         OR ls_selection-high IS NOT INITIAL
         OR valid_scope( ls_selection-low ) = abap_false.
        CLEAR et_scopes.
        ev_error = 'Use exact included SID/NNN pairs only; no patterns or ranges.'.
        RETURN.
      ENDIF.
      INSERT ls_selection-low INTO TABLE et_scopes.
    ENDLOOP.
  ENDMETHOD.

  METHOD preview.
    IF it_scopes IS INITIAL.
      APPEND VALUE #( step_no = 1 old_role = iv_old new_role = iv_new key_date = iv_date
        action = 'CHECK_SCOPE' status = 'BLOCKED' note = 'No explicit scopes selected.' ) TO rt_steps.
      RETURN.
    ENDIF.
    DATA lt_diagnostics TYPE zcl_bd_migration=>ty_steps.
    DATA lt_held TYPE zcl_bd_migration=>ty_steps.
    DATA lv_blocked TYPE abap_bool.
    LOOP AT it_scopes INTO DATA(lv_scope).
      DATA lv_system TYPE zif_bd_types=>ty_role-system_id.
      DATA lv_client TYPE zif_bd_types=>ty_role-client_id.
      CLEAR: lv_system, lv_client.
      IF valid_scope( lv_scope ) = abap_false.
        lv_blocked = abap_true.
        APPEND VALUE #( old_role = iv_old new_role = iv_new key_date = iv_date
          object_name = lv_scope action = 'CHECK_SCOPE' status = 'BLOCKED'
          note = 'Malformed scope; no proposal generated.' ) TO lt_diagnostics.
        CONTINUE.
      ENDIF.
      lv_system = lv_scope(3).
      lv_client = lv_scope+4(3).
      DATA(lt_scope_steps) = zcl_bd_migration=>preview(
        it_roles = it_roles it_links = it_links it_assignments = it_assignments
        iv_system = lv_system iv_client = lv_client
        iv_old = iv_old iv_new = iv_new iv_date = iv_date ).
      DATA lv_scope_blocked TYPE abap_bool.
      CLEAR lv_scope_blocked.
      LOOP AT lt_scope_steps INTO DATA(ls_scope_step).
        IF ls_scope_step-status <> 'PREVIEW' AND ls_scope_step-status <> 'REVIEW'
           AND ls_scope_step-status <> 'MANUAL_GATE'.
          lv_scope_blocked = abap_true.
        ENDIF.
      ENDLOOP.
      IF lv_scope_blocked = abap_true OR lt_scope_steps IS INITIAL.
        lv_blocked = abap_true.
        IF lt_scope_steps IS INITIAL.
          APPEND VALUE #( system_id = lv_system client_id = lv_client old_role = iv_old
            new_role = iv_new key_date = iv_date action = 'CHECK_SCOPE' status = 'BLOCKED'
            note = 'No scoped preview produced; investigate.' ) TO lt_diagnostics.
        ELSE.
          LOOP AT lt_scope_steps INTO DATA(ls_step).
            IF ls_step-status = 'BLOCKED'.
              APPEND ls_step TO lt_diagnostics.
            ELSEIF ls_step-status <> 'PREVIEW' AND ls_step-status <> 'REVIEW'
                   AND ls_step-status <> 'MANUAL_GATE'.
              APPEND VALUE #( system_id = lv_system client_id = lv_client old_role = iv_old
                new_role = iv_new key_date = iv_date action = 'CHECK_SCOPE' status = 'BLOCKED'
                note = 'Unexpected scoped planner status; investigate.' ) TO lt_diagnostics.
            ENDIF.
          ENDLOOP.
        ENDIF.
      ELSE.
        APPEND LINES OF lt_scope_steps TO rt_steps.
        APPEND VALUE #( system_id = lv_system client_id = lv_client old_role = iv_old
          new_role = iv_new key_date = iv_date action = 'CHECK_SCOPE' status = 'HELD'
          note = 'Another selected scope is blocked; no proposed changes shown.' ) TO lt_held.
      ENDIF.
    ENDLOOP.
    IF lv_blocked = abap_true.
      rt_steps = lt_diagnostics.
      APPEND LINES OF lt_held TO rt_steps.
      SORT rt_steps STABLE BY system_id client_id object_name action.
    ENDIF.
    DATA lv_index TYPE i.
    LOOP AT rt_steps ASSIGNING FIELD-SYMBOL(<ls_step>).
      lv_index = lv_index + 1.
      <ls_step>-step_no = lv_index.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
