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
    DATA mt_nodes TYPE zcl_bd_gui_drag=>ty_native_nodes.
    DATA mt_role_nodes TYPE zcl_bd_landscape=>ty_role_nodes.
    DATA mt_detail TYPE zcl_bd_role_detail=>ty_rows.
    DATA mv_date TYPE d.
    DATA mo_workspace TYPE REF TO zcl_bd_role_workspace.
    DATA mo_navigation TYPE REF TO zcl_bd_navigation.
    DATA mo_toolbar TYPE REF TO cl_gui_toolbar.
    DATA mo_basket TYPE REF TO zcl_bd_gui_basket.
    DATA mo_drag TYPE REF TO zcl_bd_gui_drag.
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
    METHODS navigate IMPORTING iv_node TYPE mtreesnode-node_key
                               iv_delta TYPE i DEFAULT 0.
    METHODS on_toolbar FOR EVENT function_selected OF cl_gui_toolbar
                       IMPORTING fcode.
    METHODS refresh_toolbar RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS inspect_pair IMPORTING iv_diff TYPE abap_bool DEFAULT abap_false.
    METHODS refresh_views IMPORTING iv_header TYPE lvc_title.
    METHODS toolbar_failed.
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
        mo_workspace = NEW zcl_bd_role_workspace( ).
        DATA lt_model_nodes TYPE zcl_bd_landscape=>ty_nodes.
        zcl_bd_landscape=>role_nodes( EXPORTING it_roles = mt_roles
          IMPORTING et_nodes = lt_model_nodes et_role_nodes = mt_role_nodes ev_valid = DATA(lv_valid) ).
        IF lv_valid = abap_false.
          release_controls( ).
          RETURN.
        ENDIF.
        CLEAR mt_nodes.
        LOOP AT lt_model_nodes INTO DATA(ls_model).
          DATA(ls_native) = CORRESPONDING mtreesnode( ls_model ).
          IF ls_native-relatkey IS NOT INITIAL.
            ls_native-relatship = cl_gui_simple_tree=>relat_last_child.
          ENDIF.
          APPEND ls_native TO mt_nodes.
        ENDLOOP.
        DATA lt_keys TYPE zcl_bd_navigation=>ty_keys.
        DATA lt_role_keys TYPE zcl_bd_navigation=>ty_keys.
        LOOP AT mt_nodes INTO DATA(ls_node).
          APPEND CONV #( ls_node-node_key ) TO lt_keys.
        ENDLOOP.
        LOOP AT mt_role_nodes INTO DATA(ls_map).
          APPEND CONV #( ls_map-node_key ) TO lt_role_keys.
        ENDLOOP.
        mo_navigation = NEW zcl_bd_navigation( it_nodes = lt_keys it_roles = lt_role_keys ).
        mo_navigation->record( 'ALL' ).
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

        mo_drag = NEW zcl_bd_gui_drag( ).
        mo_drag->prepare( EXPORTING io_tree = mo_tree it_roles = mt_role_nodes
                          IMPORTING ev_ok = DATA(lv_drag_ready)
                          CHANGING ct_nodes = mt_nodes ).
        IF lv_drag_ready = abap_false.
          CLEAR mo_drag.
        ENDIF.
        mo_tree->add_nodes( EXPORTING table_structure_name = 'MTREESNODE'
                                      node_table = mt_nodes
                            EXCEPTIONS OTHERS = 1 ).
        IF sy-subrc <> 0.
          release_controls( ).
          RETURN.
        ENDIF.

        CREATE OBJECT mo_right_split
          EXPORTING parent = lo_right rows = 4 columns = 1
          EXCEPTIONS OTHERS = 1.
        IF sy-subrc <> 0.
          release_controls( ).
          RETURN.
        ENDIF.
        mo_right_split->set_row_height( id = 1 height = 12 ).
        mo_right_split->set_row_height( id = 2 height = 28 ).
        mo_right_split->set_row_height( id = 3 height = 30 ).
        DATA(lo_basket) = mo_right_split->get_container( row = 4 column = 1 ).
        DATA(lo_bar) = mo_right_split->get_container( row = 1 column = 1 ).
        DATA(lo_top) = mo_right_split->get_container( row = 2 column = 1 ).
        DATA(lo_bottom) = mo_right_split->get_container( row = 3 column = 1 ).
        CREATE OBJECT mo_toolbar
          EXPORTING parent = lo_bar
          EXCEPTIONS OTHERS = 1.
        IF sy-subrc <> 0.
          release_controls( ).
          RETURN.
        ENDIF.
        DATA lt_bar_events TYPE cntl_simple_events.
        lt_bar_events = VALUE #( ( eventid = cl_gui_toolbar=>m_id_function_selected
                                   appl_event = abap_false ) ).
        mo_toolbar->set_registered_events( EXPORTING events = lt_bar_events EXCEPTIONS OTHERS = 1 ).
        IF sy-subrc <> 0.
          release_controls( ).
          RETURN.
        ENDIF.
        SET HANDLER me->on_toolbar FOR mo_toolbar.
        IF refresh_toolbar( ) = abap_false.
          release_controls( ).
          RETURN.
        ENDIF.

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
            mo_basket = NEW zcl_bd_gui_basket( ).
            IF mo_basket->show( io_container = lo_basket it_roles = mt_inventory
              it_links = mt_links it_assignments = mt_assignments
              it_requests = io_provider->list_requests( ) it_objects = io_provider->list_cts_objects( )
              it_imports = io_provider->list_imports( ) iv_date = mv_date ) = abap_false.
              release_controls( ).
              RETURN.
            ENDIF.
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
    IF node_key = zcl_bd_drop_selection=>c_target.
      MESSAGE 'Drop a single role, then use the basket node context menu' TYPE 'S'.
      RETURN.
    ENDIF.
    navigate( node_key ).
  ENDMETHOD.

  METHOD on_menu.
    IF menu IS NOT BOUND.
      RETURN.
    ENDIF.
    IF node_key = zcl_bd_drop_selection=>c_target AND mo_drag IS BOUND.
      DATA(ls_pending) = mo_drag->pending( ).
      IF ls_pending IS NOT INITIAL.
        menu->add_function( fcode = 'BD_DROP_STAGE'
          text = |Stage { ls_pending-role-system_id }/{ ls_pending-role-client_id } { ls_pending-role-role_name }| ).
        menu->add_function( fcode = 'BD_DROP_CANCEL' text = 'Cancel dropped role' ).
      ENDIF.
      RETURN.
    ENDIF.
    IF node_key = 'ALL' AND mo_navigation IS BOUND.
      IF mo_basket IS BOUND.
        mo_basket->review_menu( menu ).
      ENDIF.
      DATA(lt_favorites) = mo_navigation->favorites( ).
      LOOP AT lt_favorites INTO DATA(lv_key).
        READ TABLE mt_role_nodes INTO DATA(ls_fav) WITH TABLE KEY node_key = lv_key.
        IF sy-subrc = 0.
          DATA lv_fcode TYPE ui_func.
          lv_fcode = |F:{ lv_key }|.
          menu->add_function( fcode = lv_fcode
            text = |{ ls_fav-role-system_id }/{ ls_fav-role-client_id } { ls_fav-role-role_name }| ).
        ENDIF.
      ENDLOOP.
      RETURN.
    ENDIF.
    READ TABLE mt_role_nodes TRANSPORTING NO FIELDS WITH TABLE KEY node_key = node_key.
    IF sy-subrc = 0.
      menu->add_function( fcode = 'BD_DETAIL' text = 'Role details' ).
      IF mo_navigation IS BOUND.
        DATA(lt_current_favorites) = mo_navigation->favorites( ).
        READ TABLE lt_current_favorites TRANSPORTING NO FIELDS WITH KEY table_line = node_key.
        IF sy-subrc = 0.
          menu->add_function( fcode = 'BD_FAV' text = 'Remove favorite' ).
        ELSE.
          menu->add_function( fcode = 'BD_FAV' text = 'Add favorite' ).
        ENDIF.
      ENDIF.
      menu->add_function( fcode = 'BD_CLIENT' text = 'Show client inventory' ).
      menu->add_function( fcode = 'BD_STAGE' text = 'Stage demo migration' ).
      menu->add_function( fcode = 'BD_UNSTAGE' text = 'Remove from change basket' ).
      IF mo_workspace IS BOUND.
        DATA(lt_open) = mo_workspace->entries( ).
        READ TABLE lt_open TRANSPORTING NO FIELDS WITH KEY node_key = node_key.
        IF sy-subrc = 0.
          menu->add_function( fcode = 'BD_CLOSE' text = 'Close open role' ).
        ENDIF.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD on_menu_select.
    IF node_key = 'ALL' AND mo_basket IS BOUND AND
       ( fcode = 'BD_BSUB' OR fcode = 'BD_BAPP' OR fcode = 'BD_BREJ' OR fcode = 'BD_BSELF' OR fcode = 'BD_BREV' OR fcode = 'BD_BCUR' OR fcode = 'BD_BCTS' ).
      TRY.
          mo_basket->review_action( fcode ).
          cl_gui_cfw=>flush( EXCEPTIONS OTHERS = 1 ).
          IF sy-subrc <> 0.
            toolbar_failed( ).
          ENDIF.
        CATCH cx_root.
          toolbar_failed( ).
      ENDTRY.
      RETURN.
    ENDIF.
    IF node_key = zcl_bd_drop_selection=>c_target AND mo_drag IS BOUND.
      TRY.
          CASE fcode.
            WHEN 'BD_DROP_STAGE'.
              DATA(ls_pending) = mo_drag->take( ).
              IF ls_pending IS NOT INITIAL AND mo_basket IS BOUND.
                mo_basket->stage( ls_pending-role ).
                cl_gui_cfw=>flush( EXCEPTIONS OTHERS = 1 ).
                IF sy-subrc <> 0.
                  toolbar_failed( ).
                ENDIF.
              ENDIF.
            WHEN 'BD_DROP_CANCEL'.
              ls_pending = mo_drag->take( ).
          ENDCASE.
        CATCH cx_root.
          toolbar_failed( ).
      ENDTRY.
      RETURN.
    ENDIF.
    IF node_key = 'ALL' AND mo_navigation IS BOUND AND fcode CP 'F:*'.
      DATA(lt_favorites) = mo_navigation->favorites( ).
      LOOP AT lt_favorites INTO DATA(lv_favorite).
        IF fcode = |F:{ lv_favorite }|.
          navigate( CONV #( lv_favorite ) ).
          RETURN.
        ENDIF.
      ENDLOOP.
      RETURN.
    ENDIF.
    READ TABLE mt_role_nodes INTO DATA(ls_role_node) WITH TABLE KEY node_key = node_key.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    CASE fcode.
      WHEN 'BD_STAGE' OR 'BD_UNSTAGE'.
        TRY.
            IF mo_basket IS BOUND.
              IF fcode = 'BD_STAGE'.
                mo_basket->stage( ls_role_node-role ).
              ELSE.
                mo_basket->remove( ls_role_node-role ).
              ENDIF.
              cl_gui_cfw=>flush( EXCEPTIONS OTHERS = 1 ).
              IF sy-subrc <> 0.
                toolbar_failed( ).
              ENDIF.
            ENDIF.
          CATCH cx_root.
            toolbar_failed( ).
        ENDTRY.
      WHEN 'BD_FAV'.
        IF mo_navigation IS BOUND.
          IF mo_navigation->toggle_favorite( CONV #( node_key ) ) = abap_false.
            MESSAGE 'Favorite limit reached (ten)' TYPE 'S' DISPLAY LIKE 'W'.
          ENDIF.
        ENDIF.
      WHEN 'BD_DETAIL'.
        navigate( node_key ).
      WHEN 'BD_CLOSE'.
        IF mo_workspace IS BOUND.
          IF mo_workspace->close_role( CONV #( node_key ) ) = abap_true.
            " Closing also leaves pair inspection, preventing stale details.
            navigate( CONV mtreesnode-node_key( |C:{ ls_role_node-role-system_id }/{ ls_role_node-role-client_id }| ) ).
          ENDIF.
        ENDIF.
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
    IF mo_workspace IS NOT BOUND OR mo_navigation IS NOT BOUND.
      RETURN.
    ENDIF.
    IF iv_delta <> 0 AND mo_navigation->candidate( iv_delta ) <> iv_node.
      RETURN.
    ENDIF.
    DATA lv_header TYPE lvc_title.
    lv_header = 'Demo role details - select a role'.
    TRY.
        READ TABLE mt_role_nodes INTO DATA(ls_role_node) WITH TABLE KEY node_key = iv_node.
        IF sy-subrc = 0.
          IF mo_workspace->open_role( VALUE #( node_key = iv_node role = ls_role_node-role ) ) = abap_false.
            MESSAGE 'Close an open role before opening another (maximum five)' TYPE 'S' DISPLAY LIKE 'W'.
            RETURN.
          ENDIF.
          CLEAR mt_detail.
          mt_visible = VALUE #( ( ls_role_node-role ) ).
          mt_detail = zcl_bd_role_detail=>build(
            is_role = ls_role_node-role it_roles = mt_inventory
            it_links = mt_links it_assignments = mt_assignments iv_date = mv_date ).
          lv_header = |Demo details: { ls_role_node-role-system_id }/{ ls_role_node-role-client_id }|.
          IF mt_detail IS INITIAL.
            lv_header = 'Demo details unavailable - inconsistent role or date'.
          ENDIF.
        ELSE.
          mo_workspace->clear_active( ).
          CLEAR mt_detail.
          mt_visible = zcl_bd_landscape=>scope( it_roles = mt_roles iv_node = iv_node ).
        ENDIF.
        IF iv_delta = 0.
          mo_navigation->record( CONV #( iv_node ) ).
        ELSE.
          mo_navigation->move( iv_delta = iv_delta iv_key = CONV #( iv_node ) ).
        ENDIF.
        refresh_views( lv_header ).
      CATCH cx_root.
        toolbar_failed( ).
    ENDTRY.
  ENDMETHOD.

  METHOD refresh_toolbar.
    IF mo_toolbar IS NOT BOUND OR mo_workspace IS NOT BOUND.
      RETURN.
    ENDIF.
    mo_toolbar->delete_all_buttons( EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF mo_navigation IS NOT BOUND.
      RETURN.
    ENDIF.
    DATA lv_nav_disabled TYPE c LENGTH 1.
    lv_nav_disabled = xsdbool( mo_navigation->candidate( -1 ) IS INITIAL ).
    mo_toolbar->add_button( EXPORTING fcode = 'BD_BACK' icon = space butn_type = 0
      text = 'Back' quickinfo = 'Previous visited node'
      is_checked = space is_disabled = lv_nav_disabled EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    lv_nav_disabled = xsdbool( mo_navigation->candidate( 1 ) IS INITIAL ).
    mo_toolbar->add_button( EXPORTING fcode = 'BD_FORWARD' icon = space butn_type = 0
      text = 'Forward' quickinfo = 'Next visited node'
      is_checked = space is_disabled = lv_nav_disabled EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    DATA(lt_entries) = mo_workspace->entries( ).
    LOOP AT lt_entries INTO DATA(ls_entry).
      DATA lv_text TYPE text40.
      DATA lv_hint TYPE iconquick.
      DATA lv_fcode TYPE ui_func.
      lv_text = |{ ls_entry-role-system_id }/{ ls_entry-role-client_id } { ls_entry-role-role_name }|.
      lv_hint = lv_text.
      IF mo_workspace->active_key( ) = ls_entry-node_key.
        lv_text = |* { lv_text }|.
      ENDIF.
      lv_fcode = ls_entry-node_key.
      mo_toolbar->add_button( EXPORTING fcode = lv_fcode icon = space
        butn_type = 0 text = lv_text quickinfo = lv_hint
        is_checked = space is_disabled = space EXCEPTIONS OTHERS = 1 ).
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
    ENDLOOP.
    DATA lv_disabled TYPE c LENGTH 1.
    lv_disabled = xsdbool( lines( lt_entries ) <> 2 ).
    mo_toolbar->add_button( EXPORTING fcode = 'BD_PAIR' icon = space butn_type = 0
      text = 'Inspect two roles' quickinfo = 'Open exactly two roles'
      is_checked = space is_disabled = lv_disabled EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    mo_toolbar->add_button( EXPORTING fcode = 'BD_DIFF' icon = space butn_type = 0
      text = 'Differences' quickinfo = 'Compare two stored role detail sets'
      is_checked = space is_disabled = lv_disabled EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    lv_disabled = xsdbool( mo_workspace->active_key( ) IS INITIAL ).
    mo_toolbar->add_button( EXPORTING fcode = 'BD_CLOSE_ACTIVE' icon = space butn_type = 0
      text = 'Close active' quickinfo = 'Close the active role'
      is_checked = space is_disabled = lv_disabled EXCEPTIONS OTHERS = 1 ).
    rv_ok = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.

  METHOD on_toolbar.
    IF mo_workspace IS NOT BOUND.
      RETURN.
    ENDIF.
    TRY.
        CASE fcode.
          WHEN 'BD_BACK' OR 'BD_FORWARD'.
            IF mo_navigation IS BOUND.
              DATA lv_delta TYPE i.
              lv_delta = -1.
              IF fcode = 'BD_FORWARD'.
                lv_delta = 1.
              ENDIF.
              DATA(lv_candidate) = mo_navigation->candidate( lv_delta ).
              IF lv_candidate IS NOT INITIAL.
                navigate( iv_node = CONV #( lv_candidate ) iv_delta = lv_delta ).
              ENDIF.
            ENDIF.
          WHEN 'BD_PAIR'.
            inspect_pair( ).
          WHEN 'BD_DIFF'.
            inspect_pair( iv_diff = abap_true ).
          WHEN 'BD_CLOSE_ACTIVE'.
            DATA(lv_key) = mo_workspace->active_key( ).
            IF mo_workspace->close_role( lv_key ) = abap_true.
              navigate( 'ALL' ).
            ENDIF.
          WHEN OTHERS.
            DATA(lt_open) = mo_workspace->entries( ).
            READ TABLE lt_open TRANSPORTING NO FIELDS WITH KEY node_key = fcode.
            IF sy-subrc = 0.
              navigate( CONV #( fcode ) ).
            ENDIF.
        ENDCASE.
      CATCH cx_root.
        toolbar_failed( ).
    ENDTRY.
  ENDMETHOD.

  METHOD inspect_pair.
    DATA(lt_pair) = mo_workspace->pair( ).
    IF lines( lt_pair ) <> 2.
      MESSAGE 'Open exactly two roles for inspection' TYPE 'S' DISPLAY LIKE 'W'.
      RETURN.
    ENDIF.
    DATA lt_selected TYPE zif_bd_types=>ty_roles.
    LOOP AT lt_pair INTO DATA(ls_entry).
      APPEND ls_entry-role TO lt_selected.
    ENDLOOP.
    DATA lt_combined TYPE zcl_bd_role_detail=>ty_rows.
    DATA lv_header TYPE lvc_title.
    IF iv_diff = abap_true.
      lt_combined = zcl_bd_detail_compare=>compare(
        it_selected = lt_selected it_roles = mt_inventory it_links = mt_links
        it_assignments = mt_assignments iv_date = mv_date ).
      lv_header = 'Demo stored-data differences - not effective permissions'.
    ELSE.
      lt_combined = zcl_bd_role_detail=>build_pair(
        it_selected = lt_selected it_roles = mt_inventory it_links = mt_links
        it_assignments = mt_assignments iv_date = mv_date ).
      lv_header = 'Demo pair inspection - grouped by role, not effective access'.
    ENDIF.
    IF lt_combined IS INITIAL.
      MESSAGE 'Pair inspection unavailable; inconsistent role details' TYPE 'S' DISPLAY LIKE 'W'.
      RETURN.
    ENDIF.
    mo_workspace->clear_active( ).
    mt_visible = lt_selected.
    mt_detail = lt_combined.
    refresh_views( lv_header ).
  ENDMETHOD.

  METHOD refresh_views.
    IF refresh_toolbar( ) = abap_false.
      toolbar_failed( ).
      RETURN.
    ENDIF.
    mo_detail->get_display_settings( )->set_list_header( iv_header ).
    mo_detail->refresh( ).
    mo_alv->refresh( ).
    cl_gui_cfw=>flush( EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      toolbar_failed( ).
    ENDIF.
  ENDMETHOD.

  METHOD toolbar_failed.
    release_controls( ).
    MESSAGE 'Explorer controls unavailable; reopen with P_LIST' TYPE 'S' DISPLAY LIKE 'W'.
  ENDMETHOD.

  METHOD release_controls.
    IF mo_basket IS BOUND.
      mo_basket->release( ).
    ENDIF.
    IF mo_drag IS BOUND.
      mo_drag->release( ).
      CLEAR mo_drag.
    ENDIF.
    IF mo_toolbar IS BOUND.
      SET HANDLER me->on_toolbar FOR mo_toolbar ACTIVATION abap_false.
      mo_toolbar->free( EXCEPTIONS OTHERS = 1 ).
    ENDIF.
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
    CLEAR: mo_tree, mo_right_split, mo_splitter, mo_alv, mo_detail, mo_toolbar, mo_workspace, mo_basket, mo_navigation,
           mt_nodes, mt_role_nodes, mt_visible, mt_roles, mt_inventory,
           mt_links, mt_assignments, mt_detail, mv_date.
  ENDMETHOD.
ENDCLASS.
