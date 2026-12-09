CLASS zcl_bd_gui_drag DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    TYPES ty_native_nodes TYPE STANDARD TABLE OF mtreesnode WITH EMPTY KEY.
    METHODS prepare IMPORTING io_tree TYPE REF TO cl_gui_simple_tree
                              it_roles TYPE zcl_bd_landscape=>ty_role_nodes
                    EXPORTING ev_ok TYPE abap_bool
                    CHANGING ct_nodes TYPE ty_native_nodes.
    METHODS pending RETURNING VALUE(rs_entry) TYPE zcl_bd_role_workspace=>ty_entry.
    METHODS take RETURNING VALUE(rs_entry) TYPE zcl_bd_role_workspace=>ty_entry.
    METHODS release.
  PRIVATE SECTION.
    DATA mo_tree TYPE REF TO cl_gui_simple_tree.
    DATA mo_source TYPE REF TO cl_dragdrop.
    DATA mo_target TYPE REF TO cl_dragdrop.
    DATA mo_selection TYPE REF TO zcl_bd_drop_selection.
    METHODS on_drag FOR EVENT on_drag OF cl_gui_simple_tree
                    IMPORTING node_key drag_drop_object.
    METHODS on_drop FOR EVENT on_drop OF cl_gui_simple_tree
                    IMPORTING node_key drag_drop_object.
ENDCLASS.
CLASS zcl_bd_gui_drag IMPLEMENTATION.
  METHOD prepare.
    CLEAR ev_ok.
    release( ).
    IF io_tree IS NOT BOUND.
      RETURN.
    ENDIF.
    DATA lt_nodes TYPE ty_native_nodes.
    lt_nodes = ct_nodes.
    DATA lt_entries TYPE zcl_bd_role_workspace=>ty_entries.
    LOOP AT it_roles INTO DATA(ls_map).
      APPEND VALUE #( node_key = ls_map-node_key role = ls_map-role ) TO lt_entries.
    ENDLOOP.
    mo_selection = NEW zcl_bd_drop_selection( lt_entries ).
    TRY.
        mo_source = NEW cl_dragdrop( ).
        mo_target = NEW cl_dragdrop( ).
        mo_source->add( EXPORTING flavor = 'BD_DEMO_ROLE_STAGE'
          dragsrc = abap_true droptarget = abap_false effect = cl_dragdrop=>copy
          EXCEPTIONS OTHERS = 1 ).
        IF sy-subrc <> 0.
          release( ).
          RETURN.
        ENDIF.
        mo_target->add( EXPORTING flavor = 'BD_DEMO_ROLE_STAGE'
          dragsrc = abap_false droptarget = abap_true effect = cl_dragdrop=>copy
          EXCEPTIONS OTHERS = 1 ).
        IF sy-subrc <> 0.
          release( ).
          RETURN.
        ENDIF.
        DATA lv_source TYPE i.
        DATA lv_target TYPE i.
        mo_source->get_handle( IMPORTING handle = lv_source EXCEPTIONS OTHERS = 1 ).
        IF sy-subrc <> 0 OR lv_source IS INITIAL.
          release( ).
          RETURN.
        ENDIF.
        mo_target->get_handle( IMPORTING handle = lv_target EXCEPTIONS OTHERS = 1 ).
        IF sy-subrc <> 0 OR lv_target IS INITIAL.
          release( ).
          RETURN.
        ENDIF.
        LOOP AT lt_nodes ASSIGNING FIELD-SYMBOL(<ls_node>).
          IF mo_selection->source( CONV #( <ls_node>-node_key ) ) IS NOT INITIAL.
            <ls_node>-dragdropid = lv_source.
          ENDIF.
        ENDLOOP.
        APPEND VALUE #( node_key = zcl_bd_drop_selection=>c_target
          relatkey = 'ALL' relatship = cl_gui_simple_tree=>relat_last_child
          text = 'Drop role here (demo basket)' dragdropid = lv_target ) TO lt_nodes.
        mo_tree = io_tree.
        SET HANDLER me->on_drag me->on_drop FOR mo_tree.
        ct_nodes = lt_nodes.
        ev_ok = abap_true.
      CATCH cx_root.
        release( ).
    ENDTRY.
  ENDMETHOD.
  METHOD on_drag.
    IF drag_drop_object IS NOT BOUND.
      RETURN.
    ENDIF.
    IF mo_selection IS NOT BOUND.
      drag_drop_object->abort( ).
      RETURN.
    ENDIF.
    DATA(ls_entry) = mo_selection->source( CONV #( node_key ) ).
    IF ls_entry IS INITIAL.
      drag_drop_object->abort( ).
      RETURN.
    ENDIF.
    drag_drop_object->object = NEW zcl_bd_drag_payload( io_owner = me is_entry = ls_entry ).
  ENDMETHOD.
  METHOD on_drop.
    IF drag_drop_object IS NOT BOUND.
      RETURN.
    ENDIF.
    IF mo_selection IS NOT BOUND.
      drag_drop_object->abort( ).
      RETURN.
    ENDIF.
    TRY.
        DATA(lo_payload) = CAST zcl_bd_drag_payload( drag_drop_object->object ).
        IF lo_payload IS NOT BOUND OR lo_payload->owner <> me.
          drag_drop_object->abort( ).
          RETURN.
        ENDIF.
        IF mo_selection->accept( iv_target = CONV #( node_key )
          is_entry = lo_payload->entry ) = abap_false.
          drag_drop_object->abort( ).
          RETURN.
        ENDIF.
        MESSAGE 'Role selected. Right-click basket node to stage or cancel' TYPE 'S'.
      CATCH cx_root.
        drag_drop_object->abort( ).
    ENDTRY.
  ENDMETHOD.
  METHOD pending.
    IF mo_selection IS BOUND.
      rs_entry = mo_selection->pending( ).
    ENDIF.
  ENDMETHOD.
  METHOD take.
    IF mo_selection IS BOUND.
      rs_entry = mo_selection->take( ).
    ENDIF.
  ENDMETHOD.
  METHOD release.
    IF mo_tree IS BOUND.
      SET HANDLER me->on_drag me->on_drop FOR mo_tree ACTIVATION abap_false.
    ENDIF.
    CLEAR: mo_tree, mo_source, mo_target, mo_selection.
  ENDMETHOD.
ENDCLASS.
