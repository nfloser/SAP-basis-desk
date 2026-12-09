CLASS zcl_bd_gui_explorer DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS show IMPORTING it_roles TYPE zif_bd_types=>ty_roles
                 RETURNING VALUE(rv_ready) TYPE abap_bool.
    METHODS release_controls.
  PRIVATE SECTION.
    DATA mt_roles TYPE zif_bd_types=>ty_roles.
    DATA mt_visible TYPE zif_bd_types=>ty_roles.
    DATA mo_splitter TYPE REF TO cl_gui_splitter_container.
    DATA mo_tree TYPE REF TO cl_gui_simple_tree.
    DATA mo_alv TYPE REF TO cl_salv_table.
    METHODS on_node FOR EVENT node_double_click OF cl_gui_simple_tree
                    IMPORTING node_key.
ENDCLASS.

CLASS zcl_bd_gui_explorer IMPLEMENTATION.
  METHOD show.
    mt_roles = it_roles.
    mt_visible = it_roles.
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

    DATA(lt_nodes) = zcl_bd_landscape=>build( mt_roles ).
    mo_tree->add_nodes( EXPORTING table_structure_name = 'MTREESNODE'
                                  node_table = lt_nodes
                        EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      release_controls( ).
      RETURN.
    ENDIF.

    DATA lt_events TYPE cntl_simple_events.
    lt_events = VALUE #( ( eventid = cl_gui_simple_tree=>eventid_node_double_click
                           appl_event = abap_false ) ).
    mo_tree->set_registered_events( EXPORTING events = lt_events EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      release_controls( ).
      RETURN.
    ENDIF.
    SET HANDLER me->on_node FOR mo_tree.
    mo_tree->expand_node( EXPORTING node_key = 'ALL' EXCEPTIONS OTHERS = 1 ).

    TRY.
        cl_salv_table=>factory( EXPORTING r_container = lo_right
                                IMPORTING r_salv_table = mo_alv
                                CHANGING t_table = mt_visible ).
        mo_alv->get_display_settings( )->set_list_header( 'BasisDesk - synthetic demo only' ).
        mo_alv->display( ).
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
  ENDMETHOD.

  METHOD on_node.
    mt_visible = zcl_bd_landscape=>scope( it_roles = mt_roles iv_node = node_key ).
    mo_alv->refresh( ).
  ENDMETHOD.

  METHOD release_controls.
    IF mo_tree IS BOUND.
      SET HANDLER me->on_node FOR mo_tree ACTIVATION abap_false.
      mo_tree->free( EXCEPTIONS OTHERS = 1 ).
    ENDIF.
    IF mo_splitter IS BOUND.
      mo_splitter->free( EXCEPTIONS OTHERS = 1 ).
    ENDIF.
    cl_gui_cfw=>flush( EXCEPTIONS OTHERS = 1 ).
    CLEAR: mo_tree, mo_splitter, mo_alv.
  ENDMETHOD.
ENDCLASS.
