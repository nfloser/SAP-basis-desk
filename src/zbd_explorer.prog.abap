REPORT zbd_explorer.

DATA gv_scope TYPE zcl_bd_batch_migration=>ty_scope_key.

PARAMETERS: p_sys TYPE c LENGTH 3,
            p_clnt TYPE c LENGTH 3,
            p_role TYPE c LENGTH 30.
PARAMETERS: p_list RADIOBUTTON GROUP md DEFAULT 'X',
            p_usage RADIOBUTTON GROUP md,
            p_memb RADIOBUTTON GROUP md,
            p_assign RADIOBUTTON GROUP md,
* BEGIN OPTIONAL TREE
            p_tree RADIOBUTTON GROUP md,
* END OPTIONAL TREE
            p_cmp RADIOBUTTON GROUP md,
            p_plan RADIOBUTTON GROUP md,
            p_batch RADIOBUTTON GROUP md,
            p_cts RADIOBUTTON GROUP md,
            p_ctobj RADIOBUTTON GROUP md,
            p_ctchk RADIOBUTTON GROUP md.
SELECT-OPTIONS s_scope FOR gv_scope NO INTERVALS.
PARAMETERS: p_user TYPE zif_bd_types=>ty_assignment-user_name,
            p_date TYPE d DEFAULT sy-datum,
            p_rsys TYPE c LENGTH 3,
            p_rclnt TYPE c LENGTH 3,
            p_new TYPE zif_bd_types=>ty_role-role_name.
PARAMETERS: p_audit AS CHECKBOX,
            p_self AS CHECKBOX,
            p_dec TYPE c LENGTH 1,
            p_reason TYPE zcl_bd_demo_audit=>ty_reason.
PARAMETERS p_req TYPE zif_bd_types=>ty_request-request_id.

* BEGIN OPTIONAL TREE
DATA go_explorer TYPE REF TO zcl_bd_gui_explorer.

AT SELECTION-SCREEN OUTPUT.
  IF go_explorer IS BOUND.
    go_explorer->release_controls( ).
    CLEAR go_explorer.
  ENDIF.

* END OPTIONAL TREE
START-OF-SELECTION.
  IF p_cts = abap_false AND p_ctobj = abap_false AND p_ctchk = abap_false
     AND p_req IS NOT INITIAL.
    MESSAGE 'Clear request field outside transport modes' TYPE 'E'.
  ENDIF.
  IF p_batch = abap_false AND s_scope[] IS NOT INITIAL.
    MESSAGE 'Clear batch scope selection outside batch mode' TYPE 'E'.
  ENDIF.
  IF p_audit = abap_true AND p_plan = abap_false.
    MESSAGE 'Demo audit is available only in migration preview mode' TYPE 'E'.
  ENDIF.
  IF p_audit = abap_false AND ( p_self = abap_true OR p_dec IS NOT INITIAL OR p_reason IS NOT INITIAL ).
    MESSAGE 'Enable demo audit or clear its decision fields' TYPE 'E'.
  ENDIF.
  IF p_audit = abap_true AND p_dec IS INITIAL AND ( p_self = abap_true OR p_reason IS NOT INITIAL ).
    MESSAGE 'Choose A or R, or clear actor and reason for submission only' TYPE 'E'.
  ENDIF.
  IF p_plan = abap_false AND p_batch = abap_false AND p_ctchk = abap_false AND p_new IS NOT INITIAL.
    MESSAGE 'Clear new role field outside migration preview modes' TYPE 'E'.
  ENDIF.
  IF p_cmp = abap_false AND ( p_rsys IS NOT INITIAL OR p_rclnt IS NOT INITIAL ).
    MESSAGE 'Clear comparison target fields outside comparison mode' TYPE 'E'.
  ENDIF.
  DATA(lo_search) = NEW zcl_bd_role_search( NEW zcl_bd_demo_provider( ) ).
  IF p_assign = abap_true.
    IF p_role IS INITIAL AND p_user IS INITIAL.
      MESSAGE 'Enter an exact role or user name for assignment analysis' TYPE 'E'.
    ENDIF.
    IF zcl_bd_assignments=>valid_date( p_date ) = abap_false.
      MESSAGE 'Enter a valid reference date' TYPE 'E'.
    ENDIF.
    IF ( p_sys IS INITIAL AND p_clnt IS NOT INITIAL )
       OR ( p_sys IS NOT INITIAL AND p_clnt IS INITIAL ).
      MESSAGE 'Enter both system and client or leave both empty' TYPE 'E'.
    ENDIF.
    DATA(lo_assignment_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_assignment_roles) = lo_assignment_demo->zif_bd_inventory~list_roles( ).
    DATA(lt_assignments) = lo_assignment_demo->zif_bd_inventory~list_assignments( ).
    DATA lt_assignment_rows TYPE zcl_bd_assignments=>ty_rows.
    DATA lv_assignment_scope TYPE string.
    IF p_sys IS INITIAL.
      lv_assignment_scope = 'all demo scopes'.
      lt_assignment_rows = zcl_bd_assignments=>find(
        it_roles = lt_assignment_roles it_assignments = lt_assignments
        iv_as_of = p_date iv_user = p_user iv_role = p_role ).
    ELSE.
      IF strlen( p_clnt ) <> 3 OR p_clnt CN '0123456789'.
        MESSAGE 'Enter a three-digit client' TYPE 'E'.
      ENDIF.
      DATA lv_assignment_client TYPE zif_bd_types=>ty_role-client_id.
      lv_assignment_client = p_clnt.
      READ TABLE lt_assignment_roles TRANSPORTING NO FIELDS
        WITH KEY system_id = p_sys client_id = lv_assignment_client.
      IF sy-subrc <> 0.
        MESSAGE 'Unknown system/client in synthetic inventory' TYPE 'E'.
      ENDIF.
      lv_assignment_scope = |{ p_sys }/{ p_clnt }|.
      lt_assignment_rows = zcl_bd_assignments=>find(
        it_roles = lt_assignment_roles it_assignments = lt_assignments
        iv_as_of = p_date iv_user = p_user iv_role = p_role
        iv_system = p_sys iv_client = lv_assignment_client ).
    ENDIF.
    IF lt_assignment_rows IS INITIAL.
      MESSAGE 'No matching demo assignment records' TYPE 'S'.
    ENDIF.
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_assign_alv)
                                CHANGING t_table = lt_assignment_rows ).
        DATA(lv_assign_title) = CONV lvc_title( |Demo assignments: { lv_assignment_scope } @ { p_date DATE = ISO }| ).
        lo_assign_alv->get_display_settings( )->set_list_header( lv_assign_title ).
        lo_assign_alv->get_functions( )->set_all( abap_true ).
        lo_assign_alv->get_columns( )->set_optimize( abap_true ).
        lo_assign_alv->display( ).
      CATCH cx_salv_msg INTO DATA(lx_assign_error).
        MESSAGE lx_assign_error->get_text( ) TYPE 'E'.
    ENDTRY.
    RETURN.
  ENDIF.
  IF p_user IS NOT INITIAL.
    MESSAGE 'User filter is available only in assignment mode' TYPE 'E'.
  ENDIF.
  IF p_cts = abap_true OR p_ctobj = abap_true OR p_ctchk = abap_true.
    IF ( p_sys IS INITIAL AND p_clnt IS NOT INITIAL )
       OR ( p_sys IS NOT INITIAL AND p_clnt IS INITIAL ).
      MESSAGE 'Enter both source system and client or leave both empty' TYPE 'E'.
    ENDIF.
    DATA lv_ct_client TYPE zif_bd_types=>ty_role-client_id.
    IF p_sys IS NOT INITIAL.
      IF strlen( p_clnt ) <> 3 OR p_clnt CN '0123456789'.
        MESSAGE 'Enter a three-digit client' TYPE 'E'.
      ENDIF.
      lv_ct_client = p_clnt.
    ENDIF.
    DATA(lo_ct_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_requests) = lo_ct_demo->zif_bd_inventory~list_requests( ).
    DATA(lt_ct_objects) = lo_ct_demo->zif_bd_inventory~list_cts_objects( ).
    DATA(lt_imports) = lo_ct_demo->zif_bd_inventory~list_imports( ).
    IF p_cts = abap_true.
      IF p_role IS NOT INITIAL.
        MESSAGE 'Role filter is available in transport object or check mode' TYPE 'E'.
      ENDIF.
      DATA lt_overview TYPE zcl_bd_transport=>ty_overviews.
      IF p_sys IS INITIAL.
        lt_overview = zcl_bd_transport=>overview(
          it_requests = lt_requests it_imports = lt_imports iv_request = p_req ).
      ELSE.
        lt_overview = zcl_bd_transport=>overview(
          it_requests = lt_requests it_imports = lt_imports iv_request = p_req
          iv_system = p_sys iv_client = lv_ct_client ).
      ENDIF.
      IF lt_overview IS INITIAL.
        MESSAGE 'No matching synthetic transport requests' TYPE 'S'.
      ENDIF.
      TRY.
          cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_cts_alv)
                                  CHANGING t_table = lt_overview ).
          lo_cts_alv->get_display_settings( )->set_list_header( 'BasisDesk - DEMO transport inventory' ).
          lo_cts_alv->get_functions( )->set_all( abap_true ).
          lo_cts_alv->get_columns( )->set_optimize( abap_true ).
          lo_cts_alv->display( ).
        CATCH cx_salv_msg INTO DATA(lx_cts_error).
          MESSAGE lx_cts_error->get_text( ) TYPE 'E'.
      ENDTRY.
    ELSEIF p_ctobj = abap_true.
      DATA lt_object_rows TYPE STANDARD TABLE OF zif_bd_types=>ty_cts_object WITH EMPTY KEY.
      IF p_sys IS INITIAL.
        lt_object_rows = zcl_bd_transport=>objects(
          it_objects = lt_ct_objects iv_request = p_req iv_role = p_role ).
      ELSE.
        lt_object_rows = zcl_bd_transport=>objects(
          it_objects = lt_ct_objects iv_request = p_req iv_role = p_role
          iv_system = p_sys iv_client = lv_ct_client ).
      ENDIF.
      IF lt_object_rows IS INITIAL.
        MESSAGE 'No matching synthetic transport objects' TYPE 'S'.
      ENDIF.
      TRY.
          cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_ctobj_alv)
                                  CHANGING t_table = lt_object_rows ).
          lo_ctobj_alv->get_display_settings( )->set_list_header( 'BasisDesk - DEMO transport objects' ).
          lo_ctobj_alv->get_functions( )->set_all( abap_true ).
          lo_ctobj_alv->get_columns( )->set_optimize( abap_true ).
          lo_ctobj_alv->display( ).
        CATCH cx_salv_msg INTO DATA(lx_ctobj_error).
          MESSAGE lx_ctobj_error->get_text( ) TYPE 'E'.
      ENDTRY.
    ELSE.
      IF p_sys IS INITIAL OR p_req IS INITIAL OR p_role IS INITIAL OR p_new IS INITIAL.
        MESSAGE 'Enter source scope, deletion request and old/new role' TYPE 'E'.
      ENDIF.
      DATA(lt_ct_checks) = zcl_bd_transport=>check_delete(
        it_requests = lt_requests it_objects = lt_ct_objects it_imports = lt_imports
        iv_system = p_sys iv_client = lv_ct_client iv_request = p_req
        iv_old = p_role iv_new = p_new ).
      TRY.
          cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_ctchk_alv)
                                  CHANGING t_table = lt_ct_checks ).
          lo_ctchk_alv->get_display_settings( )->set_list_header( 'BasisDesk - DEMO import evidence only' ).
          lo_ctchk_alv->get_functions( )->set_all( abap_true ).
          lo_ctchk_alv->get_columns( )->set_optimize( abap_true ).
          lo_ctchk_alv->display( ).
        CATCH cx_salv_msg INTO DATA(lx_ctchk_error).
          MESSAGE lx_ctchk_error->get_text( ) TYPE 'E'.
      ENDTRY.
    ENDIF.
    RETURN.
  ENDIF.
  IF p_batch = abap_true.
    IF p_sys IS NOT INITIAL OR p_clnt IS NOT INITIAL.
      MESSAGE 'Use S_SCOPE only for batch system/client selection' TYPE 'E'.
    ENDIF.
    IF p_role IS INITIAL OR p_new IS INITIAL
       OR zcl_bd_assignments=>valid_date( p_date ) = abap_false.
      MESSAGE 'Enter old/new role and valid key date' TYPE 'E'.
    ENDIF.
    DATA lt_batch_scopes TYPE zcl_bd_batch_migration=>ty_scopes.
    DATA lv_scope_error TYPE string.
    zcl_bd_batch_migration=>validate_selection(
      EXPORTING it_selection = s_scope[]
      IMPORTING et_scopes = lt_batch_scopes ev_error = lv_scope_error ).
    IF lv_scope_error IS NOT INITIAL.
      MESSAGE lv_scope_error TYPE 'E'.
    ENDIF.
    DATA(lo_batch_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_batch_steps) = zcl_bd_batch_migration=>preview(
      it_roles = lo_batch_demo->zif_bd_inventory~list_roles( )
      it_links = lo_batch_demo->zif_bd_inventory~list_memberships( )
      it_assignments = lo_batch_demo->zif_bd_inventory~list_assignments( )
      it_scopes = lt_batch_scopes iv_old = p_role iv_new = p_new iv_date = p_date ).
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_batch_alv)
                                CHANGING t_table = lt_batch_steps ).
        lo_batch_alv->get_display_settings( )->set_list_header( 'BasisDesk - batch PREVIEW only' ).
        lo_batch_alv->get_functions( )->set_all( abap_true ).
        lo_batch_alv->get_columns( )->set_optimize( abap_true ).
        lo_batch_alv->display( ).
      CATCH cx_salv_msg INTO DATA(lx_batch_error).
        MESSAGE lx_batch_error->get_text( ) TYPE 'E'.
    ENDTRY.
    RETURN.
  ENDIF.
  IF p_plan = abap_true.
    IF p_sys IS INITIAL OR strlen( p_clnt ) <> 3 OR p_clnt CN '0123456789'
       OR p_role IS INITIAL OR p_new IS INITIAL
       OR zcl_bd_assignments=>valid_date( p_date ) = abap_false.
      MESSAGE 'Enter explicit system/client, old/new role and valid key date' TYPE 'E'.
    ENDIF.
    DATA(lo_plan_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_plan) = zcl_bd_migration=>preview(
      it_roles = lo_plan_demo->zif_bd_inventory~list_roles( )
      it_links = lo_plan_demo->zif_bd_inventory~list_memberships( )
      it_assignments = lo_plan_demo->zif_bd_inventory~list_assignments( )
      iv_system = p_sys iv_client = CONV #( p_clnt )
      iv_old = p_role iv_new = p_new iv_date = p_date ).
    DATA lo_audit TYPE REF TO zcl_bd_demo_audit.
    IF p_audit = abap_true.
      lo_audit = NEW zcl_bd_demo_audit( lt_plan ).
    ENDIF.
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_plan_alv)
                                CHANGING t_table = lt_plan ).
        lo_plan_alv->get_display_settings( )->set_list_header( 'BasisDesk - migration PREVIEW only' ).
        lo_plan_alv->get_functions( )->set_all( abap_true ).
        lo_plan_alv->get_columns( )->set_optimize( abap_true ).
        lo_plan_alv->display( ).
      CATCH cx_salv_msg INTO DATA(lx_plan_error).
        MESSAGE lx_plan_error->get_text( ) TYPE 'E'.
    ENDTRY.
    IF lo_audit IS BOUND.
      IF p_dec IS NOT INITIAL.
        DATA(lv_actor) = zcl_bd_demo_audit=>c_reviewer.
        IF p_self = abap_true.
          lv_actor = zcl_bd_demo_audit=>c_author.
        ENDIF.
        DATA(lt_current_plan) = zcl_bd_migration=>preview(
          it_roles = lo_plan_demo->zif_bd_inventory~list_roles( )
          it_links = lo_plan_demo->zif_bd_inventory~list_memberships( )
          it_assignments = lo_plan_demo->zif_bd_inventory~list_assignments( )
          iv_system = p_sys iv_client = CONV #( p_clnt )
          iv_old = p_role iv_new = p_new iv_date = p_date ).
        DATA(lv_decision_ok) = lo_audit->decide(
          it_current = lt_current_plan iv_actor = lv_actor
          iv_decision = p_dec iv_reason = p_reason ).
        IF lv_decision_ok = abap_false.
          MESSAGE 'Demo decision refused; see history' TYPE 'S' DISPLAY LIKE 'W'.
        ENDIF.
      ENDIF.
      DATA(lt_history) = lo_audit->history( ).
      TRY.
          cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_history_alv)
                                  CHANGING t_table = lt_history ).
          lo_history_alv->get_display_settings( )->set_list_header( 'BasisDesk - DEMO audit, not SAP approval' ).
          lo_history_alv->get_functions( )->set_all( abap_true ).
          lo_history_alv->get_columns( )->set_optimize( abap_true ).
          lo_history_alv->display( ).
        CATCH cx_salv_msg INTO DATA(lx_history_error).
          MESSAGE lx_history_error->get_text( ) TYPE 'E'.
      ENDTRY.
    ENDIF.
    RETURN.
  ENDIF.
  IF p_cmp = abap_true.
    IF p_sys IS INITIAL OR p_rsys IS INITIAL
       OR strlen( p_clnt ) <> 3 OR p_clnt CN '0123456789'
       OR strlen( p_rclnt ) <> 3 OR p_rclnt CN '0123456789'.
      MESSAGE 'Enter both systems and three-digit clients' TYPE 'E'.
    ENDIF.
    DATA(lt_left) = lo_search->find( iv_system = p_sys iv_client = CONV #( p_clnt ) ).
    DATA(lt_right) = lo_search->find( iv_system = p_rsys iv_client = CONV #( p_rclnt ) ).
    IF lt_left IS INITIAL OR lt_right IS INITIAL.
      MESSAGE 'Unknown system/client in synthetic inventory' TYPE 'E'.
    ENDIF.
    IF p_role IS NOT INITIAL.
      DELETE lt_left WHERE role_name <> p_role.
      DELETE lt_right WHERE role_name <> p_role.
    ENDIF.
    DATA lt_rows TYPE STANDARD TABLE OF zcl_bd_role_compare=>ty_row WITH EMPTY KEY.
    lt_rows = zcl_bd_role_compare=>compare( it_left = lt_left it_right = lt_right ).
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_compare_alv)
                                CHANGING t_table = lt_rows ).
        DATA(lv_header) = CONV lvc_title(
          |Demo roles: { p_sys }/{ p_clnt } vs { p_rsys }/{ p_rclnt }| ).
        lo_compare_alv->get_display_settings( )->set_list_header( lv_header ).
        lo_compare_alv->get_functions( )->set_all( abap_true ).
        lo_compare_alv->display( ).
      CATCH cx_salv_msg INTO DATA(lx_compare_error).
        MESSAGE lx_compare_error->get_text( ) TYPE 'E'.
    ENDTRY.
    RETURN.
  ENDIF.
  IF p_usage = abap_true OR p_memb = abap_true.
    IF p_role IS INITIAL.
      MESSAGE 'Enter an exact role name for membership analysis' TYPE 'E'.
    ENDIF.
    IF ( p_sys IS INITIAL AND p_clnt IS NOT INITIAL )
       OR ( p_sys IS NOT INITIAL AND p_clnt IS INITIAL ).
      MESSAGE 'Enter both system and client or leave both empty' TYPE 'E'.
    ENDIF.
    DATA(lo_demo) = NEW zcl_bd_demo_provider( ).
    DATA(lt_inventory) = lo_demo->zif_bd_inventory~list_roles( ).
    DATA(lt_links) = lo_demo->zif_bd_inventory~list_memberships( ).
    DATA lt_members TYPE zcl_bd_memberships=>ty_rows.
    IF p_sys IS INITIAL.
      lt_members = zcl_bd_memberships=>find(
        it_roles = lt_inventory it_links = lt_links iv_role = p_role iv_reverse = p_usage ).
    ELSE.
      IF strlen( p_clnt ) <> 3 OR p_clnt CN '0123456789'.
        MESSAGE 'Enter a three-digit client' TYPE 'E'.
      ENDIF.
      DATA lv_client TYPE zif_bd_types=>ty_role-client_id.
      lv_client = p_clnt.
      READ TABLE lt_inventory TRANSPORTING NO FIELDS
        WITH KEY system_id = p_sys client_id = lv_client.
      IF sy-subrc <> 0.
        MESSAGE 'Unknown system/client in synthetic inventory' TYPE 'E'.
      ENDIF.
      lt_members = zcl_bd_memberships=>find(
        it_roles = lt_inventory it_links = lt_links iv_role = p_role iv_reverse = p_usage
        iv_system = p_sys iv_client = lv_client ).
    ENDIF.
    DATA lv_scope TYPE string.
    IF p_sys IS INITIAL.
      lv_scope = 'all demo scopes'.
    ELSE.
      lv_scope = |{ p_sys }/{ p_clnt }|.
    ENDIF.
    DATA lv_mode TYPE string.
    IF p_usage = abap_true.
      lv_mode = 'Where-used'.
    ELSE.
      lv_mode = 'Members'.
    ENDIF.
    DATA(lv_members_header) = CONV lvc_title( |{ lv_mode }: { p_role } ({ lv_scope })| ).
    IF lt_members IS INITIAL.
      MESSAGE 'No matching demo membership links' TYPE 'S'.
    ENDIF.
    TRY.
        cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_members_alv)
                                CHANGING t_table = lt_members ).
        lo_members_alv->get_display_settings( )->set_list_header( lv_members_header ).
        lo_members_alv->get_functions( )->set_all( abap_true ).
        lo_members_alv->get_columns( )->set_optimize( abap_true ).
        lo_members_alv->display( ).
      CATCH cx_salv_msg INTO DATA(lx_members_error).
        MESSAGE lx_members_error->get_text( ) TYPE 'E'.
    ENDTRY.
    RETURN.
  ENDIF.
  DATA lt_result TYPE zif_bd_types=>ty_roles.
  IF p_clnt IS INITIAL.
    lt_result = lo_search->find( iv_system = p_sys iv_role = p_role ).
  ELSE.
    IF strlen( p_clnt ) <> 3 OR p_clnt CN '0123456789'.
      MESSAGE 'Enter a three-digit client' TYPE 'E'.
    ENDIF.
    lt_result = lo_search->find( iv_system = p_sys iv_client = CONV #( p_clnt ) iv_role = p_role ).
  ENDIF.
* BEGIN OPTIONAL TREE
  IF p_tree = abap_true AND sy-batch = abap_false.
    go_explorer = NEW zcl_bd_gui_explorer( ).
    IF go_explorer->show( lt_result ) = abap_true.
      WRITE 'BasisDesk - synthetic demo only'.
      RETURN.
    ENDIF.
    MESSAGE 'Tree unavailable. Showing role inventory.' TYPE 'S' DISPLAY LIKE 'W'.
  ENDIF.
* END OPTIONAL TREE
  TRY.
      cl_salv_table=>factory( IMPORTING r_salv_table = DATA(lo_alv)
                             CHANGING t_table = lt_result ).
      lo_alv->get_display_settings( )->set_list_header( 'BasisDesk - synthetic demo only' ).
      lo_alv->get_functions( )->set_all( abap_true ).
      lo_alv->display( ).
    CATCH cx_salv_msg INTO DATA(lx_error).
      MESSAGE lx_error->get_text( ) TYPE 'E'.
  ENDTRY.

