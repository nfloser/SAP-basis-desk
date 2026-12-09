CLASS zcl_bd_selection DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_options,
             mode TYPE c LENGTH 8,
             system_id TYPE zif_bd_types=>ty_role-system_id,
             client_input TYPE c LENGTH 3,
             role_name TYPE zif_bd_types=>ty_role-role_name,
             user_name TYPE zif_bd_types=>ty_assignment-user_name,
             key_date TYPE d,
             right_system TYPE zif_bd_types=>ty_role-system_id,
             right_client TYPE c LENGTH 3,
             target_role TYPE zif_bd_types=>ty_role-role_name,
             request_id TYPE zif_bd_types=>ty_request-request_id,
             demo_audit TYPE abap_bool,
             self_review TYPE abap_bool,
             decision TYPE c LENGTH 1,
             reason TYPE zcl_bd_demo_audit=>ty_reason,
             scopes TYPE zcl_bd_batch_migration=>ty_selection,
           END OF ty_options.
    CLASS-METHODS validate IMPORTING is_options TYPE ty_options
                           RETURNING VALUE(rv_error) TYPE string.
ENDCLASS.

CLASS zcl_bd_selection IMPLEMENTATION.

  METHOD validate.
    CASE is_options-mode.
      WHEN 'LIST' OR 'ASSIGN' OR 'CTS' OR 'CTOBJ' OR 'CTCHK' OR 'BATCH'
        OR 'PLAN' OR 'COMPARE' OR 'USAGE' OR 'MEMBERS'.
      WHEN OTHERS.
        rv_error = 'Unknown report mode'.
        RETURN.
    ENDCASE.
    IF is_options-mode <> 'CTS' AND is_options-mode <> 'CTOBJ'
       AND is_options-mode <> 'CTCHK' AND is_options-request_id IS NOT INITIAL.
      rv_error = 'Clear request field outside transport modes'.
    ELSEIF is_options-mode <> 'BATCH' AND is_options-scopes IS NOT INITIAL.
      rv_error = 'Clear batch scope selection outside batch mode'.
    ELSEIF is_options-demo_audit = abap_true AND is_options-mode <> 'PLAN'.
      rv_error = 'Demo audit is available only in migration preview mode'.
    ELSEIF is_options-demo_audit = abap_false AND ( is_options-self_review = abap_true
        OR is_options-decision IS NOT INITIAL OR is_options-reason IS NOT INITIAL ).
      rv_error = 'Enable demo audit or clear its decision fields'.
    ELSEIF is_options-demo_audit = abap_true AND is_options-decision IS INITIAL
       AND ( is_options-self_review = abap_true OR is_options-reason IS NOT INITIAL ).
      rv_error = 'Choose A or R, or clear actor and reason for submission only'.
    ELSEIF is_options-mode <> 'PLAN' AND is_options-mode <> 'BATCH'
       AND is_options-mode <> 'CTCHK' AND is_options-target_role IS NOT INITIAL.
      rv_error = 'Clear new role field outside migration preview modes'.
    ELSEIF is_options-mode <> 'COMPARE'
       AND ( is_options-right_system IS NOT INITIAL OR is_options-right_client IS NOT INITIAL ).
      rv_error = 'Clear comparison target fields outside comparison mode'.
    ELSEIF is_options-mode <> 'ASSIGN' AND is_options-user_name IS NOT INITIAL.
      rv_error = 'User filter is available only in assignment mode'.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
