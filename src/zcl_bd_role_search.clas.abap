CLASS zcl_bd_role_search DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS constructor IMPORTING io_provider TYPE REF TO zif_bd_inventory.
    METHODS find IMPORTING iv_system TYPE zif_bd_types=>ty_role-system_id OPTIONAL
                           iv_client TYPE zif_bd_types=>ty_role-client_id OPTIONAL
                           iv_role TYPE zif_bd_types=>ty_role-role_name OPTIONAL
                 RETURNING VALUE(rt_roles) TYPE zif_bd_types=>ty_roles.
  PRIVATE SECTION.
    DATA mo_provider TYPE REF TO zif_bd_inventory.
ENDCLASS.

CLASS zcl_bd_role_search IMPLEMENTATION.
  METHOD constructor.
    ASSERT io_provider IS BOUND.
    mo_provider = io_provider.
  ENDMETHOD.
  METHOD find.
    DATA(lt_roles) = mo_provider->list_roles( ).
    LOOP AT lt_roles INTO DATA(ls_role).
      IF iv_system IS NOT INITIAL AND ls_role-system_id <> iv_system.
        CONTINUE.
      ENDIF.
      IF iv_client IS SUPPLIED AND ls_role-client_id <> iv_client.
        CONTINUE.
      ENDIF.
      IF iv_role IS NOT INITIAL AND ls_role-role_name <> iv_role.
        CONTINUE.
      ENDIF.
      APPEND ls_role TO rt_roles.
    ENDLOOP.
    SORT rt_roles BY system_id client_id role_name.
  ENDMETHOD.
ENDCLASS.
