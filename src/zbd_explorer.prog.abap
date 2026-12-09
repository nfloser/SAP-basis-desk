REPORT zbd_explorer.

TYPES: BEGIN OF ty_role,
         system_id TYPE c LENGTH 3,
         client_id TYPE n LENGTH 3,
         role_name TYPE c LENGTH 30,
         role_kind TYPE c LENGTH 12,
       END OF ty_role,
       ty_roles TYPE STANDARD TABLE OF ty_role WITH EMPTY KEY.

INTERFACE lif_inventory.
  METHODS list_roles RETURNING VALUE(rt_roles) TYPE ty_roles.
ENDINTERFACE.

CLASS lcl_demo DEFINITION FINAL.
  PUBLIC SECTION.
    INTERFACES lif_inventory.
ENDCLASS.

CLASS lcl_search DEFINITION FINAL.
  PUBLIC SECTION.
    METHODS constructor IMPORTING io_provider TYPE REF TO lif_inventory.
    METHODS find IMPORTING iv_system TYPE ty_role-system_id OPTIONAL
                           iv_client TYPE ty_role-client_id OPTIONAL
                           iv_role TYPE ty_role-role_name OPTIONAL
                 RETURNING VALUE(rt_roles) TYPE ty_roles.
  PRIVATE SECTION.
    DATA mo_provider TYPE REF TO lif_inventory.
ENDCLASS.

CLASS lcl_demo IMPLEMENTATION.
  METHOD lif_inventory~list_roles.
    rt_roles = VALUE #(
      ( system_id = 'DEV' client_id = '100' role_name = 'DEMO_READER' role_kind = 'SINGLE' )
      ( system_id = 'DEV' client_id = '200' role_name = 'DEMO_READER' role_kind = 'SINGLE' )
      ( system_id = 'DEV' client_id = '100' role_name = 'DEMO_TEAM' role_kind = 'COMPOSITE' )
      ( system_id = 'QAS' client_id = '100' role_name = 'DEMO_READER' role_kind = 'SINGLE' ) ).
  ENDMETHOD.
ENDCLASS.

CLASS lcl_search IMPLEMENTATION.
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

CLASS lcl_landscape DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES ty_nodes TYPE STANDARD TABLE OF mtreesnode WITH EMPTY KEY.
    CLASS-METHODS build IMPORTING it_roles TYPE ty_roles
                        RETURNING VALUE(rt_nodes) TYPE ty_nodes.
    CLASS-METHODS scope IMPORTING it_roles TYPE ty_roles
                                  iv_node TYPE mtreesnode-node_key
                        RETURNING VALUE(rt_roles) TYPE ty_roles.
ENDCLASS.

CLASS lcl_landscape IMPLEMENTATION.
  METHOD build.
    DATA lt_scopes TYPE SORTED TABLE OF ty_role WITH UNIQUE KEY system_id client_id.
    DATA lv_system TYPE ty_role-system_id.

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

CLASS lcl_explorer DEFINITION FINAL.
  PUBLIC SECTION.
    METHODS show IMPORTING it_roles TYPE ty_roles
                 RETURNING VALUE(rv_ready) TYPE abap_bool.
    METHODS release_controls.
  PRIVATE SECTION.
    DATA mt_roles TYPE ty_roles.
    DATA mt_visible TYPE ty_roles.
    DATA mo_splitter TYPE REF TO cl_gui_splitter_container.
    DATA mo_tree TYPE REF TO cl_gui_simple_tree.
    DATA mo_alv TYPE REF TO cl_salv_table.
    METHODS on_node FOR EVENT node_double_click OF cl_gui_simple_tree
                    IMPORTING node_key.
ENDCLASS.

CLASS lcl_explorer IMPLEMENTATION.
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

    DATA(lt_nodes) = lcl_landscape=>build( mt_roles ).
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
    mt_visible = lcl_landscape=>scope( it_roles = mt_roles iv_node = node_key ).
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

CLASS ltc_landscape DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS deduplicates_clients FOR TESTING.
    METHODS isolates_client_in_system FOR TESTING.
    METHODS keeps_search_scope FOR TESTING.
    METHODS empty_inventory FOR TESTING.
ENDCLASS.

CLASS ltc_landscape IMPLEMENTATION.
  METHOD deduplicates_clients.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_nodes) = lcl_landscape=>build( lo_demo->lif_inventory~list_roles( ) ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_nodes ) exp = 6 ).
    cl_abap_unit_assert=>assert_equals(
      act = lt_nodes[ node_key = 'C:QAS/100' ]-relatkey exp = 'S:QAS' ).
  ENDMETHOD.

  METHOD isolates_client_in_system.
    DATA(lo_demo) = NEW lcl_demo( ).
    DATA(lt_roles) = lcl_landscape=>scope(
      it_roles = lo_demo->lif_inventory~list_roles( ) iv_node = 'C:QAS/100' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_roles ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_roles[ 1 ]-system_id exp = 'QAS' ).
  ENDMETHOD.

  METHOD keeps_search_scope.
    DATA(lo_search) = NEW lcl_search( NEW lcl_demo( ) ).
    DATA(lt_filtered) = lo_search->find( iv_role = 'DEMO_TEAM' ).
    cl_abap_unit_assert=>assert_equals(
      act = lcl_landscape=>scope( it_roles = lt_filtered iv_node = 'ALL' )
      exp = lt_filtered ).
    cl_abap_unit_assert=>assert_initial(
      lcl_landscape=>scope( it_roles = lt_filtered iv_node = 'C:QAS/100' ) ).
  ENDMETHOD.

  METHOD empty_inventory.
    DATA lt_empty TYPE ty_roles.
    DATA(lt_nodes) = lcl_landscape=>build( lt_empty ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_nodes ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_nodes[ 1 ]-node_key exp = 'ALL' ).
  ENDMETHOD.
ENDCLASS.

CLASS ltc_search DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS exact_role FOR TESTING.
    METHODS client_isolation FOR TESTING.
    METHODS missing_role FOR TESTING.
    METHODS all_roles FOR TESTING.
ENDCLASS.
CLASS ltc_search IMPLEMENTATION.
  METHOD exact_role.
    DATA(lo_search) = NEW lcl_search( NEW lcl_demo( ) ).
    cl_abap_unit_assert=>assert_equals( act = lines( lo_search->find( iv_role = 'DEMO_READER' ) ) exp = 3 ).
  ENDMETHOD.
  METHOD client_isolation.
    DATA(lo_search) = NEW lcl_search( NEW lcl_demo( ) ).
    DATA(lt_roles) = lo_search->find( iv_system = 'DEV' iv_client = '200' ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_roles ) exp = 1 ).
    READ TABLE lt_roles INDEX 1 INTO DATA(ls_role).
    cl_abap_unit_assert=>assert_equals( act = ls_role-client_id exp = '200' ).
    cl_abap_unit_assert=>assert_equals( act = ls_role-system_id exp = 'DEV' ).
  ENDMETHOD.
  METHOD missing_role.
    DATA(lo_search) = NEW lcl_search( NEW lcl_demo( ) ).
    cl_abap_unit_assert=>assert_initial( lo_search->find( iv_role = 'DEMO' ) ).
  ENDMETHOD.
  METHOD all_roles.
    DATA(lo_search) = NEW lcl_search( NEW lcl_demo( ) ).
    cl_abap_unit_assert=>assert_equals( act = lines( lo_search->find( ) ) exp = 4 ).
  ENDMETHOD.
ENDCLASS.

PARAMETERS: p_sys TYPE c LENGTH 3,
            p_clnt TYPE c LENGTH 3,
            p_role TYPE c LENGTH 30,
            p_tree AS CHECKBOX.

DATA go_explorer TYPE REF TO lcl_explorer.

AT SELECTION-SCREEN OUTPUT.
  IF go_explorer IS BOUND.
    go_explorer->release_controls( ).
    CLEAR go_explorer.
  ENDIF.

START-OF-SELECTION.
  DATA(lo_search) = NEW lcl_search( NEW lcl_demo( ) ).
  DATA lt_result TYPE ty_roles.
  IF p_clnt IS INITIAL.
    lt_result = lo_search->find( iv_system = p_sys iv_role = p_role ).
  ELSE.
    IF strlen( p_clnt ) <> 3 OR p_clnt CN '0123456789'.
      MESSAGE 'Enter a three-digit client' TYPE 'E'.
    ENDIF.
    lt_result = lo_search->find( iv_system = p_sys iv_client = CONV #( p_clnt ) iv_role = p_role ).
  ENDIF.
  IF p_tree = abap_true AND sy-batch = abap_false.
    go_explorer = NEW lcl_explorer( ).
    IF go_explorer->show( lt_result ) = abap_true.
      WRITE 'BasisDesk - synthetic demo only'.
      RETURN.
    ENDIF.
    MESSAGE 'Tree unavailable. Showing role inventory.' TYPE 'S' DISPLAY LIKE 'W'.
  ENDIF.
  TRY.
      cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_alv)
                             CHANGING t_table = lt_result ).
      lo_alv->get_display_settings( )->set_list_header( 'BasisDesk - synthetic demo only' ).
      lo_alv->get_functions( )->set_all( abap_true ).
      lo_alv->display( ).
    CATCH cx_salv_msg INTO DATA(lx_error).
      MESSAGE lx_error->get_text( ) TYPE 'E'.
  ENDTRY.

