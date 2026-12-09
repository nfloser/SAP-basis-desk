CLASS zcl_bd_role_detail DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_row,
             system_id TYPE zif_bd_types=>ty_role-system_id,
             client_id TYPE zif_bd_types=>ty_role-client_id,
             role_name TYPE zif_bd_types=>ty_role-role_name,
             role_kind TYPE zif_bd_types=>ty_role-role_kind,
             key_date TYPE d,
             category TYPE c LENGTH 12,
             related_role TYPE zif_bd_types=>ty_role-role_name,
             user_name TYPE zif_bd_types=>ty_assignment-user_name,
             origin TYPE zif_bd_types=>ty_assignment-origin,
             valid_from TYPE d,
             valid_to TYPE d,
             status TYPE c LENGTH 12,
             compare_side TYPE c LENGTH 5,
             difference TYPE c LENGTH 12,
           END OF ty_row,
           ty_rows TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.
    CLASS-METHODS build IMPORTING is_role TYPE zif_bd_types=>ty_role
                                 it_roles TYPE zif_bd_types=>ty_roles
                                 it_links TYPE zif_bd_types=>ty_memberships
                                 it_assignments TYPE zif_bd_types=>ty_assignments
                                 iv_date TYPE d
                       RETURNING VALUE(rt_rows) TYPE ty_rows.
    CLASS-METHODS build_pair IMPORTING it_selected TYPE zif_bd_types=>ty_roles
                                      it_roles TYPE zif_bd_types=>ty_roles
                                      it_links TYPE zif_bd_types=>ty_memberships
                                      it_assignments TYPE zif_bd_types=>ty_assignments
                                      iv_date TYPE d
                            RETURNING VALUE(rt_rows) TYPE ty_rows.
ENDCLASS.

CLASS zcl_bd_role_detail IMPLEMENTATION.
  METHOD build_pair.
    IF lines( it_selected ) <> 2.
      RETURN.
    ENDIF.
    DATA(ls_first) = it_selected[ 1 ].
    DATA(ls_second) = it_selected[ 2 ].
    IF ls_first-system_id = ls_second-system_id
       AND ls_first-client_id = ls_second-client_id
       AND ls_first-role_name = ls_second-role_name.
      RETURN.
    ENDIF.
    DATA lt_combined TYPE ty_rows.
    LOOP AT it_selected INTO DATA(ls_role).
      DATA(lt_rows) = build( is_role = ls_role it_roles = it_roles
        it_links = it_links it_assignments = it_assignments iv_date = iv_date ).
      IF lt_rows IS INITIAL.
        RETURN.
      ENDIF.
      APPEND LINES OF lt_rows TO lt_combined.
    ENDLOOP.
    rt_rows = lt_combined.
  ENDMETHOD.

  METHOD build.
    IF is_role-system_id IS INITIAL OR is_role-role_name IS INITIAL
       OR zcl_bd_assignments=>valid_date( iv_date ) = abap_false.
      RETURN.
    ENDIF.
    DATA lv_matches TYPE i.
    LOOP AT it_roles INTO DATA(ls_role)
      WHERE system_id = is_role-system_id AND client_id = is_role-client_id
        AND role_name = is_role-role_name.
      IF ls_role <> is_role.
        RETURN.
      ENDIF.
      lv_matches = lv_matches + 1.
    ENDLOOP.
    IF lv_matches <> 1.
      RETURN.
    ENDIF.
    DATA(ls_base) = CORRESPONDING ty_row( is_role ).
    ls_base-key_date = iv_date.
    DATA(ls_summary) = ls_base.
    ls_summary-category = 'ROLE'.
    ls_summary-status = 'DEMO'.
    APPEND ls_summary TO rt_rows.
    DATA(lt_members) = zcl_bd_memberships=>find(
      it_roles = it_roles it_links = it_links iv_role = is_role-role_name
      iv_reverse = abap_false iv_system = is_role-system_id iv_client = is_role-client_id ).
    LOOP AT lt_members INTO DATA(ls_member).
      DATA(ls_row) = ls_base.
      ls_row-category = 'MEMBER'.
      ls_row-related_role = ls_member-member_name.
      ls_row-status = ls_member-member_status.
      IF ls_member-parent_status <> 'OK'.
        ls_row-status = ls_member-parent_status.
      ENDIF.
      APPEND ls_row TO rt_rows.
    ENDLOOP.
    DATA(lt_usage) = zcl_bd_memberships=>find(
      it_roles = it_roles it_links = it_links iv_role = is_role-role_name
      iv_reverse = abap_true iv_system = is_role-system_id iv_client = is_role-client_id ).
    LOOP AT lt_usage INTO ls_member.
      ls_row = ls_base.
      ls_row-category = 'WHERE_USED'.
      ls_row-related_role = ls_member-composite_name.
      ls_row-status = ls_member-parent_status.
      IF ls_member-member_status <> 'OK'.
        ls_row-status = ls_member-member_status.
      ENDIF.
      APPEND ls_row TO rt_rows.
    ENDLOOP.
    DATA(lt_assignments) = zcl_bd_assignments=>find(
      it_roles = it_roles it_assignments = it_assignments iv_as_of = iv_date
      iv_role = is_role-role_name iv_system = is_role-system_id iv_client = is_role-client_id ).
    LOOP AT lt_assignments INTO DATA(ls_assignment).
      ls_row = ls_base.
      ls_row-category = 'ASSIGNMENT'.
      ls_row-user_name = ls_assignment-user_name.
      ls_row-origin = ls_assignment-origin.
      ls_row-valid_from = ls_assignment-valid_from.
      ls_row-valid_to = ls_assignment-valid_to.
      ls_row-status = ls_assignment-validity.
      APPEND ls_row TO rt_rows.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
