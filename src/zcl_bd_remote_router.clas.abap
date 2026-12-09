CLASS zcl_bd_remote_router DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES zif_bd_role_reader.
    TYPES: BEGIN OF ty_route,
             system_id TYPE zif_bd_role_reader=>ty_query-system_id,
             client_id TYPE zif_bd_role_reader=>ty_query-client_id,
             route_name TYPE zif_bd_remote_transport=>ty_route_name,
           END OF ty_route,
           ty_routes TYPE STANDARD TABLE OF ty_route WITH EMPTY KEY.
    METHODS constructor IMPORTING it_routes TYPE ty_routes
                                  io_transport TYPE REF TO zif_bd_remote_transport.
  PRIVATE SECTION.
    DATA mt_routes TYPE SORTED TABLE OF ty_route WITH UNIQUE KEY system_id client_id.
    DATA mo_transport TYPE REF TO zif_bd_remote_transport.
    DATA mv_config_valid TYPE abap_bool.
    CLASS-METHODS valid_route IMPORTING is_route TYPE ty_route
                              RETURNING VALUE(rv_ok) TYPE abap_bool.
ENDCLASS.

CLASS zcl_bd_remote_router IMPLEMENTATION.
  METHOD valid_route.
    IF zcl_bd_scoped_read=>valid_query( VALUE #( system_id = is_route-system_id
         client_id = is_route-client_id role_name = 'DEMO_CHECK' ) ) = abap_false
       OR is_route-route_name IS INITIAL
       OR is_route-route_name(1) CN 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
       OR is_route-route_name = 'NONE' OR is_route-route_name = 'BACK'
       OR is_route-route_name = 'SELF' OR is_route-route_name = 'DEFAULT'.
      RETURN.
    ENDIF.
    DATA(lv_name) = CONV string( is_route-route_name ).
    rv_ok = xsdbool( lv_name CO 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-' ).
  ENDMETHOD.

  METHOD constructor.
    DATA lt_names TYPE SORTED TABLE OF zif_bd_remote_transport=>ty_route_name
      WITH UNIQUE KEY table_line.
    DATA lt_checked LIKE mt_routes.
    LOOP AT it_routes INTO DATA(ls_route).
      IF valid_route( ls_route ) = abap_false.
        RETURN.
      ENDIF.
      INSERT ls_route-route_name INTO TABLE lt_names.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
      INSERT ls_route INTO TABLE lt_checked.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
    ENDLOOP.
    mt_routes = lt_checked.
    mo_transport = io_transport.
    mv_config_valid = abap_true.
  ENDMETHOD.

  METHOD zif_bd_role_reader~read_role.
    rs_result-query = is_query.
    rs_result-status = zif_bd_role_reader=>c_invalid.
    IF zcl_bd_scoped_read=>valid_query( is_query ) = abap_false.
      RETURN.
    ENDIF.
    rs_result-status = zif_bd_role_reader=>c_error.
    IF mv_config_valid = abap_false OR mo_transport IS NOT BOUND.
      RETURN.
    ENDIF.
    READ TABLE mt_routes INTO DATA(ls_route) WITH TABLE KEY
      system_id = is_query-system_id client_id = is_query-client_id.
    IF sy-subrc <> 0.
      rs_result-status = zif_bd_role_reader=>c_unavailable.
      RETURN.
    ENDIF.
    TRY.
        DATA(ls_reply) = mo_transport->exchange( iv_route = ls_route-route_name is_query = is_query ).
      CATCH cx_root.
        RETURN.
    ENDTRY.
    CASE ls_reply-transport_state.
      WHEN zif_bd_remote_transport=>c_received.
        IF ls_reply-protocol <> zif_bd_remote_transport=>c_protocol
           OR ls_reply-peer_system <> is_query-system_id
           OR ls_reply-peer_client <> is_query-client_id.
          RETURN.
        ENDIF.
        rs_result = zcl_bd_scoped_read=>validate_response(
          is_query = is_query is_response = ls_reply-result ).
      WHEN zif_bd_remote_transport=>c_unavailable.
        IF ls_reply-protocol IS INITIAL AND ls_reply-peer_system IS INITIAL
           AND ls_reply-peer_client IS INITIAL AND ls_reply-result IS INITIAL.
          rs_result-status = zif_bd_role_reader=>c_unavailable.
        ENDIF.
      WHEN OTHERS.
        RETURN.
    ENDCASE.
  ENDMETHOD.
ENDCLASS.
