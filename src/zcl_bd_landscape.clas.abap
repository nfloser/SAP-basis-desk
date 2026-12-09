CLASS zcl_bd_landscape DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES ty_nodes TYPE STANDARD TABLE OF mtreesnode WITH EMPTY KEY.
    CLASS-METHODS build IMPORTING it_roles TYPE zif_bd_types=>ty_roles
                        RETURNING VALUE(rt_nodes) TYPE ty_nodes.
    CLASS-METHODS scope IMPORTING it_roles TYPE zif_bd_types=>ty_roles
                                  iv_node TYPE mtreesnode-node_key
                        RETURNING VALUE(rt_roles) TYPE zif_bd_types=>ty_roles.
ENDCLASS.

CLASS zcl_bd_landscape IMPLEMENTATION.
  METHOD build.
    DATA lt_scopes TYPE SORTED TABLE OF zif_bd_types=>ty_role WITH UNIQUE KEY system_id client_id.
    DATA lv_system TYPE zif_bd_types=>ty_role-system_id.

    APPEND VALUE #( node_key = 'ALL' text = 'All matching roles'
                    isfolder = abap_true ) TO rt_nodes.
    LOOP AT it_roles INTO DATA(ls_role).
      INSERT ls_role INTO TABLE lt_scopes.
    ENDLOOP.

    LOOP AT lt_scopes INTO DATA(ls_scope).
      IF lv_system <> ls_scope-system_id.
        lv_system = ls_scope-system_id.
        APPEND VALUE #( node_key = |S:{ lv_system }| relatkey = 'ALL'
                        relatship = cl_gui_simple_tree=>relat_last_child
                        text = lv_system isfolder = abap_true ) TO rt_nodes.
      ENDIF.
      APPEND VALUE #( node_key = |C:{ lv_system }/{ ls_scope-client_id }|
                      relatkey = |S:{ lv_system }|
                      relatship = cl_gui_simple_tree=>relat_last_child
                      text = ls_scope-client_id ) TO rt_nodes.
    ENDLOOP.
  ENDMETHOD.

  METHOD scope.
    LOOP AT it_roles INTO DATA(ls_role).
      IF iv_node = 'ALL'
        OR iv_node = CONV mtreesnode-node_key( |S:{ ls_role-system_id }| )
        OR iv_node = CONV mtreesnode-node_key( |C:{ ls_role-system_id }/{ ls_role-client_id }| ).
        APPEND ls_role TO rt_roles.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
