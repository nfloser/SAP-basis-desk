CLASS zcl_bd_gui_explorer DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS show IMPORTING it_roles TYPE zif_bd_types=>ty_roles
                           io_provider TYPE REF TO zif_bd_inventory
                           iv_date TYPE d
                 RETURNING VALUE(rv_ready) TYPE abap_bool.
    METHODS release_controls.
  PRIVATE SECTION.
    DATA mt_roles TYPE zif_bd_types=>ty_roles.
    DATA mt_visible TYPE zif_bd_types=>ty_roles.
    DATA mt_inventory TYPE zif_bd_types=>ty_roles.
    DATA mt_links TYPE zif_bd_types=>ty_memberships.
    DATA mt_assignments TYPE zif_bd_types=>ty_assignments.
    DATA mt_nodes TYPE zcl_bd_landscape=>ty_nodes.
    DATA mt_role_nodes TYPE zcl_bd_landscape=>ty_role_nodes.
    DATA mt_detail TYPE zcl_bd_role_detail=>ty_rows.
    DATA mv_date TYPE d.
    DATA mo_right_split TYPE REF TO cl_gui_splitter_container.
    DATA mo_detail TYPE REF TO cl_salv_table.
    DATA mo_splitter TYPE REF TO cl_gui_splitter_container.
    DATA mo_tree TYPE REF TO cl_gui_simple_tree.
    DATA mo_alv TYPE REF TO cl_salv_table.
    METHODS on_node FOR EVENT node_double_click OF cl_gui_simple_tree
                    IMPORTING node_key.
    METHODS on_menu FOR EVENT node_context_menu_request OF cl_gui_simple_tree
                    IMPORTING node_key menu.
    METHODS on_menu_select FOR EVENT node_context_menu_select OF cl_gui_simple_tree
                           IMPORTING node_key fcode.
    METHODS navigate IMPORTING iv_node TYPE mtreesnode-node_key.
ENDCLASS.

CLASS zcl_bd_gui_explorer IMPLEMENTATION.
  METHOD show.
    IF io_provider IS NOT BOUND OR zcl_bd_assignments=>valid_date( iv_date ) = abap_false.
      RETURN.
    ENDIF.
    IF mo_splitter IS BOUND.
      release_controls( ).
    ENDIF.
    TRY.
        mt_roles = it_roles.
        mt_visible = it_roles.
        mt_inventory = io_provider->list_roles( ).
        mt_links = io_provider->list_memberships( ).
        mt_assignments = io_provider->list_assignments( ).
        mv_date = iv_date.
        zcl_bd_landscape=>role_nodes( EXPORTING it_roles = mt_roles
          IMPORTING et_nodes = mt_nodes et_role_nodes = mt_role_nodes ev_valid = DATA(lv_valid) ).
        IF lv_valid = abap_false.
          RETURN.
        ENDIF.
        CREATE OBJECT mo_splitter
          EXPORTING parent = cl_gui_container=>screen0 rows = 1 columns = 2
          EXCEPTIONS OTHERS = 1.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.

        mo_splitter->set_column_width( id = 1 width = 25 ).
        DATA(lo_left) = mo_splitter->get_container( row = 1 column = 1 ).
        DATA(lo_right) = mo_splitter->get_container( row = 1 column = 2 ).
        CREATE OBJECT mo_tree
          EXPORTING parent = lo_left
                    node_selection_mode = cl_gui_simple_tree=>node_sel_mode_single
          EXCEPTIONS OTHERS = 1.
        IF sy-subrc <> 0.
          release_controls( ).
          RETURN.
        ENDIF.

        mo_tree->add_nodes( EXPORTING table_structure_name = 'MTREESNODE'
                                      node_table = mt_nodes
                            EXCEPTIONS OTHERS = 1 ).
        IF sy-subrc <> 0.
          release_controls( ).
          RETURN.
        ENDIF.

        CREATE OBJECT mo_right_split
          EXPORTING parent = lo_right rows = 2 columns = 1
          EXCEPTIONS OTHERS = 1.
        IF sy-subrc <> 0.
          release_controls( ).
          RETURN.
        ENDIF.
        mo_right_split->set_row_height( id = 1 height = 50 ).
        DATA(lo_top) = mo_right_split->get_container( row = 1 column = 1 ).
        DATA(lo_bottom) = mo_right_split->get_container( row = 2 column = 1 ).

        DATA lt_events TYPE cntl_simple_events.
        lt_events = VALUE #( ( eventid = cl_gui_simple_tree=>eventid_node_double_click
                               appl_event = abap_false )
                             ( eventid = cl_gui_simple_tree=>eventid_node_context_menu_req
                               appl_event = abap_false ) ).
        mo_tree->set_registered_events( EXPORTING events = lt_events EXCEPTIONS OTHERS = 1 ).
        IF sy-subrc <> 0.
          release_controls( ).
          RETURN.
        ENDIF.
        SET HANDLER me->on_node me->on_menu me->on_menu_select FOR mo_tree.
        mo_tree->expand_node( EXPORTING node_key = 'ALL' EXCEPTIONS OTHERS = 1 ).

        TRY.
            cl_salv_table=>factory( EXPORTING r_container = lo_top
                                    IMPORTING r_salv_table = mo_alv
                                    CHANGING t_table = mt_visible ).
            mo_alv->get_display_settings( )->set_list_header( 'BasisDesk - synthetic demo only' ).
            mo_alv->display( ).
            cl_salv_table=>factory( EXPORTING r_container = lo_bottom
                                    IMPORTING r_salv_table = mo_detail
                                    CHANGING t_table = mt_detail ).
            mo_detail->get_display_settings( )->set_list_header( 'Demo role details - select a role' ).
            mo_detail->display( ).
          CATCH cx_salv_msg.
            release_controls( ).
            RETURN.
        ENDTRY.
        cl_gui_cfw=>flush( EXCEPTIONS OTHERS = 1 ).
        IF sy-subrc <> 0.
          release_controls( ).
          RETURN.
        ENDIF.
        rv_ready = abap_true.
      CATCH cx_root.
        release_controls( ).
        rv_ready = abap_false.
    ENDTRY.
  ENDMETHOD.

  METHOD on_node.
    navigate( node_key ).
  ENDMETHOD.

  METHOD on_menu.
    IF menu IS NOT BOUND.
      RETURN.
    ENDIF.
    READ TABLE mt_role_nodes TRANSPORTING NO FIELDS WITH TABLE KEY node_key = node_key.
    IF sy-subrc = 0.
      menu->add_function( fcode = 'BD_DETAIL' text = 'Role details' ).
      menu->add_function( fcode = 'BD_CLIENT' text = 'Show client inventory' ).
    ENDIF.
  ENDMETHOD.

  METHOD on_menu_select.
    READ TABLE mt_role_nodes INTO DATA(ls_role_node) WITH TABLE KEY node_key = node_key.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    CASE fcode.
      WHEN 'BD_DETAIL'.
        navigate( node_key ).
      WHEN 'BD_CLIENT'.
        navigate( CONV mtreesnode-node_key(
          |C:{ ls_role_node-role-system_id }/{ ls_role_node-role-client_id }| ) ).
    ENDCASE.
  ENDMETHOD.

  METHOD navigate.
    IF mo_alv IS NOT BOUND OR mo_detail IS NOT BOUND.
      RETURN.
    ENDIF.
    READ TABLE mt_nodes TRANSPORTING NO FIELDS WITH KEY node_key = iv_node.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    CLEAR mt_detail.
    DATA lv_header TYPE lvc_title.
    lv_header = 'Demo role details - select a role'.
    TRY.
        READ TABLE mt_role_nodes INTO DATA(ls_role_node) WITH TABLE KEY node_key = iv_node.
        IF sy-subrc = 0.
          mt_visible = VALUE #( ( ls_role_node-role ) ).
          mt_detail = zcl_bd_role_detail=>build(
            is_role = ls_role_node-role it_roles = mt_inventory
            it_links = mt_links it_assignments = mt_assignments iv_date = mv_date ).
          lv_header = |Demo details: { ls_role_node-role-system_id }/{ ls_role_node-role-client_id }|.
          IF mt_detail IS INITIAL.
            lv_header = 'Demo details unavailable - inconsistent role or date'.
          ENDIF.
        ELSE.
          mt_visible = zcl_bd_landscape=>scope( it_roles = mt_roles iv_node = iv_node ).
        ENDIF.
        mo_detail->get_display_settings( )->set_list_header( lv_header ).
        mo_detail->refresh( ).
        mo_alv->refresh( ).
        cl_gui_cfw=>flush( EXCEPTIONS OTHERS = 1 ).
        IF sy-subrc <> 0.
          release_controls( ).
          MESSAGE 'Explorer controls unavailable; reopen with P_LIST' TYPE 'S' DISPLAY LIKE 'W'.
        ENDIF.
      CATCH cx_root.
        release_controls( ).
        MESSAGE 'Explorer controls unavailable; reopen with P_LIST' TYPE 'S' DISPLAY LIKE 'W'.
    ENDTRY.
  ENDMETHOD.

  METHOD release_controls.
    IF mo_tree IS BOUND.
      SET HANDLER me->on_node me->on_menu me->on_menu_select FOR mo_tree ACTIVATION abap_false.
      mo_tree->free( EXCEPTIONS OTHERS = 1 ).
    ENDIF.
    IF mo_right_split IS BOUND.
      mo_right_split->free( EXCEPTIONS OTHERS = 1 ).
    ENDIF.
    IF mo_splitter IS BOUND.
      mo_splitter->free( EXCEPTIONS OTHERS = 1 ).
    ENDIF.
    cl_gui_cfw=>flush( EXCEPTIONS OTHERS = 1 ).
    CLEAR: mo_tree, mo_right_split, mo_splitter, mo_alv, mo_detail,
           mt_nodes, mt_role_nodes, mt_visible, mt_roles, mt_inventory,
           mt_links, mt_assignments, mt_detail, mv_date.
  ENDMETHOD.
ENDCLASS.
