CLASS zcl_bd_memberships DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_row,
             system_id TYPE zif_bd_types=>ty_role-system_id,
             client_id TYPE zif_bd_types=>ty_role-client_id,
             composite_name TYPE zif_bd_types=>ty_role-role_name,
             member_name TYPE zif_bd_types=>ty_role-role_name,
             parent_status TYPE c LENGTH 12,
             member_status TYPE c LENGTH 12,
           END OF ty_row,
           ty_rows TYPE STANDARD TABLE OF ty_row WITH EMPTY KEY.
    CLASS-METHODS find IMPORTING it_roles TYPE zif_bd_types=>ty_roles
                                 it_links TYPE zif_bd_types=>ty_memberships
                                 iv_role TYPE zif_bd_types=>ty_role-role_name
                                 iv_reverse TYPE abap_bool
                                 iv_system TYPE zif_bd_types=>ty_role-system_id OPTIONAL
                                 iv_client TYPE zif_bd_types=>ty_role-client_id OPTIONAL
                       RETURNING VALUE(rt_rows) TYPE ty_rows.
ENDCLASS.

CLASS zcl_bd_memberships IMPLEMENTATION.
  METHOD find.
    IF iv_role IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT it_links INTO DATA(ls_link).
      IF iv_system IS NOT INITIAL AND ls_link-system_id <> iv_system.
        CONTINUE.
      ENDIF.
      IF iv_client IS SUPPLIED AND ls_link-client_id <> iv_client.
        CONTINUE.
      ENDIF.
      IF iv_reverse = abap_true.
        IF ls_link-member_name <> iv_role.
          CONTINUE.
        ENDIF.
      ELSEIF ls_link-composite_name <> iv_role.
        CONTINUE.
      ENDIF.

      DATA(ls_row) = CORRESPONDING ty_row( ls_link ).
      READ TABLE it_roles INTO DATA(ls_parent) WITH KEY
        system_id = ls_link-system_id client_id = ls_link-client_id
        role_name = ls_link-composite_name.
      IF sy-subrc <> 0.
        ls_row-parent_status = 'MISSING'.
      ELSEIF ls_parent-role_kind <> 'COMPOSITE'.
        ls_row-parent_status = 'WRONG_KIND'.
      ELSE.
        ls_row-parent_status = 'OK'.
      ENDIF.
      READ TABLE it_roles INTO DATA(ls_member) WITH KEY
        system_id = ls_link-system_id client_id = ls_link-client_id
        role_name = ls_link-member_name.
      IF sy-subrc <> 0.
        ls_row-member_status = 'MISSING'.
      ELSEIF ls_member-role_kind <> 'SINGLE'.
        ls_row-member_status = 'WRONG_KIND'.
      ELSE.
        ls_row-member_status = 'OK'.
      ENDIF.
      APPEND ls_row TO rt_rows.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
