CLASS zcl_bd_gui_basket DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    METHODS show IMPORTING io_container TYPE REF TO cl_gui_container
                           it_roles TYPE zif_bd_types=>ty_roles
                           it_links TYPE zif_bd_types=>ty_memberships
                           it_assignments TYPE zif_bd_types=>ty_assignments
                           it_requests TYPE zif_bd_types=>ty_requests
                           it_objects TYPE zif_bd_types=>ty_cts_objects
                           it_imports TYPE zif_bd_types=>ty_imports
                           iv_date TYPE d
                 RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS stage IMPORTING is_role TYPE zif_bd_types=>ty_role.
    METHODS remove IMPORTING is_role TYPE zif_bd_types=>ty_role.
    METHODS clear.
    METHODS review_menu IMPORTING io_menu TYPE REF TO cl_ctmenu.
    METHODS review_action IMPORTING iv_code TYPE ui_func.
    METHODS release.
  PRIVATE SECTION.
    DATA mo_basket TYPE REF TO zcl_bd_change_basket.
    DATA mo_review TYPE REF TO zcl_bd_basket_review.
    DATA mo_split TYPE REF TO cl_gui_splitter_container.
    DATA mo_history TYPE REF TO cl_salv_table.
    DATA mt_history TYPE zcl_bd_basket_review=>ty_events.
    DATA mo_alv TYPE REF TO cl_salv_table.
    DATA mt_rows TYPE zcl_bd_basket_review=>ty_archive_rows.
    DATA mt_roles TYPE zif_bd_types=>ty_roles.
    DATA mt_links TYPE zif_bd_types=>ty_memberships.
    DATA mt_assign TYPE zif_bd_types=>ty_assignments.
    DATA mt_requests TYPE zif_bd_types=>ty_requests.
    DATA mt_objects TYPE zif_bd_types=>ty_cts_objects.
    DATA mt_imports TYPE zif_bd_types=>ty_imports.
    DATA mv_date TYPE d.
    METHODS transport_view.
    DATA mv_show_revision TYPE i.
    METHODS choose_revision.
    METHODS refresh.
ENDCLASS.
CLASS zcl_bd_gui_basket IMPLEMENTATION.
  METHOD show.
    mo_basket = NEW zcl_bd_change_basket( ).
    mo_review = NEW zcl_bd_basket_review( ).
    mt_roles = it_roles.
    mt_links = it_links.
    mt_assign = it_assignments.
    mt_requests = it_requests.
    mt_objects = it_objects.
    mt_imports = it_imports.
    mv_date = iv_date.
    TRY.
        CREATE OBJECT mo_split
          EXPORTING parent = io_container rows = 1 columns = 2
          EXCEPTIONS OTHERS = 1.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.
        mo_split->set_column_width( id = 1 width = 65 ).
        DATA(lo_preview) = mo_split->get_container( row = 1 column = 1 ).
        DATA(lo_history) = mo_split->get_container( row = 1 column = 2 ).
        cl_salv_table=>factory( EXPORTING r_container = lo_preview
          IMPORTING r_salv_table = mo_alv CHANGING t_table = mt_rows ).
        mo_alv->get_display_settings( )->set_list_header( 'Demo change basket - no execution' ).
        mo_alv->get_functions( )->set_all( abap_true ).
        mo_alv->display( ).
        cl_salv_table=>factory( EXPORTING r_container = lo_history
          IMPORTING r_salv_table = mo_history CHANGING t_table = mt_history ).
        mo_history->get_display_settings( )->set_list_header( 'Simulated review history only' ).
        mo_history->get_functions( )->set_all( abap_true ).
        mo_history->display( ).
        rv_ok = abap_true.
      CATCH cx_root.
        rv_ok = abap_false.
    ENDTRY.
  ENDMETHOD.
  METHOD stage.
    IF mv_show_revision <> 0.
      MESSAGE 'Return to current preview before changing the basket' TYPE 'S' DISPLAY LIKE 'W'.
      RETURN.
    ENDIF.
    IF mo_basket IS NOT BOUND OR is_role-role_kind <> 'SINGLE'.
      MESSAGE 'Select a single role for simulated migration' TYPE 'S' DISPLAY LIKE 'W'.
      RETURN.
    ENDIF.
    DATA lt_fields TYPE STANDARD TABLE OF sval WITH EMPTY KEY.
    APPEND VALUE #( tabname = 'SVAL' fieldname = 'VALUE' fieldtext = 'New fictional role name'
      field_obl = abap_true ) TO lt_fields.
    DATA lv_return TYPE c LENGTH 1.
    CALL FUNCTION 'POPUP_GET_VALUES'
      EXPORTING popup_title = 'Stage demo role migration' no_value_check = abap_true
      IMPORTING returncode = lv_return
      TABLES fields = lt_fields
      EXCEPTIONS OTHERS = 1.
    IF sy-subrc <> 0 OR lv_return IS NOT INITIAL.
      RETURN.
    ENDIF.
    READ TABLE lt_fields INDEX 1 INTO DATA(ls_field).
    IF sy-subrc <> 0 OR strlen( ls_field-value ) > 30 OR ls_field-value IS INITIAL.
      MESSAGE 'Enter an exact role name of up to 30 characters' TYPE 'S' DISPLAY LIKE 'W'.
      RETURN.
    ENDIF.
    TRANSLATE ls_field-value TO UPPER CASE.
    IF mo_basket->stage( VALUE #( system_id = is_role-system_id client_id = is_role-client_id
      old_role = is_role-role_name new_role = ls_field-value key_date = mv_date ) ) = 0.
      MESSAGE 'Basket entry invalid, overlapping or over limit' TYPE 'S' DISPLAY LIKE 'W'.
      RETURN.
    ENDIF.
    refresh( ).
  ENDMETHOD.
  METHOD remove.
    IF mv_show_revision <> 0.
      MESSAGE 'Return to current preview before changing the basket' TYPE 'S' DISPLAY LIKE 'W'.
      RETURN.
    ENDIF.
    IF mo_basket IS BOUND.
      IF mo_basket->remove( iv_system = is_role-system_id iv_client = is_role-client_id
                            iv_old = is_role-role_name ) = abap_true.
        refresh( ).
      ENDIF.
    ENDIF.
  ENDMETHOD.
  METHOD clear.
    IF mv_show_revision <> 0.
      MESSAGE 'Return to current preview before changing the basket' TYPE 'S' DISPLAY LIKE 'W'.
      RETURN.
    ENDIF.
    IF mo_basket IS BOUND.
      mo_basket->clear( ).
      refresh( ).
    ENDIF.
  ENDMETHOD.
  METHOD review_menu.
    IF io_menu IS NOT BOUND OR mo_review IS NOT BOUND.
      RETURN.
    ENDIF.
    io_menu->add_function( fcode = 'BD_BREV' text = 'Basket: inspect submitted revision' ).
    IF mv_show_revision > 0.
      io_menu->add_function( fcode = 'BD_BCTS' text = 'Basket: inspect demo transport evidence' ).
    ENDIF.
    io_menu->add_function( fcode = 'BD_BCUR' text = 'Basket: show current preview' ).
    io_menu->add_function( fcode = 'BD_BSUB' text = 'Basket: submit demo revision' ).
    io_menu->add_function( fcode = 'BD_BAPP' text = 'Basket: simulated reviewer approves' ).
    io_menu->add_function( fcode = 'BD_BREJ' text = 'Basket: simulated reviewer rejects' ).
    io_menu->add_function( fcode = 'BD_BSELF' text = 'Basket: demonstrate self-review refusal' ).
  ENDMETHOD.

  METHOD review_action.
    IF mo_review IS NOT BOUND OR mo_basket IS NOT BOUND.
      RETURN.
    ENDIF.
    IF iv_code = 'BD_BCTS'.
      transport_view( ).
      RETURN.
    ELSEIF iv_code = 'BD_BREV'.
      choose_revision( ).
      RETURN.
    ELSEIF iv_code = 'BD_BCUR'.
      CLEAR mv_show_revision.
      refresh( ).
      RETURN.
    ENDIF.
    IF mv_show_revision <> 0.
      MESSAGE 'Return to current preview before submitting or deciding' TYPE 'S' DISPLAY LIKE 'W'.
      RETURN.
    ENDIF.
    IF iv_code <> 'BD_BSUB' AND iv_code <> 'BD_BAPP'
       AND iv_code <> 'BD_BREJ' AND iv_code <> 'BD_BSELF'.
      RETURN.
    ENDIF.
    DATA(lt_items) = mo_basket->entries( ).
    DATA(lt_current) = mo_basket->preview( it_roles = mt_roles it_links = mt_links it_assignments = mt_assign ).
    IF iv_code = 'BD_BSUB'.
      IF mo_review->submit( it_items = lt_items it_preview = lt_current ) = abap_false.
        MESSAGE 'Demo revision blocked or already submitted; see history' TYPE 'S' DISPLAY LIKE 'W'.
      ENDIF.
    ELSE.
      DATA lt_fields TYPE STANDARD TABLE OF sval WITH EMPTY KEY.
      APPEND VALUE #( tabname = 'SVAL' fieldname = 'VALUE' fieldtext = 'Fictional reason only'
        field_obl = abap_true ) TO lt_fields.
      DATA lv_return TYPE c LENGTH 1.
      CALL FUNCTION 'POPUP_GET_VALUES'
        EXPORTING popup_title = 'Simulated review (no real authorization)' no_value_check = abap_true
        IMPORTING returncode = lv_return
        TABLES fields = lt_fields
        EXCEPTIONS OTHERS = 1.
      IF sy-subrc <> 0 OR lv_return IS NOT INITIAL.
        RETURN.
      ENDIF.
      READ TABLE lt_fields INDEX 1 INTO DATA(ls_field).
      IF sy-subrc <> 0 OR strlen( ls_field-value ) > 80 OR ls_field-value IS INITIAL.
        MESSAGE 'Enter a fictional reason of 1 to 80 characters' TYPE 'S' DISPLAY LIKE 'W'.
        RETURN.
      ENDIF.
      DATA lv_actor TYPE zcl_bd_demo_audit=>ty_actor.
      DATA lv_decision TYPE c LENGTH 1.
      lv_actor = zcl_bd_demo_audit=>c_reviewer.
      lv_decision = 'A'.
      IF iv_code = 'BD_BREJ'.
        lv_decision = 'R'.
      ELSEIF iv_code = 'BD_BSELF'.
        lv_actor = zcl_bd_demo_audit=>c_author.
      ENDIF.
      IF mo_review->decide( it_items = lt_items it_preview = lt_current
        iv_actor = lv_actor iv_decision = lv_decision iv_reason = ls_field-value ) = abap_false.
        MESSAGE 'Demo decision refused; see history' TYPE 'S' DISPLAY LIKE 'W'.
      ENDIF.
    ENDIF.
    refresh( ).
  ENDMETHOD.

  METHOD choose_revision.
    IF mo_review->revision_count( ) = 0.
      MESSAGE 'No submitted demo revisions' TYPE 'S' DISPLAY LIKE 'W'.
      RETURN.
    ENDIF.
    DATA lt_fields TYPE STANDARD TABLE OF sval WITH EMPTY KEY.
    APPEND VALUE #( tabname = 'SVAL' fieldname = 'VALUE'
      fieldtext = |Revision 1 to { mo_review->revision_count( ) }|
      field_obl = abap_true ) TO lt_fields.
    DATA lv_return TYPE c LENGTH 1.
    CALL FUNCTION 'POPUP_GET_VALUES'
      EXPORTING popup_title = 'Inspect archived demo preview' no_value_check = abap_true
      IMPORTING returncode = lv_return
      TABLES fields = lt_fields
      EXCEPTIONS OTHERS = 1.
    IF sy-subrc <> 0 OR lv_return IS NOT INITIAL.
      RETURN.
    ENDIF.
    READ TABLE lt_fields INDEX 1 INTO DATA(ls_field).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    DATA(lv_text) = CONV string( ls_field-value ).
    IF lv_text IS INITIAL OR strlen( lv_text ) > 3 OR lv_text CN '0123456789'.
      MESSAGE 'Enter an existing revision number' TYPE 'S' DISPLAY LIKE 'W'.
      RETURN.
    ENDIF.
    DATA(lv_revision) = CONV i( lv_text ).
    DATA(ls_revision) = mo_review->revision( lv_revision ).
    IF ls_revision-revision = 0.
      MESSAGE 'Unknown revision' TYPE 'S' DISPLAY LIKE 'W'.
      RETURN.
    ENDIF.
    mv_show_revision = lv_revision.
    refresh( ).
  ENDMETHOD.

  METHOD transport_view.
    IF mv_show_revision = 0.
      RETURN.
    ENDIF.
    DATA(lt_checks) = zcl_bd_revision_cts=>inspect( io_review = mo_review
      iv_revision = mv_show_revision it_requests = mt_requests
      it_objects = mt_objects it_imports = mt_imports ).
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_alv)
          CHANGING t_table = lt_checks ).
        lo_alv->set_screen_popup( start_column = 5 end_column = 100
          start_line = 3 end_line = 23 ).
        lo_alv->get_display_settings( )->set_list_header(
          'Current synthetic CTS evidence - no execution approval' ).
        lo_alv->get_functions( )->set_all( abap_true ).
        lo_alv->display( ).
      CATCH cx_root.
        MESSAGE 'Transport evidence dialog unavailable; use P_CTCHK' TYPE 'S' DISPLAY LIKE 'W'.
    ENDTRY.
  ENDMETHOD.

  METHOD refresh.
    DATA(lt_current) = mo_basket->preview( it_roles = mt_roles it_links = mt_links it_assignments = mt_assign ).
    mo_review->sync( it_items = mo_basket->entries( ) it_preview = lt_current ).
    mt_rows = CORRESPONDING #( lt_current ).
    mt_history = mo_review->history( ).
    DATA lv_header TYPE lvc_title.
    IF mv_show_revision > 0.
      DATA(ls_revision) = mo_review->revision( mv_show_revision ).
      mt_rows = mo_review->archive_rows( mv_show_revision ).
      lv_header = |Archive rev { mv_show_revision } ({ ls_revision-submission_state }) - read only|.
    ELSE.
      lv_header = |Demo basket - { mo_review->state( ) } - no execution|.
    ENDIF.
    mo_alv->get_display_settings( )->set_list_header( lv_header ).
    mo_alv->refresh( ).
    mo_history->refresh( ).
  ENDMETHOD.

  METHOD release.
    IF mo_split IS BOUND.
      mo_split->free( EXCEPTIONS OTHERS = 1 ).
    ENDIF.
    CLEAR: mo_split, mo_alv, mo_history, mo_review, mo_basket,
           mt_history, mt_rows, mt_roles, mt_links, mt_assign, mv_date, mv_show_revision,
           mt_requests, mt_objects, mt_imports.
  ENDMETHOD.
ENDCLASS.
