CLASS zcl_bd_landscape DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES ty_key TYPE c LENGTH 12.
    TYPES: BEGIN OF ty_node,
             node_key TYPE ty_key,
             relatkey TYPE ty_key,
             text TYPE c LENGTH 30,
             isfolder TYPE abap_bool,
           END OF ty_node,
           ty_nodes TYPE STANDARD TABLE OF ty_node WITH EMPTY KEY.
    TYPES: BEGIN OF ty_role_node,
             node_key TYPE ty_key,
             role TYPE zif_bd_types=>ty_role,
           END OF ty_role_node,
           ty_role_nodes TYPE SORTED TABLE OF ty_role_node WITH UNIQUE KEY node_key.
    CLASS-METHODS role_nodes IMPORTING it_roles TYPE zif_bd_types=>ty_roles
                             EXPORTING et_nodes TYPE ty_nodes
                                       et_role_nodes TYPE ty_role_nodes
                                       ev_valid TYPE abap_bool.
    CLASS-METHODS build IMPORTING it_roles TYPE zif_bd_types=>ty_roles
                        RETURNING VALUE(rt_nodes) TYPE ty_nodes.
    CLASS-METHODS scope IMPORTING it_roles TYPE zif_bd_types=>ty_roles
                                  iv_node TYPE ty_key
                        RETURNING VALUE(rt_roles) TYPE zif_bd_types=>ty_roles.
ENDCLASS.

CLASS zcl_bd_landscape IMPLEMENTATION.
  METHOD role_nodes.
    CLEAR: et_nodes, et_role_nodes, ev_valid.
    DATA lt_roles TYPE zif_bd_types=>ty_roles.
    lt_roles = it_roles.
    SORT lt_roles BY system_id client_id role_name.
    DATA lt_unique TYPE SORTED TABLE OF zif_bd_types=>ty_role
      WITH UNIQUE KEY system_id client_id role_name.
    LOOP AT lt_roles INTO DATA(ls_role).
      IF zcl_bd_scoped_read=>valid_query( VALUE #( system_id = ls_role-system_id
          client_id = ls_role-client_id role_name = ls_role-role_name ) ) = abap_false
         OR ( ls_role-role_kind <> 'SINGLE' AND ls_role-role_kind <> 'COMPOSITE' ).
        RETURN.
      ENDIF.
      INSERT ls_role INTO TABLE lt_unique.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
    ENDLOOP.
    et_nodes = build( lt_roles ).
    LOOP AT et_nodes ASSIGNING FIELD-SYMBOL(<ls_node>) WHERE node_key CP 'C:*'.
      <ls_node>-isfolder = abap_true.
    ENDLOOP.
    DATA lv_index TYPE n LENGTH 10.
    LOOP AT lt_roles INTO ls_role.
      lv_index = lv_index + 1.
      DATA(lv_key) = CONV ty_key( |R:{ lv_index }| ).
      INSERT VALUE #( node_key = lv_key role = ls_role ) INTO TABLE et_role_nodes.
      APPEND VALUE #( node_key = lv_key
        relatkey = |C:{ ls_role-system_id }/{ ls_role-client_id }|
        text = ls_role-role_name ) TO et_nodes.
    ENDLOOP.
    ev_valid = abap_true.
  ENDMETHOD.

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
                        text = lv_system isfolder = abap_true ) TO rt_nodes.
      ENDIF.
      APPEND VALUE #( node_key = |C:{ lv_system }/{ ls_scope-client_id }|
                      relatkey = |S:{ lv_system }|
                      text = ls_scope-client_id ) TO rt_nodes.
    ENDLOOP.
  ENDMETHOD.

  METHOD scope.
    LOOP AT it_roles INTO DATA(ls_role).
      IF iv_node = 'ALL'
        OR iv_node = CONV ty_key( |S:{ ls_role-system_id }| )
        OR iv_node = CONV ty_key( |C:{ ls_role-system_id }/{ ls_role-client_id }| ).
        APPEND ls_role TO rt_roles.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
