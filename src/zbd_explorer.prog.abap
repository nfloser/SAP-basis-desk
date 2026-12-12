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
            p_local RADIOBUTTON GROUP md,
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
* BEGIN OPTIONAL TREE
  IF p_local = abap_true.
    IF p_sys IS NOT INITIAL OR p_clnt IS NOT INITIAL
       OR p_rsys IS NOT INITIAL OR p_rclnt IS NOT INITIAL
       OR s_scope[] IS NOT INITIAL.
      MESSAGE 'Clear system and client filters for the local SAP check' TYPE 'E'.
    ENDIF.
    SUBMIT zbd_local_check VIA SELECTION-SCREEN
      WITH p_role = p_role WITH p_user = p_user WITH p_date = p_date
      AND RETURN.
    RETURN.
  ENDIF.
* END OPTIONAL TREE
  DATA ls_options TYPE zcl_bd_selection=>ty_options.
  ls_options = VALUE #( mode = 'LIST' system_id = p_sys client_input = p_clnt
    role_name = p_role user_name = p_user key_date = p_date
    right_system = p_rsys right_client = p_rclnt target_role = p_new
    request_id = p_req demo_audit = p_audit self_review = p_self
    decision = p_dec reason = p_reason scopes = s_scope[] ).
  IF p_assign = abap_true.
    ls_options-mode = 'ASSIGN'.
  ELSEIF p_cts = abap_true.
    ls_options-mode = 'CTS'.
  ELSEIF p_ctobj = abap_true.
    ls_options-mode = 'CTOBJ'.
  ELSEIF p_ctchk = abap_true.
    ls_options-mode = 'CTCHK'.
  ELSEIF p_batch = abap_true.
    ls_options-mode = 'BATCH'.
  ELSEIF p_plan = abap_true.
    ls_options-mode = 'PLAN'.
  ELSEIF p_cmp = abap_true.
    ls_options-mode = 'COMPARE'.
  ELSEIF p_usage = abap_true.
    ls_options-mode = 'USAGE'.
  ELSEIF p_memb = abap_true.
    ls_options-mode = 'MEMBERS'.
  ENDIF.
  DATA(lv_error) = zcl_bd_selection=>validate( ls_options ).
  IF lv_error IS NOT INITIAL.
    MESSAGE lv_error TYPE 'E'.
  ENDIF.
  DATA lo_provider TYPE REF TO zif_bd_inventory.
  lo_provider = NEW zcl_bd_demo_provider( ).
  CASE ls_options-mode.
    WHEN 'ASSIGN'.
      zcl_bd_ui_inventory=>assignments( io_provider = lo_provider is_options = ls_options ).
    WHEN 'CTS' OR 'CTOBJ' OR 'CTCHK'.
      zcl_bd_ui_transport=>run( io_provider = lo_provider is_options = ls_options ).
    WHEN 'BATCH'.
      zcl_bd_ui_migration=>batch( io_provider = lo_provider is_options = ls_options ).
    WHEN 'PLAN'.
      zcl_bd_ui_migration=>single( io_provider = lo_provider is_options = ls_options ).
    WHEN 'COMPARE'.
      zcl_bd_ui_inventory=>compare( io_provider = lo_provider is_options = ls_options ).
    WHEN 'USAGE' OR 'MEMBERS'.
      zcl_bd_ui_inventory=>memberships( io_provider = lo_provider is_options = ls_options ).
    WHEN 'LIST'.
      DATA(lo_reader) = NEW zcl_bd_demo_role_reader( lo_provider ).
      DATA(lt_result) = zcl_bd_ui_inventory=>list_roles(
        io_provider = lo_provider io_reader = lo_reader is_options = ls_options ).
* BEGIN OPTIONAL TREE
      IF p_tree = abap_true AND sy-batch = abap_false.
        IF zcl_bd_assignments=>valid_date( p_date ) = abap_false.
          MESSAGE 'Enter a valid reference date for role details' TYPE 'E'.
        ENDIF.
        go_explorer = NEW zcl_bd_gui_explorer( ).
        IF go_explorer->show( it_roles = lt_result io_provider = lo_provider iv_date = p_date ) = abap_true.
          WRITE 'BasisDesk - synthetic demo only'.
          RETURN.
        ENDIF.
        MESSAGE 'Tree unavailable. Showing role inventory.' TYPE 'S' DISPLAY LIKE 'W'.
      ENDIF.
* END OPTIONAL TREE
      zcl_bd_alv=>show( EXPORTING iv_title = 'BasisDesk - synthetic demo only'
                        CHANGING ct_table = lt_result ).
  ENDCASE.
