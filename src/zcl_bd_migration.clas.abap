CLASS zcl_bd_migration DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_step,
             step_no TYPE i,
             system_id TYPE zif_bd_types=>ty_role-system_id,
             client_id TYPE zif_bd_types=>ty_role-client_id,
             old_role TYPE zif_bd_types=>ty_role-role_name,
             new_role TYPE zif_bd_types=>ty_role-role_name,
             key_date TYPE d,
             action TYPE c LENGTH 24,
             object_name TYPE c LENGTH 30,
             valid_from TYPE d,
             valid_to TYPE d,
             status TYPE c LENGTH 12,
             note TYPE c LENGTH 120,
           END OF ty_step,
           ty_steps TYPE STANDARD TABLE OF ty_step WITH EMPTY KEY.
    CLASS-METHODS preview IMPORTING it_roles TYPE zif_bd_types=>ty_roles
                                    it_links TYPE zif_bd_types=>ty_memberships
                                    it_assignments TYPE zif_bd_types=>ty_assignments
                                    iv_system TYPE zif_bd_types=>ty_role-system_id
                                    iv_client TYPE zif_bd_types=>ty_role-client_id
                                    iv_old TYPE zif_bd_types=>ty_role-role_name
                                    iv_new TYPE zif_bd_types=>ty_role-role_name
                                    iv_date TYPE d
                          RETURNING VALUE(rt_steps) TYPE ty_steps.
ENDCLASS.

CLASS zcl_bd_migration IMPLEMENTATION.
  METHOD preview.
    DATA lv_source_count TYPE i.
    DATA lv_source_kind TYPE zif_bd_types=>ty_role-role_kind.
    DATA lv_target_count TYPE i.
    LOOP AT it_roles INTO DATA(ls_role)
      WHERE system_id = iv_system AND client_id = iv_client.
      IF ls_role-role_name = iv_old.
        lv_source_count = lv_source_count + 1.
        lv_source_kind = ls_role-role_kind.
      ENDIF.
      IF ls_role-role_name = iv_new.
        lv_target_count = lv_target_count + 1.
      ENDIF.
    ENDLOOP.

    IF iv_system IS INITIAL OR iv_old IS INITIAL OR iv_new IS INITIAL
       OR iv_old = iv_new OR zcl_bd_assignments=>valid_date( iv_date ) = abap_false.
      APPEND VALUE #( action = 'CHECK_INPUT' status = 'BLOCKED'
        note = 'Specify a system, distinct role names and a valid key date.' ) TO rt_steps.
    ENDIF.
    IF lv_source_count <> 1 OR lv_source_kind <> 'SINGLE'.
      APPEND VALUE #( action = 'CHECK_SOURCE' object_name = iv_old status = 'BLOCKED'
        note = 'Exactly one existing single source role is required in this scope.' ) TO rt_steps.
    ENDIF.
    IF lv_target_count > 0.
      APPEND VALUE #( action = 'CHECK_TARGET' object_name = iv_new status = 'BLOCKED'
        note = 'Target role already exists in this scope; do not overwrite.' ) TO rt_steps.
    ENDIF.

    LOOP AT it_links INTO DATA(ls_link)
      WHERE system_id = iv_system AND client_id = iv_client.
      IF ls_link-composite_name = iv_old OR ls_link-composite_name = iv_new
         OR ls_link-member_name = iv_new.
        APPEND VALUE #( action = 'CHECK_MEMBERSHIP' object_name = ls_link-composite_name
          status = 'BLOCKED' note = 'Unexpected source parent or existing target reference.' ) TO rt_steps.
      ELSEIF ls_link-member_name = iv_old.
        DATA lv_parent_count TYPE i.
        DATA lv_parent_kind TYPE zif_bd_types=>ty_role-role_kind.
        CLEAR: lv_parent_count, lv_parent_kind.
        LOOP AT it_roles INTO ls_role
          WHERE system_id = iv_system AND client_id = iv_client
            AND role_name = ls_link-composite_name.
          lv_parent_count = lv_parent_count + 1.
          lv_parent_kind = ls_role-role_kind.
        ENDLOOP.
        IF lv_parent_count <> 1 OR lv_parent_kind <> 'COMPOSITE'.
          APPEND VALUE #( action = 'CHECK_MEMBERSHIP' object_name = ls_link-composite_name
            status = 'BLOCKED' note = 'Missing or ambiguous composite parent in this scope.' ) TO rt_steps.
        ENDIF.
      ENDIF.
    ENDLOOP.

    LOOP AT it_assignments INTO DATA(ls_assign)
      WHERE system_id = iv_system AND client_id = iv_client.
      IF ls_assign-role_name = iv_new.
        APPEND VALUE #( action = 'CHECK_ASSIGNMENT' object_name = ls_assign-user_name
          status = 'BLOCKED' note = 'Existing target assignment reference; investigate.' ) TO rt_steps.
      ELSEIF ls_assign-role_name = iv_old.
        IF ls_assign-user_name IS INITIAL
           OR zcl_bd_assignments=>valid_date( ls_assign-valid_from ) = abap_false
           OR zcl_bd_assignments=>valid_date( ls_assign-valid_to ) = abap_false
           OR ls_assign-valid_from > ls_assign-valid_to
           OR ( ls_assign-origin <> 'DIRECT' AND ls_assign-origin <> 'COMPOSITE' ).
          APPEND VALUE #( action = 'CHECK_ASSIGNMENT' object_name = ls_assign-user_name
            valid_from = ls_assign-valid_from valid_to = ls_assign-valid_to
            status = 'BLOCKED' note = 'Invalid user, dates or assignment origin; investigate.' ) TO rt_steps.
        ENDIF.
      ENDIF.
    ENDLOOP.

    IF rt_steps IS INITIAL.
      APPEND VALUE #( action = 'COPY_ROLE' object_name = iv_new status = 'PREVIEW'
        note = 'Proposed copy only; compare authorization content and organizational levels.' ) TO rt_steps.
      APPEND VALUE #( action = 'GENERATE_PROFILE' object_name = iv_new status = 'MANUAL_GATE'
        note = 'Verify generated profile and role maintenance status in approved SAP process.' ) TO rt_steps.
      LOOP AT it_links INTO ls_link
        WHERE system_id = iv_system AND client_id = iv_client AND member_name = iv_old.
        APPEND VALUE #( action = 'ADD_MEMBERSHIP' object_name = ls_link-composite_name
          status = 'PREVIEW' note = 'Add new role without removing old role.' ) TO rt_steps.
      ENDLOOP.
      LOOP AT it_assignments INTO ls_assign
        WHERE system_id = iv_system AND client_id = iv_client AND role_name = iv_old.
        DATA ls_step TYPE ty_step.
        CLEAR ls_step.
        ls_step-object_name = ls_assign-user_name.
        ls_step-valid_from = ls_assign-valid_from.
        ls_step-valid_to = ls_assign-valid_to.
        IF ls_assign-origin = 'COMPOSITE'.
          ls_step-action = 'REVIEW_INHERITED'.
          ls_step-status = 'REVIEW'.
          ls_step-note = 'Verify actual parent and user comparison; never copy as direct assignment.'.
        ELSEIF ls_assign-valid_to < iv_date.
          ls_step-action = 'REVIEW_HISTORY'.
          ls_step-status = 'REVIEW'.
          ls_step-note = 'Expired direct assignment: retain historical evidence; do not reactivate.'.
        ELSE.
          ls_step-action = 'ADD_DIRECT'.
          ls_step-status = 'PREVIEW'.
          ls_step-note = 'Preserve original validity interval; verify target and local approval.'.
        ENDIF.
        APPEND ls_step TO rt_steps.
      ENDLOOP.
      APPEND VALUE #( action = 'VERIFY_NEW' status = 'MANUAL_GATE'
        note = 'Reconcile scope, membership, direct and inherited access; verify user comparison.' ) TO rt_steps.
      APPEND VALUE #( action = 'CTS_CREATE_VERIFY' status = 'MANUAL_GATE'
        note = 'Confirm approved creation transport and target checks where applicable.' ) TO rt_steps.
      APPEND VALUE #( action = 'CTS_DELETE_PREPARE' status = 'MANUAL_GATE'
        note = 'Capture old role on approved deletion transport BEFORE deleting; verify applicability.' ) TO rt_steps.
      APPEND VALUE #( action = 'RETIRE_OLD_LINKS' object_name = iv_old status = 'MANUAL_GATE'
        note = 'Only after replacement verified; reconcile old links, validity and approved transport sequence.' ) TO rt_steps.
      APPEND VALUE #( action = 'DELETE_OLD_ROLE' object_name = iv_old status = 'MANUAL_GATE'
        note = 'Requires explicit approval, dependency recheck and prepared deletion transport.' ) TO rt_steps.
      APPEND VALUE #( action = 'CTS_DELETE_VERIFY' status = 'MANUAL_GATE'
        note = 'Approved release/import and final target checks; no automatic transport execution.' ) TO rt_steps.
    ENDIF.

    DATA lv_index TYPE i.
    LOOP AT rt_steps ASSIGNING FIELD-SYMBOL(<ls_step>).
      lv_index = lv_index + 1.
      <ls_step>-step_no = lv_index.
      <ls_step>-system_id = iv_system.
      <ls_step>-client_id = iv_client.
      <ls_step>-old_role = iv_old.
      <ls_step>-new_role = iv_new.
      <ls_step>-key_date = iv_date.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
