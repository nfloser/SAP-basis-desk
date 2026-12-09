CLASS zcl_bd_change_basket DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    CONSTANTS c_limit TYPE i VALUE 50.
    TYPES: BEGIN OF ty_item,
             item_id TYPE i,
             system_id TYPE zif_bd_types=>ty_role-system_id,
             client_id TYPE zif_bd_types=>ty_role-client_id,
             old_role TYPE zif_bd_types=>ty_role-role_name,
             new_role TYPE zif_bd_types=>ty_role-role_name,
             key_date TYPE d,
           END OF ty_item,
           ty_items TYPE STANDARD TABLE OF ty_item WITH EMPTY KEY,
           BEGIN OF ty_row.
             INCLUDE TYPE zcl_bd_migration=>ty_step.
    TYPES:   item_id TYPE i,
           END OF ty_row,
           ty_rows TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.
    METHODS stage IMPORTING is_item TYPE ty_item
                  RETURNING VALUE(rv_id) TYPE i.
    METHODS remove IMPORTING iv_system TYPE zif_bd_types=>ty_role-system_id
                             iv_client TYPE zif_bd_types=>ty_role-client_id
                             iv_old TYPE zif_bd_types=>ty_role-role_name
                   RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS entries RETURNING VALUE(rt_items) TYPE ty_items.
    METHODS clear.
    METHODS preview IMPORTING it_roles TYPE zif_bd_types=>ty_roles
                              it_links TYPE zif_bd_types=>ty_memberships
                              it_assignments TYPE zif_bd_types=>ty_assignments
                    RETURNING VALUE(rt_rows) TYPE ty_rows.
  PRIVATE SECTION.
    DATA mt_items TYPE ty_items.
    DATA mv_last_id TYPE i.
ENDCLASS.

CLASS zcl_bd_change_basket IMPLEMENTATION.
  METHOD stage.
    IF is_item-item_id <> 0 OR is_item-system_id IS INITIAL
       OR is_item-old_role IS INITIAL OR is_item-new_role IS INITIAL
       OR is_item-old_role = is_item-new_role
       OR is_item-old_role CA '*+?' OR is_item-new_role CA '*+?'
       OR zcl_bd_assignments=>valid_date( is_item-key_date ) = abap_false.
      RETURN.
    ENDIF.
    LOOP AT mt_items INTO DATA(ls_item)
      WHERE system_id = is_item-system_id AND client_id = is_item-client_id.
      IF ls_item-old_role = is_item-old_role AND ls_item-new_role = is_item-new_role
         AND ls_item-key_date = is_item-key_date.
        rv_id = ls_item-item_id.
        RETURN.
      ENDIF.
      IF ls_item-old_role = is_item-old_role OR ls_item-new_role = is_item-new_role
         OR ls_item-old_role = is_item-new_role OR ls_item-new_role = is_item-old_role.
        RETURN.
      ENDIF.
    ENDLOOP.
    IF lines( mt_items ) >= c_limit OR mv_last_id = 2147483647.
      RETURN.
    ENDIF.
    DATA(ls_new) = is_item.
    mv_last_id = mv_last_id + 1.
    ls_new-item_id = mv_last_id.
    APPEND ls_new TO mt_items.
    rv_id = ls_new-item_id.
  ENDMETHOD.

  METHOD remove.
    DELETE mt_items WHERE system_id = iv_system AND client_id = iv_client AND old_role = iv_old.
    rv_ok = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.

  METHOD entries.
    rt_items = mt_items.
  ENDMETHOD.

  METHOD clear.
    CLEAR mt_items.
  ENDMETHOD.

  METHOD preview.
    DATA lt_issues TYPE ty_rows.
    DATA lt_held TYPE ty_rows.
    DATA lv_blocked TYPE abap_bool.
    LOOP AT mt_items INTO DATA(ls_item).
      DATA(lt_steps) = zcl_bd_migration=>preview(
        it_roles = it_roles it_links = it_links it_assignments = it_assignments
        iv_system = ls_item-system_id iv_client = ls_item-client_id
        iv_old = ls_item-old_role iv_new = ls_item-new_role iv_date = ls_item-key_date ).
      DATA lv_invalid TYPE abap_bool.
      CLEAR lv_invalid.
      LOOP AT lt_steps INTO DATA(ls_step).
        IF ls_step-status <> 'PREVIEW' AND ls_step-status <> 'REVIEW'
           AND ls_step-status <> 'MANUAL_GATE'.
          lv_invalid = abap_true.
        ENDIF.
      ENDLOOP.
      IF lv_invalid = abap_true OR lt_steps IS INITIAL.
        lv_blocked = abap_true.
        DATA lv_has_issue TYPE abap_bool.
        CLEAR lv_has_issue.
        LOOP AT lt_steps INTO ls_step WHERE status = 'BLOCKED'.
          DATA(ls_issue) = CORRESPONDING ty_row( ls_step ).
          ls_issue-item_id = ls_item-item_id.
          APPEND ls_issue TO lt_issues.
          lv_has_issue = abap_true.
        ENDLOOP.
        IF lv_has_issue = abap_false.
          ls_issue = CORRESPONDING ty_row( ls_item ).
          ls_issue-step_no = 1.
          ls_issue-action = 'CHECK_PREVIEW'.
          ls_issue-status = 'BLOCKED'.
          ls_issue-note = 'Empty or unexpected scoped planner response.'.
          APPEND ls_issue TO lt_issues.
        ENDIF.
      ELSE.
        LOOP AT lt_steps INTO ls_step.
          DATA(ls_row) = CORRESPONDING ty_row( ls_step ).
          ls_row-item_id = ls_item-item_id.
          APPEND ls_row TO rt_rows.
        ENDLOOP.
        DATA(ls_held) = CORRESPONDING ty_row( ls_item ).
        ls_held-step_no = 1.
        ls_held-action = 'CHECK_BASKET'.
        ls_held-status = 'HELD'.
        ls_held-note = 'Another basket item is blocked; all proposals withheld.'.
        APPEND ls_held TO lt_held.
      ENDIF.
    ENDLOOP.
    IF lv_blocked = abap_true.
      rt_rows = lt_issues.
      APPEND LINES OF lt_held TO rt_rows.
      SORT rt_rows BY item_id step_no.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
